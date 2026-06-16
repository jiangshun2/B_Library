<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的书架 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 16px;
            margin-bottom: 28px;
        }

        .stat-card {
            background: var(--color-mint);
            border: 1px solid transparent;
            border-radius: var(--radius-card);
            padding: 24px;
            transition: transform 0.22s, box-shadow 0.22s;
            animation: cardStagger 0.58s ease-out both;
        }

        .stat-card:nth-child(2) {
            background: #f4f1fb;
        }

        .stat-card:nth-child(3) {
            background: #fff7f7;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-card);
        }

        .stat-icon {
            font-size: 32px;
            margin-bottom: 12px;
        }

        .stat-label {
            color: var(--color-muted);
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 6px;
        }

        .stat-value {
            color: var(--color-ink);
            font-size: 32px;
            font-weight: 850;
            line-height: 1;
            margin-bottom: 12px;
        }

        .stat-card:nth-child(3) .stat-value {
            color: #9f1f1f;
        }

        .progress-bar {
            width: 100%;
            height: 8px;
            background: #e4e9e5;
            border-radius: 999px;
            overflow: hidden;
        }

        .progress-fill {
            height: 100%;
            background: var(--color-green);
            border-radius: 999px;
            transition: width 0.5s ease-out;
        }

        .borrow-list {
            background: #fff;
            border: 1px solid #e4eae5;
            border-radius: var(--radius-card);
            overflow: hidden;
        }

        .borrow-item {
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 20px 24px;
            border-bottom: 1px solid #edf1ee;
            transition: background 0.18s;
            animation: rowFadeIn 0.36s ease-out both;
        }

        .borrow-item:last-child {
            border-bottom: none;
        }

        .borrow-item:hover {
            background: #f7fbf8;
        }

        .borrow-item.overdue {
            background: #fff7f7;
        }

        .borrow-item.overdue:hover {
            background: #fff0f0 !important;
        }

        .book-icon-small {
            width: 48px;
            height: 56px;
            min-width: 48px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            background: linear-gradient(135deg, #1c7c49 0%, #0a1712 100%);
            border-radius: 6px;
            color: #fff;
        }

        .borrow-info {
            flex: 1;
        }

        .borrow-book-name {
            color: var(--color-ink);
            font-size: 16px;
            font-weight: 800;
            margin-bottom: 4px;
        }

        .borrow-author {
            color: var(--color-muted);
            font-size: 13px;
            margin-bottom: 8px;
        }

        .borrow-dates {
            display: flex;
            gap: 20px;
            font-size: 12px;
            color: var(--color-text);
        }

        .date-item {
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .date-label {
            color: var(--color-muted);
        }

        .due-date.overdue-date {
            color: #9f1f1f;
            font-weight: 700;
        }

        .due-date.warning-date {
            color: #e67e22;
            font-weight: 700;
        }

        .borrow-status-area {
            text-align: right;
            display: flex;
            flex-direction: column;
            align-items: flex-end;
            gap: 8px;
        }

        .status-badge {
            display: inline-flex;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 800;
        }

        .status-normal {
            color: #126737;
            background: #ddfbe6;
        }

        .status-warning {
            color: #8b6914;
            background: #fef3cd;
        }

        .status-overdue {
            color: #9f1f1f;
            background: #ffe0e0;
        }

        .return-btn {
            min-height: 34px;
            padding: 0 16px;
            color: #0f7a3b;
            background: #ecfbf1;
            border: 1px solid #c8f0d8;
            border-radius: var(--radius-control);
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
        }

        .return-btn:hover {
            border-color: var(--color-green);
            background: #d8f8e3;
            transform: translateY(-1px);
        }

        .empty-bookshelf {
            text-align: center;
            padding: 80px 20px;
        }

        .empty-icon-large {
            font-size: 80px;
            margin-bottom: 20px;
        }

        .empty-title {
            color: var(--color-ink);
            font-size: 20px;
            font-weight: 800;
            margin-bottom: 10px;
        }

        .empty-desc {
            color: var(--color-muted);
            font-size: 15px;
            margin-bottom: 24px;
        }

        .go-borrow-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 28px;
            color: #06130d;
            background: var(--color-green);
            border-radius: var(--radius-control);
            font-size: 14px;
            font-weight: 800;
            text-decoration: none;
            transition: all 0.2s;
        }

        .go-borrow-link:hover {
            transform: translateY(-2px);
            box-shadow: 0 14px 28px rgba(49, 207, 106, 0.24);
            background: #38d873;
        }

        .loading-spinner {
            text-align: center;
            padding: 40px;
            color: var(--color-muted);
        }

        .spinner {
            display: inline-block;
            width: 40px;
            height: 40px;
            border: 4px solid var(--color-soft);
            border-top-color: var(--color-green);
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        @media (max-width: 900px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }

            .borrow-item {
                flex-wrap: wrap;
            }

            .borrow-status-area {
                width: 100%;
                flex-direction: row;
                justify-content: space-between;
                align-items: center;
                margin-top: 12px;
                padding-top: 12px;
                border-top: 1px dashed #edf1ee;
            }
        }
    </style>
</head>
<body>
<div class="container">
    <%@ include file="reader_header.jsp" %>

    <main class="main-content">
        <h2 class="page-title">我的书架</h2>

        <div class="stats-grid">
            <div class="stat-card" style="animation-delay: 0.18s;">
                <div class="stat-icon">📚</div>
                <div class="stat-label">已借数量</div>
                <div class="stat-value" id="currentBorrow">0 / 10</div>
                <div class="progress-bar">
                    <div class="progress-fill" id="borrowProgress" style="width: 0%"></div>
                </div>
            </div>
            <div class="stat-card" style="animation-delay: 0.25s;">
                <div class="stat-icon">✨</div>
                <div class="stat-label">还可借阅</div>
                <div class="stat-value" id="canBorrow">10</div>
                <p style="color: var(--color-muted); font-size: 13px; margin-top: 8px;">继续借阅更多好书</p>
            </div>
            <div class="stat-card" style="animation-delay: 0.32s;">
                <div class="stat-icon">⚠️</div>
                <div class="stat-label">逾期数量</div>
                <div class="stat-value" id="overdueCount">0</div>
                <p style="color: #9f1f1f; font-size: 13px; margin-top: 8px;">请尽快归还</p>
            </div>
        </div>

        <div id="loadingSpinner" class="loading-spinner">
            <div class="spinner"></div>
            <p style="margin-top: 12px;">加载中...</p>
        </div>

        <div id="borrowList" class="borrow-list" style="display:none;"></div>

        <div id="emptyBookshelf" class="empty-bookshelf" style="display:none;">
            <div class="empty-icon-large">📖</div>
            <div class="empty-title">书架空空如也</div>
            <div class="empty-desc">快去借几本书吧，精彩内容等你探索</div>
            <a href="${pageContext.request.contextPath}/reader_resources.jsp" class="go-borrow-link">
                去逛逛 →
            </a>
        </div>
    </main>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var maxBorrow = 10;

function loadBorrowRecords() {
    showLoading(true);

    ajaxGet('${pageContext.request.contextPath}/borrow', {action:'myBorrows'}, function(resp) {
        showLoading(false);

        if (resp.records && resp.records.length > 0) {
            renderBorrowList(resp.records);
            updateStats(resp.records);
        } else {
            showEmpty(true);
        }
    });
}

function updateStats(records) {
    var currentCount = records.length;
    var overdueCount = records.filter(function(r) {
        return r.status === 'overdue';
    }).length;

    document.getElementById('currentBorrow').textContent = currentCount + ' / ' + maxBorrow;
    document.getElementById('canBorrow').textContent = Math.max(0, maxBorrow - currentCount);
    document.getElementById('overdueCount').textContent = overdueCount;

    var progressPercent = Math.min(100, (currentCount / maxBorrow) * 100);
    document.getElementById('borrowProgress').style.width = progressPercent + '%';

    if (overdueCount > 0) {
        document.querySelector('.stat-card:nth-child(3)').style.borderColor = '#ffc7c7';
    }
}

function getDueStatus(dueDate) {
    if (!dueDate) return { status: 'normal', daysLeft: null };

    var now = new Date();
    var due = new Date(dueDate);
    var diffTime = due.getTime() - now.getTime();
    var diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays < 0) {
        return { status: 'overdue', daysLeft: diffDays };
    } else if (diffDays <= 3) {
        return { status: 'warning', daysLeft: diffDays };
    } else {
        return { status: 'normal', daysLeft: diffDays };
    }
}

