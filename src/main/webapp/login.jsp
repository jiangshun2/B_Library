<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.library.model.Admin" %>
<%@ page import="com.library.model.Reader" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书馆管理系统 - 登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="login-body">
<div class="login-container">

    <!-- 标题 -->
    <h1 style="margin-bottom: 4px;">图书馆管理系统</h1>
    <p style="color: var(--color-muted); font-size: 13px; margin-bottom: 24px;">Library Management System</p>

    <!-- 角色切换按钮 -->
    <div class="role-switcher">
        <button type="button" class="role-btn active" id="btnAdmin" onclick="switchRole('admin')">管理员</button>
        <button type="button" class="role-btn" id="btnReader" onclick="switchRole('reader')">读者</button>
    </div>

    <!-- ========== 管理员登录表单 ========== -->
    <form id="adminForm" action="${pageContext.request.contextPath}/login" method="post" class="login-form role-form" style="display:block;">
        <div class="form-group">
            <label for="adminUsername">用户名</label>
            <input type="text" id="adminUsername" name="username" required placeholder="请输入管理员用户名" autocomplete="username">
        </div>
        <div class="form-group">
            <label for="adminPassword">密码</label>
            <input type="password" id="adminPassword" name="password" required placeholder="请输入密码" autocomplete="current-password">
        </div>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error-message"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("success") != null) { %>
            <div class="success-message"><%= request.getAttribute("success") %></div>
        <% } %>
        <button type="submit" class="login-btn">登 录</button>
        <p class="hint" style="margin-top:16px;">测试账号：admin / 123456</p>
    </form>

    <!-- ========== 读者登录/注册表单 ========== -->
    <div id="readerForm" class="role-form" style="display:none;">
        <!-- 读者登录 -->
        <form id="readerLoginPanel" onsubmit="return doReaderLogin(event)" class="login-form" style="display:block;">
            <div class="form-group">
                <label for="readerNo">读者编号</label>
                <input type="text" id="readerNo" name="readerNo" required placeholder="请输入读者编号（如 R001）" autocomplete="username">
            </div>
            <div class="form-group">
                <label for="readerPassword">密码</label>
                <input type="password" id="readerPassword" name="password" required placeholder="请输入密码" autocomplete="current-password">
            </div>
            <%
                String readerError = request.getParameter("error");
                String readerSuccess = request.getParameter("success");
                if (readerError != null && !readerError.isEmpty()) {
            %>
                <div class="error-message"><%= readerError %></div>
            <%   }
                if (readerSuccess != null && !readerSuccess.isEmpty()) {
            %>
                <div class="success-message"><%= readerSuccess %></div>
            <%   } %>
            <button type="submit" class="login-btn" id="readerLoginBtn">登 录</button>

            <!-- 读者登录错误/成功提示（AJAX用） -->
            <div id="readerLoginError" class="error-message" style="display:none;margin-top:12px;"></div>
            <div id="readerLoginSuccess" class="success-message" style="display:none;margin-top:12px;"></div>

            <!-- 切换到注册 -->
            <div style="text-align:center; margin-top:16px;">
                <span class="hint" style="display:inline;">还没有账号？ </span>
                <button type="button" class="switch-mode-link" onclick="showRegister()">立即注册</button>
            </div>
        </form>

        <!-- 读者注册 -->
        <form id="readerRegPanel" action="${pageContext.request.contextPath}/reader/register" method="post" class="login-form" style="display:none;">
            <div class="form-group">
                <label for="regName"><span class="required-mark">*</span> 姓名</label>
                <input type="text" id="regName" name="name" required placeholder="请输入您的真实姓名">
            </div>
            <div class="form-group">
                <label for="regPhone">手机号</label>
                <input type="tel" id="regPhone" name="phone" placeholder="选填，用于联系通知">
            </div>
            <div class="form-group">
                <label for="regPwd"><span class="required-mark">*</span> 密码</label>
                <input type="password" id="regPwd" name="password" required placeholder="至少6位字符" minlength="6" autocomplete="new-password">
            </div>
            <div class="form-group">
                <label for="regConfirmPwd"><span class="required-mark">*</span> 确认密码</label>
                <input type="password" id="regConfirmPwd" name="confirmPassword" required placeholder="请再次输入密码" minlength="6" autocomplete="new-password">
            </div>
            <div id="regErrorMsg" class="error-message" style="display:none;"></div>
            <div id="regSuccessMsg" class="success-message" style="display:none;"></div>
            <button type="submit" class="login-btn" onclick="return validateReg()">注 册</button>

            <!-- 切换回登录 -->
            <div style="text-align:center; margin-top:16px;">
                <span class="hint" style="display:inline;">已有账号？ </span>
                <button type="button" class="switch-mode-link" onclick="showLogin()">返回登录</button>
            </div>
        </form>
    </div>

