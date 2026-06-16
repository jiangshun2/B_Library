# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A university library management system (图书管理系统) — Java 8 web app with Servlet + JSP + MySQL. Maven WAR project deployed to Tomcat. Two user portals: admin (management) and reader (self-service).

## Build & Run

```bash
mvn package              # compile and produce target/B_Library.war
mvn clean package        # clean rebuild
mvn cargo:run            # start embedded Tomcat 9 on port 8080 (context: /B_Library)
```

Deploy `target/B_Library.war` to a Tomcat 9+ container. MySQL must be running on `localhost:3310` with database `library_jiangshun` (see `src/main/resources/db.properties`). Run `src/main/resources/db/init.sql` to initialize a fresh database. For existing databases that predate the reader features, run `src/main/resources/db/reader_feature.sql` (adds `reader.password`, `poem`, `favorite`, `like_record` tables + seed poems).

## Architecture

Standard layered pattern (no framework):

```
servlet (controller) → service (business logic) → dao (data access) → DBUtil (JDBC)
```

- **`com.library.model`** — POJOs: `Admin`, `Book` (includes `category` field), `Borrow` (includes transient `bookName`/`readerName`/`readerNo`/`author`/`dueTime`), `Reader` (includes `password` field), `Poem`, `Favorite` (includes joined fields: `bookName`/`author`/`category`), `LikeRecord`
- **`com.library.dao`** — Raw JDBC data access: `AdminDao`, `BookDao`, `BorrowDao`, `ReaderDao`, `PoemDao`, `FavoriteDao`, `LikeRecordDao`
- **`com.library.service`** — Business logic and validation: `AdminService`, `BookService`, `BorrowService`, `ReaderService`, `PoemService`, `FavoriteService`, `LikeService`
- **`com.library.servlet`** — Servlet controllers mapped via `@WebServlet` annotations (no web.xml servlet entries needed). Use an `action` parameter to dispatch between operations.
- **`com.library.filter`** — `EncodingFilter` (`@WebFilter("/*")`) sets UTF-8 encoding on all requests/responses
- **`com.library.util`** — `DBUtil` (JDBC connections from `db.properties`), `JSONUtil` (manual JSON string builder, no Jackson/Gson)

## Database

MySQL 8.x, 7 tables: `admin`, `book` (includes `category VARCHAR(50)`), `reader` (includes `password VARCHAR(100)`), `borrow`, `poem`, `favorite`, `like_record`. Foreign keys on `borrow.reader_id` → `reader.id`, `borrow.book_id` → `book.id`, `favorite.reader_id` → `reader.id`, etc. — all with `ON DELETE CASCADE`.

## Dual auth system

Two separate session scopes, never overlapping:

- **Admin auth**: session attribute `admin` (an `Admin` object). All admin servlets check `session.getAttribute("admin")`. Admin JSP pages include `common/header.jsp` which guards via server-side redirect.
- **Reader auth**: session attribute `reader` (a `Reader` object). All reader servlets check `session.getAttribute("reader")`. Reader JSP pages include `reader_header.jsp` which guards via server-side redirect.
- `login.jsp` has a role-switcher tab UI (admin / reader). Admin login submits a form to `POST /login`. Reader login uses `fetch()` AJAX to `POST /reader/login`.

On 401, `common.js` `ajaxGet`/`ajaxPost` redirects to `login.jsp`. Reader endpoints return `{success:false,message:"未登录"}` with HTTP 401.

## Key endpoints

### Admin-side (session: admin)

| Endpoint | Method | Actions |
|----------|--------|---------|
| `/login` | GET/POST | GET forwards to `login.jsp`; POST authenticates admin |
| `/register` | GET/POST | Admin account registration |
| `/bookManage` | GET/POST | `list`/`get`/`categories` (admin+reader), `add`/`edit`/`delete` (admin only) |
| `/bookList` | GET/POST | Legacy JSON book list (kept for backward compat) |
| `/reader` | GET/POST | `list`/`add`/`edit`/`delete`/`get` — admin only |
| `/borrow` | GET/POST | `borrow` (admin), `myBorrows`/`history` (reader) |
| `/category` | GET/POST | `list`/`listBooks`/`update` — admin only |
| `/return` | GET/POST | `list` (admin), `return` (admin+reader, reader must own the borrow) |
| `/aiChat` | GET/POST | AI chat (uses Agnes AI `agnes-2.0-flash` with database context) |

