<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人中心 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .profile-layout {
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 24px;
            margin-top: 20px;
        }

        .profile-sidebar {
            background: #fff;
            border: 1px solid #e4eae5;
            border-radius: var(--radius-card);
            padding: 32px 24px;
            text-align: center;
            animation: fadeInUp 0.58s ease-out 0.18s both;
        }

        .avatar-wrapper {
            width: 100px;
            height: 100px;
            margin: 0 auto 20px;
            position: relative;
        }

        .avatar-circle {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--color-green) 0%, var(--color-green-dark) 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 42px;
            color: #fff;
            box-shadow: 0 8px 24px rgba(49, 207, 106, 0.3);
        }

        .reader-name {
            color: var(--color-ink);
            font-size: 22px;
            font-weight: 850;
            margin-bottom: 6px;
        }

        .reader-no {
            color: var(--color-muted);
            font-size: 13px;
            margin-bottom: 20px;
            font-family: 'Courier New', monospace;
        }

        .profile-info-list {
            text-align: left;
            padding: 16px;
            background: var(--color-soft);
            border-radius: var(--radius-control);
        }

        .info-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px solid #e7ece8;
            font-size: 13px;
        }

        .info-item:last-child {
            border-bottom: none;
        }

        .info-label {
            color: var(--color-muted);
            font-weight: 700;
        }

        .info-value {
            color: var(--color-ink);
            font-weight: 600;
        }

        .profile-main {
            background: #fff;
            border: 1px solid #e4eae5;
            border-radius: var(--radius-card);
            overflow: hidden;
            animation: fadeInUp 0.58s ease-out 0.25s both;
        }

        .tab-header {
            display: flex;
            border-bottom: 2px solid var(--color-soft);
            background: #fafcfb;
        }

        .tab-btn {
            flex: 1;
            min-height: 52px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            background: transparent;
            border: none;
            font-size: 15px;
            font-weight: 800;
            color: var(--color-muted);
            cursor: pointer;
            transition: all 0.22s;
            position: relative;
        }

        .tab-btn:hover {
            color: var(--color-ink);
            background: var(--color-soft);
        }

        .tab-btn.active {
            color: var(--color-green-dark);
            background: #fff;
        }

        .tab-btn.active::after {
            content: '';
            position: absolute;
            bottom: -2px;
            left: 20%;
            right: 20%;
            height: 3px;
            background: var(--color-green);
            border-radius: 3px 3px 0 0;
        }

        .tab-content {
            padding: 24px;
            min-height: 400px;
        }

        .tab-panel {
            display: none;
        }

        .tab-panel.active {
            display: block;
            animation: fadeInUp 0.35s ease-out both;
        }

        .filter-bar {
            display: flex;
            gap: 10px;
            margin-bottom: 18px;
            align-items: center;
        }

        .filter-btn {
            padding: 6px 16px;
            border: 1px solid var(--color-line);
            border-radius: 999px;
            background: #fff;
            color: var(--color-text);
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
        }

        .filter-btn:hover {
            border-color: var(--color-green);
            background: var(--color-mint);
        }

        .filter-btn.active {
            color: #06130d;
            background: var(--color-green);
            border-color: var(--color-green);
        }

        .list-item {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 16px;
            border-bottom: 1px solid #edf1ee;
            transition: background 0.18s;
            animation: rowFadeIn 0.36s ease-out both;
        }

        .list-item:last-child {
            border-bottom: none;
        }

        .list-item:hover {
            background: #f7fbf8;
        }

        .item-icon {
            width: 44px;
            height: 44px;
            min-width: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            background: var(--color-mint);
            border-radius: 10px;
        }

        .item-details {
            flex: 1;
        }

        .item-title {
            color: var(--color-ink);
            font-size: 15px;
            font-weight: 800;
            margin-bottom: 4px;
        }

        .item-meta {
            display: flex;
            gap: 16px;
            font-size: 12px;
            color: var(--color-muted);
        }

        .item-action {
            flex-shrink: 0;
        }

        .unfav-btn {
            padding: 6px 14px;
            border: 1px solid #ffc7c7;
            border-radius: var(--radius-control);
            background: #fff0f0;
            color: #9f1f1f;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
        }

        .unfav-btn:hover {
            background: #ffe0e0;
            transform: translateY(-1px);
        }

        .status-text {
            display: inline-flex;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 800;
        }

        .status-borrowing {
            color: #126737;
            background: #ddfbe6;
        }

        .status-returned {
            color: var(--color-muted);
            background: var(--color-soft);
        }

        .empty-tab {
            text-align: center;
            padding: 60px 20px;
            color: var(--color-muted);
        }

        .empty-tab-icon {
            font-size: 56px;
            margin-bottom: 16px;
        }

        .empty-tab-title {
            font-size: 17px;
            font-weight: 800;
            color: var(--color-text);
            margin-bottom: 8px;
        }

        .empty-tab-desc {
            font-size: 14px;
            margin-bottom: 20px;
        }

        .link-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 10px 24px;
            color: #06130d;
            background: var(--color-green);
            border-radius: var(--radius-control);
            font-size: 13px;
            font-weight: 800;
            text-decoration: none;
            transition: all 0.2s;
        }

        .link-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 24px rgba(49, 207, 106, 0.24);
        }

        .loading-spinner {
            text-align: center;
            padding: 40px;
            color: var(--color-muted);
        }

        .spinner {
            display: inline-block;
            width: 36px;
            height: 36px;
            border: 3px solid var(--color-soft);
            border-top-color: var(--color-green);
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        @media (max-width: 900px) {
            .profile-layout {
                grid-template-columns: 1fr;
            }

            .profile-sidebar {
                max-width: 400px;
                margin: 0 auto;
            }
        }
    </style>
</head>
<body>
<div class="container">
    <%@ include file="reader_header.jsp" %>

    <main class="main-content">
        <h2 class="page-title">个人中心</h2>

        <div class="profile-layout">
            <aside class="profile-sidebar">
                <div class="avatar-wrapper">
                    <div class="avatar-circle">👤</div>
                </div>
                <div class="reader-name" id="readerName">读者用户</div>
                <div class="reader-no" id="readerNo">NO. ------</div>

                <div class="profile-info-list">
                    <div class="info-item">
                        <span class="info-label">注册时间</span>
                        <span class="info-value" id="registerTime">--</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">借阅权限</span>
                        <span class="info-value">普通读者</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">最大借阅数</span>
                        <span class="info-value">10 本</span>
                    </div>
                </div>
            </aside>

            <section class="profile-main">
                <div class="tab-header">
                    <button class="tab-btn active" onclick="switchTab('favorites')" data-tab="favorites">
                        ⭐ 我的收藏
                    </button>
                    <button class="tab-btn" onclick="switchTab('history')" data-tab="history">
                        👣 借阅历史
                    </button>
                </div>

                <div class="tab-content">
                    <!-- 收藏面板 -->
                    <div id="panel-favorites" class="tab-panel active">
                        <div id="favLoading" class="loading-spinner">
                            <div class="spinner"></div>
                            <p style="margin-top: 10px;">加载中...</p>
                        </div>
                        <div id="favList" style="display:none;"></div>
                        <div id="favEmpty" class="empty-tab" style="display:none;">
                            <div class="empty-tab-icon">💝</div>
                            <div class="empty-tab-title">还没有收藏</div>
                            <div class="empty-tab-desc">去资源页发现你感兴趣的图书吧</div>
                            <a href="${pageContext.request.contextPath}/reader_resources.jsp" class="link-btn">去逛逛 →</a>
                        </div>
                    </div>

                    <!-- 历史面板 -->
                    <div id="panel-history" class="tab-panel">
                        <div class="filter-bar">
                            <button class="filter-btn active" onclick="loadHistory('all', this)" data-filter="all">全部</button>
                            <button class="filter-btn" onclick="loadHistory('month', this)" data-filter="month">本月</button>
                            <button class="filter-btn" onclick="loadHistory('quarter', this)" data-filter="quarter">近三月</button>
                        </div>
                        <div id="historyLoading" class="loading-spinner">
                            <div class="spinner"></div>
                            <p style="margin-top: 10px;">加载中...</p>
                        </div>
                        <div id="historyList" style="display:none;"></div>
                        <div id="historyEmpty" class="empty-tab" style="display:none;">
                            <div class="empty-tab-icon">📋</div>
                            <div class="empty-tab-title">暂无记录</div>
                            <div class="empty-tab-desc">你的借阅足迹会显示在这里</div>
                        </div>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentTab = 'favorites';
var currentFilter = 'all';

function loadReaderInfo() {
    // 使用 /reader/info 路径匹配 @WebServlet("/reader/*")，避免被 /reader 的 admin-only servlet 拦截
    ajaxGet('${pageContext.request.contextPath}/reader/profile', {action:'info'}, function(resp) {
        if (resp.reader) {
            document.getElementById('readerName').textContent = resp.reader.name || '读者用户';
            document.getElementById('readerNo').textContent = 'NO. ' + (resp.reader.readerNo || '------');
            if (resp.reader.registerTime) {
                document.getElementById('registerTime').textContent = formatDate(resp.reader.registerTime);
            }
        }
    }, function() {});
}

function switchTab(tabName) {
    currentTab = tabName;

    document.querySelectorAll('.tab-btn').forEach(function(btn) {
        btn.classList.toggle('active', btn.dataset.tab === tabName);
    });

    document.querySelectorAll('.tab-panel').forEach(function(panel) {
        panel.classList.toggle('active', panel.id === 'panel-' + tabName);
    });

    if (tabName === 'favorites') {
        loadFavorites();
    } else if (tabName === 'history') {
        loadHistory(currentFilter);
    }
}

function loadFavorites() {
    showFavLoading(true);

    ajaxGet('${pageContext.request.contextPath}/favorite', {action:'list'}, function(resp) {
        showFavLoading(false);

        var list = resp && resp.data ? resp.data : (resp && resp.favorites ? resp.favorites : []);
        if (list.length > 0) {
            renderFavoriteList(list);
        } else {
            showFavEmpty(true);
        }
    });
}

function renderFavoriteList(favorites) {
    var listEl = document.getElementById('favList');
    showFavEmpty(false);
    listEl.style.display = 'block';
    listEl.innerHTML = '';

    favorites.forEach(function(fav, index) {
        var item = document.createElement('div');
        item.className = 'list-item';
        item.style.animationDelay = (index * 0.06) + 's';
        item.innerHTML =
            '<div class="item-icon">📚</div>' +
            '<div class="item-details">' +
                '<div class="item-title">' + fav.bookName + '</div>' +
                '<div class="item-meta">' +
                    '<span>' + (fav.author || '') + '</span>' +
                    '<span>分类: ' + (fav.category || '-') + '</span>' +
                    '<span>收藏于: ' + (fav.createdAt ? formatDate(fav.createdAt) : '-') + '</span>' +
                '</div>' +
            '</div>' +
            '<div class="item-action">' +
                '<button onclick="removeFavorite(' + fav.bookId + ', this)" class="unfav-btn">取消收藏</button>' +
            '</div>';
        listEl.appendChild(item);
    });
}

function removeFavorite(bookId, btn) {
    ajaxPost('${pageContext.request.contextPath}/favorite', {action:'remove', bookId: bookId}, function(resp) {
        if (resp.success !== false) {
            var item = btn.closest('.list-item');
            item.style.opacity = '0';
            item.style.transform = 'translateX(20px)';
            setTimeout(function() {
                item.remove();
                var remaining = document.querySelectorAll('#favList .list-item');
                if (remaining.length === 0) {
                    showFavEmpty(true);
                    document.getElementById('favList').style.display = 'none';
                }
            }, 300);
            showMessage('已取消收藏', true);
        } else {
            showMessage(resp.message || '操作失败', false);
        }
    });
}

function loadHistory(filter, btn) {
    currentFilter = filter;

    if (btn) {
        document.querySelectorAll('.filter-btn').forEach(function(b) {
            b.classList.toggle('active', b === btn);
        });
    }

    showHistoryLoading(true);

    ajaxGet('${pageContext.request.contextPath}/borrow', {action:'history', filter: filter}, function(resp) {
        showHistoryLoading(false);

        if (resp.records && resp.records.length > 0) {
            renderHistoryList(resp.records);
        } else {
            showHistoryEmpty(true);
        }
    });
}

function renderHistoryList(records) {
    var listEl = document.getElementById('historyList');
    showHistoryEmpty(false);
    listEl.style.display = 'block';
    listEl.innerHTML = '';

    records.forEach(function(record, index) {
        var isBorrowing = !record.returnDate;
        var statusClass = isBorrowing ? 'status-borrowing' : 'status-returned';
        var statusText = isBorrowing ? '借阅中' : '已归还';
        var returnText = isBorrowing ? '借阅中' : formatDate(record.returnDate);

        var item = document.createElement('div');
        item.className = 'list-item';
        item.style.animationDelay = (index * 0.06) + 's';
        item.innerHTML =
            '<div class="item-icon">📖</div>' +
            '<div class="item-details">' +
                '<div class="item-title">' + record.bookName + '</div>' +
                '<div class="item-meta">' +
                    '<span>借阅: ' + formatDate(record.borrowDate) + '</span>' +
                    '<span>归还: ' + returnText + '</span>' +
                '</div>' +
            '</div>' +
            '<div class="item-action">' +
                '<span class="status-text ' + statusClass + '">' + statusText + '</span>' +
            '</div>';
        listEl.appendChild(item);
    });
}

function formatDate(dateStr) {
    if (!dateStr) return '-';
    var date = new Date(dateStr);
    var y = date.getFullYear();
    var m = String(date.getMonth() + 1).padStart(2, '0');
    var d = String(date.getDate()).padStart(2, '0');
    return y + '-' + m + '-' + d;
}

function showFavLoading(show) {
    document.getElementById('favLoading').style.display = show ? 'block' : 'none';
}

function showFavEmpty(show) {
    document.getElementById('favEmpty').style.display = show ? 'block' : 'none';
}

function showHistoryLoading(show) {
    document.getElementById('historyLoading').style.display = show ? 'block' : 'none';
}

function showHistoryEmpty(show) {
    document.getElementById('historyEmpty').style.display = show ? 'block' : 'none';
}

loadReaderInfo();
loadFavorites();
</script>
</body>
</html>