</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var ctx = '${pageContext.request.contextPath}';

/* ====== 读者登录（AJAX） ====== */
function doReaderLogin(e) {
    e.preventDefault();

    var readerNo = document.getElementById('readerNo').value.trim();
    var password = document.getElementById('readerPassword').value;
    var btn = document.getElementById('readerLoginBtn');
    var errEl = document.getElementById('readerLoginError');
    var succEl = document.getElementById('readerLoginSuccess');

    // 清除旧提示
    errEl.style.display = 'none';
    succEl.style.display = 'none';

    if (!readerNo || !password) {
        errEl.textContent = '读者编号和密码不能为空';
        errEl.style.display = 'block';
        return false;
    }

    btn.disabled = true;
    btn.textContent = '登录中...';

    var params = new URLSearchParams();
    params.append('readerNo', readerNo);
    params.append('password', password);

    fetch(ctx + '/reader/login', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: params
    })
    .then(function(res) { return res.json(); })
    .then(function(data) {
        btn.disabled = false;
        btn.textContent = '登 录';

        if (data.success) {
            // 登录成功，跳转
            window.location.href = data.redirect || ctx + '/reader_home.jsp';
        } else {
            // 显示错误
            errEl.textContent = data.message || '登录失败';
            errEl.style.display = 'block';
        }
    })
    .catch(function(err) {
        console.error('读者登录请求失败:', err);
        btn.disabled = false;
        btn.textContent = '登 录';
        errEl.textContent = '网络错误，请稍后重试';
        errEl.style.display = 'block';
    });

    return false;
}

/* ====== 角色切换 ====== */
function switchRole(role) {
    document.getElementById('btnAdmin').classList.toggle('active', role === 'admin');
    document.getElementById('btnReader').classList.toggle('active', role === 'reader');
    document.getElementById('adminForm').style.display = role === 'admin' ? 'block' : 'none';
    document.getElementById('readerForm').style.display = role === 'reader' ? 'block' : 'none';

    // 切换到读者时默认显示登录面板
    if (role === 'reader') showLogin();
}

/* ====== 读者：显示注册面板 ====== */
function showRegister() {
    document.getElementById('readerLoginPanel').style.display = 'none';
    document.getElementById('readerRegPanel').style.display = 'block';
    hideMessages();
}

/* ====== 读者：显示登录面板 ====== */
function showLogin() {
    document.getElementById('readerRegPanel').style.display = 'none';
    document.getElementById('readerLoginPanel').style.display = 'block';
    hideMessages();
}

function hideMessages() {
    var em = document.getElementById('regErrorMsg');
    var sm = document.getElementById('regSuccessMsg');
    if (em) { em.style.display = 'none'; em.textContent = ''; }
    if (sm) { sm.style.display = 'none'; sm.textContent = ''; }
}

/* ====== 注册表单校验 ====== */
function validateReg() {
    var pwd = document.getElementById('regPwd').value;
    var confirm = document.getElementById('regConfirmPwd').value;
    var errEl = document.getElementById('regErrorMsg');

    if (pwd.length < 6) {
        errEl.textContent = '密码长度不能少于6位';
        errEl.style.display = 'block';
        return false;
    }
    if (pwd !== confirm) {
        errEl.textContent = '两次输入的密码不一致';
        errEl.style.display = 'block';
        return false;
    }

    // 清除之前的错误提示
    errEl.style.display = 'none';
    return true;
}

/* ====== URL参数自动选择角色 ====== */
(function() {
    var params = new URLSearchParams(window.location.search);
    if (params.get('role') === 'reader') {
        switchRole('reader');
    }
})();
</script>

<style>
/* ====== 角色切换器 ====== */
.role-switcher {
    display: flex;
    background: var(--color-soft);
    border-radius: var(--radius-control);
    padding: 4px;
    margin-bottom: 24px;
}

.role-btn {
    flex: 1;
    padding: 10px 0;
    border: none;
    border-radius: 8px;
    font-size: 15px;
    font-weight: 700;
    cursor: pointer;
    transition: all 0.25s ease;
    background: transparent;
    color: var(--color-muted);
}

.role-btn:hover {
    color: var(--color-text);
}

.role-btn.active {
    background: #fff;
    color: var(--color-green-dark);
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

/* ====== 表单面板切换动画 ====== */
.role-form {
    animation: fadeInUp 0.3s ease-out both;
}

/* ====== 必填标记 ====== */
.required-mark {
    color: #c0392b;
    margin-right: 2px;
}

/* ====== 模式切换链接 ====== */
.switch-mode-link {
    color: var(--color-green);
    background: none;
    border: none;
    font-size: 13px;
    font-weight: 700;
    cursor: pointer;
    text-decoration: underline;
    transition: color 0.2s;
    padding: 0;
}

.switch-mode-link:hover {
    color: var(--color-green-dark);
}
</style>
</body>
</html>