function formatDate(dateStr) {
    if (!dateStr) return '-';
    var date = new Date(dateStr);
    var y = date.getFullYear();
    var m = String(date.getMonth() + 1).padStart(2, '0');
    var d = String(date.getDate()).padStart(2, '0');
    return y + '-' + m + '-' + d;
}

function renderBorrowList(records) {
    var listEl = document.getElementById('borrowList');
    showEmpty(false);
    listEl.style.display = 'block';
    listEl.innerHTML = '';

    records.sort(function(a, b) {
        var dateA = new Date(a.dueDate || a.returnDate || '9999-12-31');
        var dateB = new Date(b.dueDate || b.returnDate || '9999-12-31');
        return dateA.getTime() - dateB.getTime();
    });

    records.forEach(function(record, index) {
        var dueInfo = getDueStatus(record.dueDate);
        var itemClass = dueInfo.status === 'overdue' ? 'overdue' : '';
        var dueDateClass = '';
        var dueText = formatDate(record.dueDate);
        var statusHtml = '';

        if (dueInfo.status === 'overdue') {
            dueDateClass = 'overdue-date';
            dueText += ' (逾期' + Math.abs(dueInfo.daysLeft) + '天)';
            statusHtml = '<span class="status-badge status-overdue">已逾期</span>';
        } else if (dueInfo.status === 'warning') {
            dueDateClass = 'warning-date';
            dueText += ' (剩余' + dueInfo.daysLeft + '天)';
            statusHtml = '<span class="status-badge status-warning">即将到期</span>';
        } else {
            statusHtml = '<span class="status-badge status-normal">正常借阅中</span>';
        }

        var item = document.createElement('div');
        item.className = 'borrow-item ' + itemClass;
        item.style.animationDelay = (index * 0.08) + 's';
        item.innerHTML =
            '<div class="book-icon-small">📖</div>' +
            '<div class="borrow-info">' +
                '<div class="borrow-book-name">' + record.bookName + '</div>' +
                '<div class="borrow-author">' + (record.author || '') + '</div>' +
                '<div class="borrow-dates">' +
                    '<span class="date-item"><span class="date-label">借阅:</span> ' + formatDate(record.borrowDate) + '</span>' +
                    '<span class="date-item"><span class="date-label">应还:</span> <span class="due-date ' + dueDateClass + '">' + dueText + '</span></span>' +
                '</div>' +
            '</div>' +
            '<div class="borrow-status-area">' +
                statusHtml +
                '<button onclick="returnBook(' + record.id + ', \'' + record.bookName.replace(/'/g, "\\'") + '\')" class="return-btn">归还图书</button>' +
            '</div>';
        listEl.appendChild(item);
    });
}

function returnBook(recordId, bookName) {
    ajaxPost('${pageContext.request.contextPath}/return', {action:'return', recordId: recordId}, function(resp) {
        if (resp.success) {
            showMessage('《' + bookName + '》归还成功！', true);
            loadBorrowRecords();
        } else {
            showMessage(resp.message || '归还失败', false);
        }
    });
}

function showLoading(show) {
    document.getElementById('loadingSpinner').style.display = show ? 'block' : 'none';
}

function showEmpty(show) {
    document.getElementById('emptyBookshelf').style.display = show ? 'block' : 'none';
}

loadBorrowRecords();
</script>
</body>
</html>
