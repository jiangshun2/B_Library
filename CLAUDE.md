# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A university library management system (图书管理系统) — Java 8 web app with Servlet + JSP + MySQL. Maven WAR project deployed to Tomcat.

## Build & Run

```bash
mvn package          # compile and produce target/B_Library.war
mvn clean package    # clean rebuild
```

Deploy `target/B_Library.war` to a Tomcat 9+ container. MySQL must be running on `localhost:3310` with database `library_jiangshun` (see `src/main/resources/db.properties`). Run `src/main/resources/db/init.sql` to initialize the schema and seed data. For existing databases that predate the `category` column, run `src/main/resources/db/alter_book.sql` first.

## Architecture

Standard layered pattern (no framework):

```
servlet (controller) → service (business logic) → dao (data access) → DBUtil (JDBC)
```

- **`com.library.model`** — POJOs: `Admin`, `Book` (includes `category` field), `Borrow` (includes transient `bookName`/`readerName`/`readerNo`), `Reader`
- **`com.library.dao`** — Raw JDBC data access: `AdminDao`, `BookDao`, `BorrowDao`, `ReaderDao`
- **`com.library.service`** — Business logic and validation: `AdminService`, `BookService`, `BorrowService`, `ReaderService`
- **`com.library.servlet`** — Servlet controllers mapped via `@WebServlet` annotations (no web.xml servlet entries needed). Newer servlets use an `action` parameter to dispatch between operations (list/add/edit/delete/get)
- **`com.library.filter`** — `EncodingFilter` (`@WebFilter("/*")`) sets UTF-8 encoding on all requests/responses
- **`com.library.util`** — `DBUtil` (JDBC connections from `db.properties`), `JSONUtil` (manual JSON string builder, no Jackson/Gson)

## Database

MySQL 8.x, 4 tables: `admin`, `book` (including `category VARCHAR(50)`), `reader`, `borrow`. Foreign keys on `borrow.reader_id` → `reader.id` and `borrow.book_id` → `book.id` with `ON DELETE CASCADE`.

## Key endpoints

| Endpoint | Method | Auth | Response |
|----------|--------|------|----------|
| `/login` | GET | No | Forwards to `login.jsp` |
| `/login` | POST | No | Success → redirects to `dashboard.jsp`; failure → redirects to `register.jsp?error=...` |
| `/register` | GET | No | Forwards to `register.jsp` |
| `/register` | POST | No | Creates admin account, forwards to `login.jsp` with success message |
| `/bookList` | GET/POST | Session | JSON: `{books, total, pageNum, pageSize, pages}` (legacy, kept for backward compat) |
| `/bookManage` | GET/POST | Session | JSON by `action`: `list`/`add`/`edit`/`delete`/`get`/`categories` |
| `/borrow` | GET/POST | Session | JSON: `{success, message}` |
| `/reader` | GET/POST | Session | JSON by `action`: `list`/`add`/`edit`/`delete`/`get` |
| `/category` | GET/POST | Session | JSON by `action`: `list` (all categories) / `listBooks` (books by category) / `update` (set a book's category) |
| `/return` | GET/POST | Session | JSON by `action`: `list` (active borrows) / `return` (return a book) |

## Page flow

```
login.jsp ──→ (no account) register.jsp ──→ (registered) login.jsp
   │                                                │
   └── (login success) dashboard.jsp ──→ 5 module pages:
         ├── book_manage.jsp      (CRUD books, search by keyword/category)
         ├── reader_manage.jsp    (CRUD readers)
         ├── category_manage.jsp  (sidebar of categories → books, edit category per book)
         ├── borrow_manage.jsp    (search books → borrow modal with reader number)
         └── return_manage.jsp    (active borrows list → return button, overdue in red)
                                        │
                                        └── (logout) ──→ login.jsp
```

All authenticated pages include `common/header.jsp` which has the session guard + navigation bar (dashboard link + logout).

## Important behaviors

- **Auth is session-based**: `admin` object stored in `HttpSession`. Servlets return HTTP 401 with JSON `{success:false,message:"未登录"}` if session is missing; `common.js` `ajaxGet`/`ajaxPost` redirects to `login.jsp` on 401. JSP pages use the `common/header.jsp` include which also guards via server-side redirect.
- **Pagination is server-side**: default 10 per page, params `pageNum` and `pageSize`. Page bounds are corrected in Service layer (pageNum <= 0 → 1, pageSize <= 0 → 10).
- **Keyword search**: LIKE on `book_name` and `author` columns, passed as `keyword` param. Category filter uses exact match (`AND category = ?`) passed as `category` param.
- **Action-based routing**: newer servlets (`/bookManage`, `/reader`, `/category`, `/return`) use a single `doPost` with a switch on the `action` request parameter. GET delegates to POST for convenience.
- **Borrow validation**: checks reader exists, hasn't exceeded `max_borrow`, book stock > 0. Insert wrapped in JDBC transaction (`setAutoCommit(false)` + commit/rollback) that also decrements stock and increments `current_borrow`.
- **Return flow**: `returnBook()` is also transactional — updates `borrow.return_time = NOW()`, restores book stock +1, decrements reader `current_borrow` -1.
- **Due date**: 30 days from borrow time.
- **JSON serialization is manual** in `JSONUtil.java` — no Jackson/Gson. Methods exist for Book, Reader, Borrow, and paginated results for each. Date fields formatted as `yyyy-MM-dd HH:mm:ss` via `ThreadLocal<SimpleDateFormat>`.
- **Frontend**: vanilla JS with `XMLHttpRequest` (no jQuery/framework), helpers `ajaxGet`/`ajaxPost`/`showMessage` in `common.js`. Requests use `application/x-www-form-urlencoded`, not JSON.
- **Registration**: `AdminService.register()` validates username length >= 3, password length >= 6, checks for duplicate username via `findByUsername()`, stores plaintext password (no hashing).

## Notes

- Java source/target is 1.8 in `pom.xml` — no lambdas/streams use Java 8+ features.
- No connection pool; `DBUtil.getConnection()` opens a new connection each time.
- Test accounts seeded by `init.sql`: `admin/123456`, `jiangshun/123456`.
- IDE config is committed under `.idea/`; `图书管理系统.md` is the assignment spec, not documentation.
- `book_list.jsp` and `BookListServlet` are deprecated but retained for backward compatibility — new code uses `book_manage.jsp` + `/bookManage`.
