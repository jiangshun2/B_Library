<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书馆管理系统 - 注册</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="login-body">
    <div class="login-container">
        <h1>用户注册</h1>
        <form action="${pageContext.request.contextPath}/register" method="post" class="login-form">
            <div class="form-group">
                <label for="username">用户名</label>
                <input type="text" id="username" name="username" required placeholder="请输入用户名（至少3位）">
            </div>
            <div class="form-group">
                <label for="name">姓名</label>
                <input type="text" id="name" name="name" required placeholder="请输入姓名">
            </div>
            <div class="form-group">
                <label for="password">密码</label>
                <input type="password" id="password" name="password" required placeholder="请输入密码（至少6位）">
            </div>
            <div class="form-group">
                <label for="confirmPassword">确认密码</label>
                <input type="password" id="confirmPassword" name="confirmPassword" required placeholder="请再次输入密码">
            </div>
            <% String regError = (String) request.getAttribute("error");
               if (regError == null) regError = request.getParameter("error");
               if (regError != null) { %>
                <div class="error-message"><%= regError %></div>
            <% } %>
            <button type="submit" class="login-btn">注册</button>
        </form>
        <p class="hint">已有账号？<a href="${pageContext.request.contextPath}/login">返回登录</a></p>
    </div>
    <script src="${pageContext.request.contextPath}/js/common.js"></script>
</body>
</html>
