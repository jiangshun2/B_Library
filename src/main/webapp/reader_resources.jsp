<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书资源 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .book-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin-top: 20px;
        }

        .book-card {
            background: #fff;
            border: 1px solid #e4eae5;
            border-radius: var(--radius-card);
            overflow: hidden;
            transition: transform 0.22s, box-shadow 0.22s, border-color 0.22s;
            animation: cardStagger 0.58s ease-out both;
        }

        .book-card:hover {
            transform: translateY(-5px);
            border-color: var(--color-green);
            box-shadow: var(--shadow-card);
        }

        .book-cover {
            height: 180px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 48px;
            color: #fff;
            position: relative;
            overflow: hidden;
        }

        .book-cover::before {
            content: '';
            position: absolute;
            inset: 0;
            opacity: 0.9;
        }

        .book-cover.cover-1::before { background: linear-gradient(135deg, #1c7c49 0%, #0a1712 100%); }
        .book-cover.cover-2::before { background: linear-gradient(135deg, #2d8f5e 0%, #1a5c38 100%); }
        .book-cover.cover-3::before { background: linear-gradient(135deg, #0f7a3b 0%, #064d24 100%); }
        .book-cover.cover-4::before { background: linear-gradient(135deg, #31cf6a 0%, #1a8c42 100%); }
        .book-cover.cover-5::before { background: linear-gradient(135deg, #062418 0%, #0b3d25 100%); }

        .book-cover span {
            position: relative;
            z-index: 1;
        }

        .book-info {
            padding: 18px;
        }

        .book-title {
            color: var(--color-ink);
            font-size: 16px;
            font-weight: 800;
            margin-bottom: 6px;
            line-height: 1.3;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .book-author {
            color: var(--color-muted);
            font-size: 13px;
            margin-bottom: 10px;
        }

        .book-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 14px;
        }

        .category-tag {
            display: inline-flex;
            padding: 3px 10px;
            background: var(--color-mint);
            border: 1px solid #c8f0d8;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            color: var(--color-green-dark);
        }

        .stock-info {
            font-size: 13px;
            font-weight: 700;
            color: var(--color-text);
        }

        .stock-info.low-stock {
            color: #e67e22;
        }

        .stock-info.out-stock {
            color: #9f1f1f;
        }

        .book-actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .action-btn {
            flex: 1;
            min-height: 36px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 4px;
            border: 0;
            border-radius: var(--radius-control);
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
            padding: 0 10px;
        }

        .btn-borrow {
            flex: 2;
            color: #06130d;
            background: var(--color-green);
        }

        .btn-borrow:hover:not(:disabled) {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(49, 207, 106, 0.24);
            background: #38d873;
        }

        .btn-borrow:disabled {
            color: #87908a;
            background: #e4e9e5;
            cursor: not-allowed;
        }

        .btn-favorite, .btn-like {
            color: var(--color-ink);
            background: var(--color-soft);
            border: 1px solid var(--color-line);
        }

        .btn-favorite.active, .btn-like.active {
            color: #fff;
            background: var(--color-green);
            border-color: var(--color-green);
        }

        .btn-favorite:hover, .btn-like:hover {
            transform: translateY(-1px);
            border-color: var(--color-green);
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--color-muted);
        }

        .empty-state-icon {
            font-size: 64px;
            margin-bottom: 16px;
        }

        .empty-state-text {
            font-size: 16px;
            font-weight: 700;
            margin-bottom: 8px;
            color: var(--color-text);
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

        @media (max-width: 1024px) {
            .book-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 640px) {
            .book-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
<div class="container">
    <%@ include file="reader_header.jsp" %>

    <main class="main-content">
        <h2 class="page-title">图书资源</h2>

        <div class="search-bar">
            <input type="text" id="keyword" placeholder="搜索书名或作者...">
            <select id="categoryFilter">
                <option value="">全部分类</option>
            </select>
            <button onclick="loadBooks(1)" class="search-btn">搜索</button>
        </div>

        <div id="loadingSpinner" class="loading-spinner">
            <div class="spinner"></div>
            <p style="margin-top: 12px;">加载中...</p>
        </div>

        <div id="bookGrid" class="book-grid" style="display:none;"></div>

        <div id="emptyState" class="empty-state" style="display:none;">
            <div class="empty-state-icon">📚</div>
            <div class="empty-state-text">暂无匹配的图书</div>
            <p>试试其他关键词或分类吧</p>
        </div>

        <div class="pagination" id="pagination"></div>
    </main>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentPage = 1;
var favoriteStatus = {};
var likeStatus = {};

function loadCategories() {
    ajaxGet('${pageContext.request.contextPath}/bookManage', {action:'categories'}, function(resp) {
        var sel = document.getElementById('categoryFilter');
        if (resp && resp.length > 0) {
            resp.forEach(function(c) {
                var opt = document.createElement('option');
                opt.value = c;
                opt.textContent = c;
                sel.appendChild(opt);
            });
        }
    });
}

function loadBooks(page) {
    currentPage = page;
    showLoading(true);

    ajaxGet('${pageContext.request.contextPath}/bookManage', {
        action:'list', pageNum:page, pageSize:9,
        keyword: document.getElementById('keyword').value,
        category: document.getElementById('categoryFilter').value
    }, function(resp) {
        showLoading(false);
        if (resp.books && resp.books.length > 0) {
            renderBookGrid(resp.books);
            renderPagination(resp.pageNum, resp.pages, resp.total);
            loadInteractionStatus(resp.books);
        } else {
            showEmpty(true);
            document.getElementById('pagination').innerHTML = '';
        }
    });
}

function renderBookGrid(books) {
    var grid = document.getElementById('bookGrid');
    showEmpty(false);
    grid.style.display = 'grid';
    grid.innerHTML = '';

    books.forEach(function(b, index) {
        var coverClass = 'cover-' + ((index % 5) + 1);
        var stockClass = b.stock <= 0 ? 'out-stock' : (b.stock <= 3 ? 'low-stock' : '');
        var stockText = b.stock <= 0 ? '无库存' : ('库存: ' + b.stock);
        var borrowDisabled = b.stock <= 0 ? 'disabled' : '';

        var card = document.createElement('div');
        card.className = 'book-card';
        card.style.animationDelay = (index * 0.08) + 's';
        card.innerHTML =
            '<div class="book-cover ' + coverClass + '"><span>📖</span></div>' +
            '<div class="book-info">' +
                '<div class="book-title" title="' + b.bookName + '">' + b.bookName + '</div>' +
                '<div class="book-author">' + (b.author || '未知作者') + '</div>' +
                '<div class="book-meta">' +
                    '<span class="category-tag">' + (b.category || '未分类') + '</span>' +
                    '<span class="stock-info ' + stockClass + '">' + stockText + '</span>' +
                '</div>' +
                '<div class="book-actions">' +
                    '<button onclick="borrowBook(' + b.id + ', \'' + b.bookName.replace(/'/g, "\\'") + '\')" ' +
                        'class="action-btn btn-borrow" ' + borrowDisabled + '>📖 借阅</button>' +
                    '<button onclick="toggleFavorite(' + b.id + ', this)" ' +
                        'class="action-btn btn-favorite" data-book-id="' + b.id + '">⭐ 收藏</button>' +
                    '<button onclick="toggleLike(' + b.id + ', this)" ' +
                        'class="action-btn btn-like" data-book-id="' + b.id + '">👍 <span class="like-count">0</span></button>' +
                '</div>' +
            '</div>';
        grid.appendChild(card);
    });
}

function loadInteractionStatus(books) {
    books.forEach(function(b) {
        checkFavoriteStatus(b.id);
        checkLikeStatus(b.id);
    });
}

function checkFavoriteStatus(bookId) {
    ajaxGet('${pageContext.request.contextPath}/favorite', {action:'check', bookId: bookId}, function(resp) {
        if (resp && resp.data && resp.data.favorited) {
            favoriteStatus[bookId] = true;
            updateFavoriteButton(bookId, true);
        } else {
            favoriteStatus[bookId] = false;
        }
    }, function() {});
}

function checkLikeStatus(bookId) {
    ajaxGet('${pageContext.request.contextPath}/like', {action:'status', bookId: bookId}, function(resp) {
        if (resp && resp.data) {
            likeStatus[bookId] = resp.data.liked || false;
            updateLikeButton(bookId, resp.data.liked, resp.data.likeCount || 0);
        }
    }, function() {});
}

function toggleFavorite(bookId, btn) {
    var isFav = favoriteStatus[bookId];
    var action = isFav ? 'remove' : 'add';

    ajaxPost('${pageContext.request.contextPath}/favorite', {action: action, bookId: bookId}, function(resp) {
        if (resp.success !== false) {
            favoriteStatus[bookId] = !isFav;
            updateFavoriteButton(bookId, !isFav);
            showMessage(isFav ? '已取消收藏' : '收藏成功', true);
        } else {
            showMessage(resp.message || '操作失败', false);
        }
    });
}

function updateFavoriteButton(bookId, isActive) {
    var btns = document.querySelectorAll('.btn-favorite[data-book-id="' + bookId + '"]');
    btns.forEach(function(btn) {
        if (isActive) {
            btn.classList.add('active');
            btn.innerHTML = '⭐ 已收藏';
        } else {
            btn.classList.remove('active');
            btn.innerHTML = '⭐ 收藏';
        }
    });
}

function toggleLike(bookId, btn) {
    var isLiked = likeStatus[bookId];

    ajaxPost('${pageContext.request.contextPath}/like', {action:'toggle', bookId: bookId}, function(resp) {
        if (resp && resp.data) {
            likeStatus[bookId] = resp.data.liked;
            updateLikeButton(bookId, resp.data.liked, resp.data.likeCount || 0);
            showMessage(isLiked ? '取消点赞' : '点赞成功', true);
        }
    });
}

function updateLikeButton(bookId, isActive, count) {
    var btns = document.querySelectorAll('.btn-like[data-book-id="' + bookId + '"]');
    btns.forEach(function(btn) {
        var countSpan = btn.querySelector('.like-count');
        if (isActive) {
            btn.classList.add('active');
            btn.innerHTML = '👍 <span class="like-count">' + count + '</span>';
        } else {
            btn.classList.remove('active');
            btn.innerHTML = '👍 <span class="like-count">' + count + '</span>';
        }
    });
}

function borrowBook(bookId, bookName) {
    ajaxPost('${pageContext.request.contextPath}/reader/borrow', {action:'borrow', bookId: bookId}, function(resp) {
        if (resp.success) {
            showMessage('借阅《' + bookName + '》成功！', true);
            loadBooks(currentPage);
        } else {
            showMessage(resp.message || '借阅失败', false);
        }
    });
}

function renderPagination(pageNum, pages, total) {
    var pag = document.getElementById('pagination');
    var html = '<span class="total-info">共 ' + total + ' 本图书</span>';
    if (pages > 1) {
        html += '<button onclick="loadBooks(1)" ' + (pageNum===1?'disabled':'') + ' class="page-btn">首页</button>';
        html += '<button onclick="loadBooks(' + (pageNum-1) + ')" ' + (pageNum===1?'disabled':'') + ' class="page-btn">上一页</button>';
        for (var i = Math.max(1,pageNum-2); i <= Math.min(pages,pageNum+2); i++) {
            html += '<button onclick="loadBooks(' + i + ')" class="page-btn' + (i===pageNum?' active':'') + '">' + i + '</button>';
        }
        html += '<button onclick="loadBooks(' + (pageNum+1) + ')" ' + (pageNum===pages?'disabled':'') + ' class="page-btn">下一页</button>';
        html += '<button onclick="loadBooks(' + pages + ')" ' + (pageNum===pages?'disabled':'') + ' class="page-btn">末页</button>';
    }
    pag.innerHTML = html;
}

function showLoading(show) {
    document.getElementById('loadingSpinner').style.display = show ? 'block' : 'none';
    if (show) {
        document.getElementById('bookGrid').style.display = 'none';
        showEmpty(false);
    }
}

function showEmpty(show) {
    document.getElementById('emptyState').style.display = show ? 'block' : 'none';
}

document.getElementById('keyword').addEventListener('keypress', function(e) {
    if (e.key === 'Enter') loadBooks(1);
});

loadCategories();
loadBooks(1);
</script>
</body>
</html>
