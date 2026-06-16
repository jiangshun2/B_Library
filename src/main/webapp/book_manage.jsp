<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书管理 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <%@ include file="common/header.jsp" %>

    <main class="main-content">
        <div class="page-header">
            <h2 class="page-title">图书管理</h2>
            <button onclick="openAddModal()" class="add-btn">+ 添加图书</button>
        </div>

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

<div id="bookModal" class="modal">
    <div class="modal-content" style="width:480px">
        <span class="close-btn" onclick="closeModal()">&times;</span>
        <h3 id="modalTitle">添加图书</h3>
        <input type="hidden" id="editBookId">
        <div class="form-group"><label>书名</label><input type="text" id="formBookName" placeholder="请输入书名"></div>
        <div class="form-group"><label>ISBN</label><input type="text" id="formIsbn" placeholder="请输入ISBN"></div>
        <div class="form-row">
            <div class="form-group"><label>作者</label><input type="text" id="formAuthor" placeholder="请输入作者"></div>
            <div class="form-group"><label>出版社</label><input type="text" id="formPublisher" placeholder="请输入出版社"></div>
        </div>
        <div class="form-row">
            <div class="form-group"><label>分类</label><input type="text" id="formCategory" placeholder="请输入分类"></div>
            <div class="form-group"><label>库存</label><input type="number" id="formStock" value="0" min="0"></div>
        </div>
        <button onclick="saveBook()" class="submit-btn">保存</button>
    </div>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentPage = 1;

function loadCategories() {
    ajaxGet('${pageContext.request.contextPath}/bookManage', {action:'categories'}, function(resp) {
        var sel = document.getElementById('categoryFilter');
        for (var i = 0; i < resp.length; i++) {
            var opt = document.createElement('option');
            opt.value = resp[i];
            opt.textContent = resp[i];
            sel.appendChild(opt);
        }
    });
}

function loadBooks(page) {
    currentPage = page;
    var data = {
        action: 'list',
        pageNum: page,
        pageSize: 10,
        keyword: document.getElementById('keyword').value,
        category: document.getElementById('categoryFilter').value
    };
    ajaxGet('${pageContext.request.contextPath}/bookManage', data, function(resp) {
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
        html += '<tr>' +
            '<td>' + b.id + '</td>' +
            '<td>' + b.bookName + '</td>' +
            '<td>' + b.isbn + '</td>' +
            '<td>' + b.author + '</td>' +
            '<td>' + b.publisher + '</td>' +
            '<td>' + (b.category || '-') + '</td>' +
            '<td>' + b.stock + '</td>' +
            '<td>' +
                '<button onclick="openEditModal(' + b.id + ')" class="edit-btn">编辑</button> ' +
                '<button onclick="deleteBook(' + b.id + ')" class="delete-btn">删除</button>' +
            '</td>' +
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

function openAddModal() {
    document.getElementById('modalTitle').textContent = '添加图书';
    document.getElementById('editBookId').value = '';
    document.getElementById('formBookName').value = '';
    document.getElementById('formIsbn').value = '';
    document.getElementById('formAuthor').value = '';
    document.getElementById('formPublisher').value = '';
    document.getElementById('formCategory').value = '';
    document.getElementById('formStock').value = '0';
    document.getElementById('bookModal').style.display = 'block';
}

function openEditModal(id) {
    ajaxGet('${pageContext.request.contextPath}/bookManage', {action:'get', id:id}, function(b) {
        document.getElementById('modalTitle').textContent = '编辑图书';
        document.getElementById('editBookId').value = b.id;
        document.getElementById('formBookName').value = b.bookName;
        document.getElementById('formIsbn').value = b.isbn;
        document.getElementById('formAuthor').value = b.author;
        document.getElementById('formPublisher').value = b.publisher;
        document.getElementById('formCategory').value = b.category || '';
        document.getElementById('formStock').value = b.stock;
        document.getElementById('bookModal').style.display = 'block';
    });
}

function saveBook() {
    var id = document.getElementById('editBookId').value;
    var data = {
        action: id ? 'edit' : 'add',
        id: id,
        bookName: document.getElementById('formBookName').value,
        isbn: document.getElementById('formIsbn').value,
        author: document.getElementById('formAuthor').value,
        publisher: document.getElementById('formPublisher').value,
        category: document.getElementById('formCategory').value,
        stock: document.getElementById('formStock').value
    };
    ajaxPost('${pageContext.request.contextPath}/bookManage', data, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) {
            closeModal();
            loadBooks(currentPage);
            loadCategories();
        }
    });
}

function deleteBook(id) {
    if (!confirm('确定删除该图书吗？')) return;
    ajaxPost('${pageContext.request.contextPath}/bookManage', {action:'delete', id:id}, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) loadBooks(currentPage);
    });
}

function closeModal() {
    document.getElementById('bookModal').style.display = 'none';
}

window.onclick = function(e) {
    if (e.target === document.getElementById('bookModal')) closeModal();
}

loadCategories();
loadBooks(1);
</script>
</body>
</html>
