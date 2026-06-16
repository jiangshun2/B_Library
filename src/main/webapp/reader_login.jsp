<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者登录 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="login-body">
    <div class="login-container">
        <h1>📚 读者登录</h1>
        <form action="${pageContext.request.contextPath}/reader/login" method="post" class="login-form">
            <div class="form-group">
                <label for="readerNo">读者编号</label>
                <input type="text" id="readerNo" name="readerNo" required placeholder="请输入读者编号">
            </div>
            <div class="form-group">
                <label for="password">密码</label>
                <input type="password" id="password" name="password" required placeholder="请输入密码">
            </div>
            <% String error = request.getParameter("error");
               if (error != null && !error.isEmpty()) { %>
                <div class="error-message"><%= error %></div>
            <% } %>
            <button type="submit" class="login-btn">登录</button>
        </form>
        <p class="hint"><a href="${pageContext.request.contextPath}/login.jsp">管理员入口</a></p>
    </div>
</body>
</html>
