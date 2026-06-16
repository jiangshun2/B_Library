<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.library.model.Admin" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<div class="header">
    <h1>图书馆管理系统</h1>
    <div class="user-info">
        <span>欢迎，<%= admin.getName() %></span>
        <a href="${pageContext.request.contextPath}/dashboard.jsp" class="nav-link">返回首页</a>
        <a href="${pageContext.request.contextPath}/login" class="logout-btn">退出登录</a>
    </div>
</div>