### Reader-side (session: reader)

| Endpoint | Method | Actions |
|----------|--------|---------|
| `/reader/*` | GET/POST | `/login` (reader auth via AJAX), `/logout`, `/register` (form submit), `/profile?action=info` (current reader JSON). Note: `@WebServlet("/reader/*")` only matches paths WITH a trailing segment — `/reader?action=info` will NOT reach this servlet, it maps to `/reader` (admin-only `ReaderServlet`). |
| `/reader/borrow` | GET/POST | `borrow` (self-service borrow by bookId, uses session reader identity) |
| `/poem` | GET/POST | `random` (8 random poems), `detail&id=X`, `categories` |
| `/favorite` | GET/POST | `add`, `remove`, `list`, `check` — all require reader session, operate on current reader's favorites |
| `/like` | GET/POST | `toggle`, `count`, `status` — all require reader session |

## Page flow

```
login.jsp (role switcher tabs)
  ├── Admin login ──→ dashboard.jsp ──→ 5 module pages:
  │     ├── book_manage.jsp      (CRUD books)
  │     ├── reader_manage.jsp    (CRUD readers)
  │     ├── category_manage.jsp  (sidebar categories → books)
  │     ├── borrow_manage.jsp    (search books → borrow modal)
  │     └── return_manage.jsp    (active borrows → return)
  │
  └── Reader login ──→ reader_home.jsp ──→ 4 reader pages:
        ├── reader_resources.jsp  (book card grid + search/filter/borrow/favorite/like)
        ├── reader_bookshelf.jsp  (active borrows + stats + return)
        ├── reader_profile.jsp    (favorites tab + borrow history tab with time filters)
        └── reader_home.jsp       (poetry reading — 8 random poem cards + detail modal)
```

Admin pages include `common/header.jsp` (session guard + nav). Reader pages include `reader_header.jsp` (dark-themed nav + reader name + active page highlight).

## Important behaviors

- **Auth is session-based**: `admin` or `reader` object stored in `HttpSession`. Servlets return HTTP 401 with JSON `{success:false,message:"未登录"}` if session is missing; `common.js` `ajaxGet`/`ajaxPost` redirects to `login.jsp` on 401.
- **Pagination is server-side**: default 10 per page, params `pageNum` and `pageSize`. Page bounds are corrected in Service layer (pageNum <= 0 → 1, pageSize <= 0 → 10).
- **Keyword search**: LIKE on `book_name` and `author` columns, passed as `keyword` param. Category filter uses exact match (`AND category = ?`) passed as `category` param.
- **Action-based routing**: all servlets use `doGet` → `doPost` delegation, then switch on `action` request parameter.
- **Borrow validation**: checks reader exists, hasn't exceeded `max_borrow`, book stock > 0. Insert wrapped in JDBC transaction (`setAutoCommit(false)` + commit/rollback) that also decrements stock and increments `current_borrow`. Reader self-borrow (`/reader/borrow`) bypasses the readerNo lookup — session reader is used directly.
- **Return flow**: `returnBook()` is transactional — updates `borrow.return_time = NOW()`, restores book stock +1, decrements reader `current_borrow` -1.
- **Due date**: 30 days from borrow time.
- **JSON serialization is manual** in `JSONUtil.java` — no Jackson/Gson. Methods exist for Book, Reader, Borrow, and paginated results. Date fields formatted as `yyyy-MM-dd HH:mm:ss` via `ThreadLocal<SimpleDateFormat>`. Some servlets inline their own `StringBuilder` JSON for custom shapes. Response conventions vary by servlet: `FavoriteServlet`/`LikeServlet` wrap results in `data` key `{success, data:{...}}`, `BorrowServlet` uses `records` key `{success, records:[...]}`, `PoemServlet` uses `data` key for arrays. Always check the servlet's actual JSON output before writing JS against it.
- **Frontend**: vanilla JS with `XMLHttpRequest` (no jQuery/framework), helpers `ajaxGet`/`ajaxPost`/`showMessage` in `common.js`. Requests use `application/x-www-form-urlencoded`, not JSON. Reader pages also use `fetch()` for some AJAX calls (e.g., reader login).
- **Registration**: `AdminService.register()` validates username length >= 3, password length >= 6, stores plaintext password. Reader registration auto-generates readerNo as `R` + 3-digit sequence (e.g. `R001`), with maxBorrow=5 default.
- **Passwords are plaintext**: both admin and reader passwords are stored and compared as plaintext. The code includes TODO comments noting this should be upgraded to BCrypt/MD5 hashing for production.

