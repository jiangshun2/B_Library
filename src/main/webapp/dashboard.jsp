<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.library.model.Admin" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>控制台 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>图书馆管理系统</h1>
            <div class="user-info">
                <span>欢迎，<%= admin.getName() %></span>
                <a href="${pageContext.request.contextPath}/login" class="logout-btn">退出登录</a>
            </div>
        </div>

        <main class="main-content">
            <h2 class="page-title">控制台</h2>
            <div class="dashboard-grid">
                <a href="${pageContext.request.contextPath}/book_manage.jsp" class="dashboard-card">
                    <div class="card-icon">&#128218;</div>
                    <h3>图书管理</h3>
                    <p>管理图书信息，包括添加、编辑、删除和搜索图书</p>
                </a>
                <a href="${pageContext.request.contextPath}/reader_manage.jsp" class="dashboard-card">
                    <div class="card-icon">&#128101;</div>
                    <h3>读者管理</h3>
                    <p>管理读者信息，包括添加、编辑、删除和搜索读者</p>
                </a>
                <a href="${pageContext.request.contextPath}/category_manage.jsp" class="dashboard-card">
                    <div class="card-icon">&#128451;</div>
                    <h3>图书分类管理</h3>
                    <p>管理图书分类，按分类浏览和更新图书分类</p>
                </a>
                <a href="${pageContext.request.contextPath}/borrow_manage.jsp" class="dashboard-card">
                    <div class="card-icon">&#128214;</div>
                    <h3>图书借阅管理</h3>
                    <p>办理图书借阅，搜索图书并完成借阅登记</p>
                </a>
                <a href="${pageContext.request.contextPath}/return_manage.jsp" class="dashboard-card">
                    <div class="card-icon">&#128230;</div>
                    <h3>图书归还管理</h3>
                    <p>办理图书归还，查询在借记录并完成归还操作</p>
                </a>
            </div>

            <!-- AI 智能问答助手 -->
            <section class="ai-assistant-section">
                <div class="ai-header">
                    <div class="ai-title-row">
                        <span class="ai-icon">&#129302;</span>
                        <h3>AI 智能图书助手</h3>
                        <span class="ai-badge">基于DeepSeek大模型</span>
                    </div>
                    <p class="ai-desc">实时连接图书馆数据库，回答借阅数量、库存状态、推荐书籍等问题</p>
                </div>

                <div class="chat-container" id="chatContainer">
                    <div class="chat-messages" id="chatMessages">
                        <div class="message ai-message">
                            <div class="msg-avatar">&#129302;</div>
                            <div class="msg-content">
                                <p>你好！我是 AI 图书助手 &#x1F4DA; 我可以帮你：</p>
                                <ul>
                                    <li>&#x2753; 查询图书库存、借阅数量等数据</li>
                                    <li>&#x1F4D6; 推荐适合的书籍（含分类/作者/库存）</li>
                                    <li>&#x1F50D; 按分类或作者查找图书</li>
                                </ul>
                                <p>直接输入你的问题即可开始！</p>
                            </div>
                        </div>
                    </div>

                    <div class="quick-actions">
                        <button class="quick-btn" onclick="askQuick('图书馆现在有多少本书在借？')">在借数量</button>
                        <button class="quick-btn" onclick="askQuick('推荐几本Java相关的书籍')">推荐Java书</button>
                        <button class="quick-btn" onclick="askQuick('各分类分别有多少本图书？')">分类统计</button>
                        <button class="quick-btn" onclick="askQuick('哪些书的库存比较充足？')">库存充足</button>
                    </div>

                    <form class="chat-input-area" id="chatForm" onsubmit="return false;">
                        <textarea id="userInput" placeholder="输入你的问题，例如：推荐一些前端开发的书籍..." rows="1"></textarea>
                        <button type="button" class="send-btn" id="sendBtn" onclick="sendMessage()">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="22" y1="2" x2="11" y2="13"></line><polygon points="22 2 15 22 11 13 2 9 22 2"></polygon></svg>
                        </button>
                    </form>
                </div>
            </section>
        </main>
    </div>
    <script src="${pageContext.request.contextPath}/js/common.js"></script>
    <script>
        var isSending = false;

        // 自动调整文本框高度
        var inputEl = document.getElementById('userInput');
        inputEl.addEventListener('input', function() {
            this.style.height = 'auto';
            this.style.height = Math.min(this.scrollHeight, 120) + 'px';
        });

        // Enter 发送
        inputEl.addEventListener('keydown', function(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                sendMessage();
            }
        });

        function askQuick(question) {
            inputEl.value = question;
            sendMessage();
        }

        function sendMessage() {
            var question = inputEl.value.trim();
            if (!question || isSending) return;

            // 添加用户消息
            appendMessage(question, 'user');
            inputEl.value = '';
            inputEl.style.height = 'auto';

            // 显示加载中
            isSending = true;
            document.getElementById('sendBtn').classList.add('sending');
            var loadingId = addLoadingMessage();

            // 发送请求
            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/ai/chat', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded;charset=UTF-8');
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    removeLoadingMessage(loadingId);
                    isSending = false;
                    document.getElementById('sendBtn').classList.remove('sending');

                    if (xhr.status === 200) {
                        try {
                            var resp = JSON.parse(xhr.responseText);
                            if (resp.success) {
                                appendMarkdownMessage(resp.reply, 'ai');
                            } else {
                                appendMessage('抱歉，' + (resp.message || '服务异常'), 'ai-error');
                            }
                        } catch(e) {
                            appendMessage('抱歉，响应解析失败，请重试。', 'ai-error');
                        }
                    } else {
                        appendMessage('网络异常，请检查连接后重试。', 'ai-error');
                    }
                }
            };
            xhr.send('question=' + encodeURIComponent(question));
        }

        function appendMessage(text, type) {
        var container = document.getElementById('chatMessages');
        var div = document.createElement('div');
        div.className = 'message ' + type + '-message new-msg';

            var avatar = document.createElement('div');
            avatar.className = 'msg-avatar';
            avatar.innerHTML = type === 'user' ? '&#128100;' : '&#129302;';

            var content = document.createElement('div');
            content.className = 'msg-content';
            content.innerHTML = '<p>' + escapeHtml(text).replace(/\n/g, '<br>') + '</p>';

            div.appendChild(avatar);
            div.appendChild(content);
            container.appendChild(div);

            scrollToBottom();
        }

        function appendMarkdownMessage(text, type) {
        var container = document.getElementById('chatMessages');
        var div = document.createElement('div');
        div.className = 'message ' + type + '-message new-msg';

            var avatar = document.createElement('div');
            avatar.className = 'msg-avatar';
            avatar.innerHTML = '&#129302;';

            var content = document.createElement('div');
            content.className = 'msg-content';

            // 简单格式化：换行、列表、加粗
            var formatted = formatAIResponse(text);
            content.innerHTML = formatted;

            div.appendChild(avatar);
            div.appendChild(content);
            container.appendChild(div);
            scrollToBottom();
        }

        function formatAIResponse(text) {
            var html = escapeHtml(text);
            // 处理列表项 (- 或 * 开头)
            html = html.replace(/^(\s*[-\*]\s+.+)$/gm, '<li>$1</li>');
            html = html.replace(/(<li>[-\*]\s*)/g, '<li>');
            // 处理加粗 **text**
            html = html.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
            // 处理换行
            html = html.replace(/\n/g, '<br>');
            // 包裹连续li为ul
            html = html.replace(/((?:<li>.*?<\/li>(?:<br>)?)+)/g, '<ul>$1</ul>');
            // 清理li后多余的br
            html = html.replace(/<\/li><br>/g, '</li>');
            return html;
        }

        function addLoadingMessage() {
            var container = document.getElementById('chatMessages');
            var id = 'loading-' + Date.now();
            var div = document.createElement('div');
            div.id = id;
            div.className = 'message ai-message';
            div.innerHTML =
                '<div class="msg-avatar">&#129302;</div>' +
                '<div class="msg-content">' +
                    '<div class="typing-indicator">' +
                        '<span></span><span></span><span></span>' +
                    '</div>' +
                '</div>';
            container.appendChild(div);
            scrollToBottom();
            return id;
        }

        function removeLoadingMessage(id) {
            var el = document.getElementById(id);
            if (el) el.remove();
        }

        function scrollToBottom() {
            var container = document.getElementById('chatMessages');
            container.scrollTop = container.scrollHeight;
        }

        function escapeHtml(text) {
            var div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }
    </script>
</body>
</html>
