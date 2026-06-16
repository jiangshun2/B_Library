<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.library.model.Reader" %>
<%
Reader reader = (Reader) session.getAttribute("reader");
if (reader == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp?role=reader");
    return;
}
String currentUri = request.getRequestURI();
String ctx = request.getContextPath();
%>
<style>
.reader-header {
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    z-index: 1000;
    background: #062418;
    color: #fff;
    padding: 0 32px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    height: 64px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.reader-header .logo {
    font-size: 22px;
    font-weight: 850;
    letter-spacing: -0.5px;
    text-decoration: none;
    color: #fff;
    display: flex;
    align-items: center;
    gap: 8px;
}

.reader-nav {
    display: flex;
    align-items: center;
    gap: 6px;
}

.reader-nav a {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 8px 16px;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 700;
    color: rgba(255, 255, 255, 0.75);
    text-decoration: none;
    transition: all 0.2s ease;
}

.reader-nav a:hover,
.reader-nav a.active {
    background: rgba(49, 207, 106, 0.18);
    color: var(--color-green);
}

.reader-user {
    display: flex;
    align-items: center;
    gap: 12px;
}

.reader-user .reader-name {
    font-size: 14px;
    font-weight: 600;
    color: rgba(255, 255, 255, 0.9);
}

.reader-logout-btn {
    padding: 6px 16px;
    border-radius: 8px;
    background: rgba(255, 255, 255, 0.1);
    border: 1px solid rgba(255, 255, 255, 0.2);
    color: #fff;
    font-size: 13px;
    font-weight: 700;
    cursor: pointer;
    transition: all 0.2s ease;
    text-decoration: none;
}

.reader-logout-btn:hover {
    background: rgba(255, 80, 80, 0.2);
    border-color: rgba(255, 80, 80, 0.5);
}

.hamburger {
    display: none;
    flex-direction: column;
    gap: 5px;
    cursor: pointer;
    padding: 4px;
    background: none;
    border: none;
}

.hamburger span {
    width: 24px;
    height: 2px;
    background: #fff;
    border-radius: 2px;
    transition: all 0.3s ease;
}

.reader-body-padding {
    padding-top: 64px;
    min-height: 100vh;
    background:
        linear-gradient(102deg, rgba(28, 118, 68, 0.42) 0 30%, transparent 30% 100%),
        linear-gradient(16deg, transparent 0 55%, rgba(29, 126, 72, 0.34) 55% 78%, transparent 78%),
        radial-gradient(ellipse at 12% -12%, rgba(48, 201, 105, 0.22), transparent 42%),
        linear-gradient(135deg, #062418 0%, #041611 48%, #0b3d25 100%);
    background-attachment: fixed;
}

@media (max-width: 768px) {
    .hamburger {
        display: flex;
    }

    .reader-nav {
        position: absolute;
        top: 64px;
        left: 0;
        right: 0;
        background: #062418;
        flex-direction: column;
        padding: 16px;
        gap: 4px;
        display: none;
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
    }

    .reader-nav.open {
        display: flex;
    }

    .reader-nav a {
        width: 100%;
        justify-content: flex-start;
        padding: 12px 16px;
    }

    .reader-user {
        margin-left: auto;
    }
}
</style>

<header class="reader-header">
    <a href="<%=ctx%>/reader_home.jsp" class="logo">📚 图书馆</a>
    <button class="hamburger" onclick="toggleNav()" aria-label="菜单">
        <span></span><span></span><span></span>
    </button>
    <nav class="reader-nav" id="readerNav">
        <a href="<%=ctx%>/reader_home.jsp"<%= currentUri.contains("reader_home") ? " class=\"active\"" : "" %>>🏠 首页</a>
        <a href="<%=ctx%>/reader_resources.jsp"<%= currentUri.contains("reader_resources") ? " class=\"active\"" : "" %>>📖 资源</a>
        <a href="<%=ctx%>/reader_bookshelf.jsp"<%= currentUri.contains("reader_bookshelf") ? " class=\"active\"" : "" %>>📋 书架</a>
        <a href="<%=ctx%>/reader_profile.jsp"<%= currentUri.contains("reader_profile") ? " class=\"active\"" : "" %>>👤 个人</a>
    </nav>
    <div class="reader-user">
        <span class="reader-name"><%= reader.getName() %></span>
        <a href="<%=ctx%>/reader/logout" class="reader-logout-btn">退出</a>
    </div>
</header>

<script>
function toggleNav() {
    document.getElementById('readerNav').classList.toggle('open');
}
</script>
