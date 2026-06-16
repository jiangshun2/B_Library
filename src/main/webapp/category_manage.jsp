<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书分类管理 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <%@ include file="common/header.jsp" %>

    <main class="main-content">
        <h2 class="page-title">图书分类管理</h2>

        <div class="category-layout">
            <div class="category-sidebar">
                <h3>分类列表</h3>
                <ul id="categoryList"></ul>
            </div>

            <div class="category-main">
                <h3 id="selectedCategoryTitle">请选择分类</h3>
                <table class="book-table">
                    <thead>
                        <tr>
                            <th>ID</th><th>书名</th><th>作者</th><th>出版社</th><th>当前分类</th><th>操作</th>
                        </tr>
                    </thead>
                    <tbody id="bookTableBody"></tbody>
                </table>
                <div class="pagination" id="pagination"></div>
            </div>
        </div>
    </main>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentCategory = '';
var currentPage = 1;

function loadCategories() {
    ajaxGet('${pageContext.request.contextPath}/category', {action:'list'}, function(cats) {
        var ul = document.getElementById('categoryList');
        ul.innerHTML = '<li class="category-item' + (currentCategory===''?' active':'') + '" onclick="selectCategory(\'\')">全部</li>';
        cats.forEach(function(c) {
            ul.innerHTML += '<li class="category-item' + (currentCategory===c?' active':'') + '" onclick="selectCategory(\'' + c + '\')">' + c + '</li>';
        });
    });
}

function selectCategory(cat) {
    currentCategory = cat;
    document.getElementById('selectedCategoryTitle').textContent = cat || '全部图书';
    loadCategories();
    loadBooks(1);
}

function loadBooks(page) {
    currentPage = page;
    ajaxGet('${pageContext.request.contextPath}/category', {
        action:'listBooks', pageNum:page, pageSize:10,
        category: currentCategory || undefined
    }, function(resp) {
        renderTable(resp.books);
        renderPagination(resp.pageNum, resp.pages, resp.total);
    });
}

function renderTable(books) {
    var tbody = document.getElementById('bookTableBody');
    if (!books || books.length === 0) {
        tbody.innerHTML = '<tr><td colspan="6" class="no-data">暂无数据</td></tr>';
        return;
    }
    var allCats = [];
    var catItems = document.querySelectorAll('.category-item:not(:first-child)');
    catItems.forEach(function(li) { allCats.push(li.textContent); });

    var html = '';
    books.forEach(function(b) {
        var options = '<option value="">无分类</option>';
        allCats.forEach(function(c) {
            options += '<option value="' + c + '"' + (b.category===c?' selected':'') + '>' + c + '</option>';
        });
        // 添加当前分类作为选项（如果不在列表中）
        if (b.category && allCats.indexOf(b.category) === -1) {
            options += '<option value="' + b.category + '" selected>' + b.category + '</option>';
        }
        html += '<tr>' +
            '<td>' + b.id + '</td>' +
            '<td>' + b.bookName + '</td>' +
            '<td>' + b.author + '</td>' +
            '<td>' + b.publisher + '</td>' +
            '<td>' +
                '<select id="cat_' + b.id + '" onchange="updateCategory(' + b.id + ', this.value)" style="padding:4px 8px;border:1px solid #ddd;border-radius:4px;font-size:13px">' +
                    options +
                '</select>' +
            '</td>' +
            '<td>' +
                '<input type="text" id="newCat_' + b.id + '" placeholder="新分类" style="padding:4px 8px;border:1px solid #ddd;border-radius:4px;font-size:13px;width:80px">' +
                '<button onclick="updateCategory(' + b.id + ', document.getElementById(\'newCat_' + b.id + '\').value)" class="edit-btn" style="margin-left:4px">设置</button>' +
            '</td>' +
        '</tr>';
    });
    tbody.innerHTML = html;
}

function updateCategory(bookId, category) {
    if (!category || !category.trim()) {
        showMessage('请选择或输入分类', false);
        return;
    }
    ajaxPost('${pageContext.request.contextPath}/category', {
        action:'update', bookId:bookId, category:category.trim()
    }, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) { loadCategories(); loadBooks(currentPage); }
    });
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

loadCategories();
loadBooks(1);
</script>
</body>
</html>
