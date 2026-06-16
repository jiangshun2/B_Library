<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书借阅管理 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <%@ include file="common/header.jsp" %>

    <main class="main-content">
        <h2 class="page-title">图书借阅管理</h2>

        <div class="search-bar">
            <input type="text" id="keyword" placeholder="按书名或作者搜索...">
            <select id="categoryFilter" onchange="loadBooks(1)">
                <option value="">全部分类</option>
            </select>
            <button onclick="loadBooks(1)" class="search-btn">搜索</button>
        </div>

        <table class="book-table">
            <thead>
                <tr>
                    <th>ID</th><th>书名</th><th>ISBN</th><th>作者</th><th>出版社</th><th>分类</th><th>库存</th><th>操作</th>
                </tr>
            </thead>
            <tbody id="bookTableBody"></tbody>
        </table>

        <div class="pagination" id="pagination"></div>
    </main>
</div>

<div id="borrowModal" class="modal">
    <div class="modal-content">
        <span class="close-btn" onclick="closeModal()">&times;</span>
        <h3>借阅图书</h3>
        <p id="borrowBookInfo"></p>
        <div class="form-group">
            <label for="readerNo">读者编号</label>
            <input type="text" id="readerNo" placeholder="请输入读者编号">
        </div>
        <button onclick="confirmBorrow()" class="submit-btn">确认借阅</button>
    </div>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentPage = 1, currentBookId = null;

function loadCategories() {
    ajaxGet('${pageContext.request.contextPath}/bookManage', {action:'categories'}, function(resp) {
        var sel = document.getElementById('categoryFilter');
        resp.forEach(function(c) {
            var opt = document.createElement('option');
            opt.value = c;
            opt.textContent = c;
            sel.appendChild(opt);
        });
    });
}

function loadBooks(page) {
    currentPage = page;
    ajaxGet('${pageContext.request.contextPath}/bookManage', {
        action:'list', pageNum:page, pageSize:10,
        keyword: document.getElementById('keyword').value,
        category: document.getElementById('categoryFilter').value
    }, function(resp) {
        renderTable(resp.books);
        renderPagination(resp.pageNum, resp.pages, resp.total);
    });
}

function renderTable(books) {
    var tbody = document.getElementById('bookTableBody');
    if (!books || books.length === 0) {
        tbody.innerHTML = '<tr><td colspan="8" class="no-data">暂无数据</td></tr>';
        return;
    }
    var html = '';
    books.forEach(function(b) {
        var disabled = b.stock <= 0;
        html += '<tr>' +
            '<td>' + b.id + '</td>' +
            '<td>' + b.bookName + '</td>' +
            '<td>' + b.isbn + '</td>' +
            '<td>' + b.author + '</td>' +
            '<td>' + b.publisher + '</td>' +
            '<td>' + (b.category || '-') + '</td>' +
            '<td>' + b.stock + '</td>' +
            '<td><button onclick="openBorrowModal(' + b.id + ', \'' + b.bookName + '\', ' + b.stock + ')" ' +
                'class="borrow-btn" ' + (disabled?'disabled':'') + '>' +
                (disabled?'无库存':'借阅') + '</button></td>' +
        '</tr>';
    });
    tbody.innerHTML = html;
}

function renderPagination(pageNum, pages, total) {
    var pag = document.getElementById('pagination');
    var html = '<span class="total-info">共 ' + total + ' 条</span>';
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

function openBorrowModal(bookId, bookName, stock) {
    if (stock <= 0) { showMessage('库存不足，无法借阅', false); return; }
    currentBookId = bookId;
    document.getElementById('borrowBookInfo').textContent = '图书：' + bookName;
    document.getElementById('readerNo').value = '';
    document.getElementById('borrowModal').style.display = 'block';
}

function confirmBorrow() {
    var readerNo = document.getElementById('readerNo').value.trim();
    if (!readerNo) { showMessage('请输入读者编号', false); return; }
    ajaxPost('${pageContext.request.contextPath}/borrow', {
        readerNo: readerNo, bookId: currentBookId
    }, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) { closeModal(); loadBooks(currentPage); }
    });
}

function closeModal() {
    document.getElementById('borrowModal').style.display = 'none';
}

window.onclick = function(e) {
    if (e.target === document.getElementById('borrowModal')) closeModal();
}

loadCategories();
loadBooks(1);
</script>
</body>
</html>