## Common Pitfalls

These are recurring bugs found in this codebase. Check for them when touching reader-facing code.

### `action` parameter is mandatory

Every AJAX call to an action-based servlet MUST include `action` in the data. Missing it causes the servlet to take the default branch (usually `"list"`) or return `"未知操作"`.

```javascript
// WRONG — no action param
ajaxPost('/reader/borrow', {bookId: bookId}, callback);
// CORRECT
ajaxPost('/reader/borrow', {action:'borrow', bookId: bookId}, callback);
```

### JSP EL `${}` conflicts with JS template literals

Inside JSP files, JavaScript template literal `${...}` is parsed as JSP Expression Language. The JSP compiler will throw `ELException: Function not found`. Escape all `${` inside JS template literals as `\${`.

```javascript
// WRONG — JSP tries to evaluate ${escapeHtml(...)} as EL
card.innerHTML = `<div>${escapeHtml(poem.title)}</div>`;
// CORRECT
card.innerHTML = `<div>\${escapeHtml(poem.title)}</div>`;
```

JSP EL expressions like `${pageContext.request.contextPath}` are intentional and should NOT be escaped.

### `@WebServlet("/reader/*")` routing trap

`/reader/*` only matches URLs with a path segment after `/reader/` (e.g., `/reader/login`, `/reader/profile`). The bare URL `/reader?action=info` does NOT match — it goes to `@WebServlet("/reader")` instead (the admin-only `ReaderServlet`). Always append a path when calling reader servlets:

```javascript
// WRONG — hits admin-only ReaderServlet → 401 → redirect to login.jsp
ajaxGet('/reader', {action:'info'}, callback);
// CORRECT — hits ReaderLoginServlet
ajaxGet('/reader/profile', {action:'info'}, callback);
```

### 401 → silent redirect to login.jsp

`common.js` `ajaxGet`/`ajaxPost` intercept HTTP 401 and do `window.location.href = 'login.jsp'`. If a reader page calls an admin-only endpoint, the page silently redirects — no console error, no error callback. To diagnose: check whether the page is calling admin-only servlets (like `/reader`, `/bookManage` before the fix, `/return` before the fix, `/category`).

### Frontend Content-Type must be `application/x-www-form-urlencoded`

The backend reads parameters via `request.getParameter()`. Using `FormData` + `fetch()` sends `multipart/form-data`, which `request.getParameter()` cannot read unless `@MultipartConfig` is present. Use `URLSearchParams` instead:

```javascript
// WRONG — multipart/form-data not parsed
var fd = new FormData(); fd.append('key', val);
fetch(url, {method:'POST', body: fd});

// CORRECT
var p = new URLSearchParams(); p.append('key', val);
fetch(url, {method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: p});
```

### JSON response shape: `{success, data:{...}}` vs flat

Reader-facing servlets (`FavoriteServlet`, `LikeServlet`) wrap result data in a `data` object: `{success:true, data:{favorited:true}}`. The JS must read `resp.data.favorited`, not `resp.favorited`. `BorrowServlet` uses `records` key for list responses: `{success:true, records:[...]}`. `PoemServlet` uses `data` key for the poem array.

### New role = update all servlets' session checks

When adding a new auth role (like `reader`), grep all servlets for `getAttribute("admin")` — each one that only checks admin will reject the new role with 401. Read-only actions should typically be opened to both roles.

## Notes

- Java source/target is 1.8 in `pom.xml`.
- No connection pool; `DBUtil.getConnection()` opens a new connection each time.
- No test dependency (no JUnit) in `pom.xml`.
- Test accounts seeded by `init.sql`: admin `admin/123456`, `jiangshun/123456`. Reader test accounts: readerNo `R001`/`R002`/`R003` all with password `123456`.
- IDE config is committed under `.idea/`; `图书管理系统.md` is the assignment spec, not documentation.
- `book_list.jsp` and `BookListServlet` are deprecated but retained for backward compatibility — new code uses `book_manage.jsp` + `/bookManage`.
- The `reader_feature.sql` migration script uses MySQL prepared statements to conditionally add the `password` column (compatible with MySQL versions that lack `IF NOT EXISTS` for `ALTER TABLE`).
