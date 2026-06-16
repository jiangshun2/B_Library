<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者管理 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <%@ include file="common/header.jsp" %>

    <main class="main-content">
        <div class="page-header">
            <h2 class="page-title">读者管理</h2>
            <button onclick="openAddModal()" class="add-btn">+ 添加读者</button>
        </div>

        <div class="search-bar">
            <input type="text" id="keyword" placeholder="按读者编号或姓名搜索...">
            <button onclick="loadReaders(1)" class="search-btn">搜索</button>
        </div>

        <table class="book-table">
            <thead>
                <tr>
                    <th>ID</th><th>读者编号</th><th>姓名</th><th>电话</th><th>最大借阅数</th><th>当前借阅数</th><th>操作</th>
                </tr>
            </thead>
            <tbody id="tableBody"></tbody>
        </table>

        <div class="pagination" id="pagination"></div>
    </main>
</div>

<div id="readerModal" class="modal">
    <div class="modal-content" style="width:440px">
        <span class="close-btn" onclick="closeModal()">&times;</span>
        <h3 id="modalTitle">添加读者</h3>
        <input type="hidden" id="editReaderId">
        <div class="form-group"><label>读者编号</label><input type="text" id="formReaderNo" placeholder="如 R006"></div>
        <div class="form-group"><label>姓名</label><input type="text" id="formName" placeholder="请输入姓名"></div>
        <div class="form-group"><label>电话</label><input type="text" id="formPhone" placeholder="请输入电话"></div>
        <div class="form-group"><label>最大借阅数</label><input type="number" id="formMaxBorrow" value="5" min="1"></div>
        <button onclick="saveReader()" class="submit-btn">保存</button>
    </div>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentPage = 1;

function loadReaders(page) {
    currentPage = page;
    ajaxGet('${pageContext.request.contextPath}/reader', {
        action:'list', pageNum:page, pageSize:10,
        keyword: document.getElementById('keyword').value
    }, function(resp) {
        renderTable(resp.readers);
        renderPagination(resp.pageNum, resp.pages, resp.total);
    });
}

function renderTable(readers) {
    var tbody = document.getElementById('tableBody');
    if (!readers || readers.length === 0) {
        tbody.innerHTML = '<tr><td colspan="7" class="no-data">暂无数据</td></tr>';
        return;
    }
    var html = '';
    readers.forEach(function(r) {
        html += '<tr>' +
            '<td>' + r.id + '</td>' +
            '<td>' + r.readerNo + '</td>' +
            '<td>' + r.name + '</td>' +
            '<td>' + (r.phone || '-') + '</td>' +
            '<td>' + r.maxBorrow + '</td>' +
            '<td>' + r.currentBorrow + '</td>' +
            '<td>' +
                '<button onclick="openEditModal(' + r.id + ')" class="edit-btn">编辑</button> ' +
                '<button onclick="deleteReader(' + r.id + ')" class="delete-btn">删除</button>' +
            '</td>' +
        '</tr>';
    });
    tbody.innerHTML = html;
}

function renderPagination(pageNum, pages, total) {
    var pag = document.getElementById('pagination');
    var html = '<span class="total-info">共 ' + total + ' 条</span>';
    if (pages > 1) {
        html += '<button onclick="loadReaders(1)" ' + (pageNum===1?'disabled':'') + ' class="page-btn">首页</button>';
        html += '<button onclick="loadReaders(' + (pageNum-1) + ')" ' + (pageNum===1?'disabled':'') + ' class="page-btn">上一页</button>';
        for (var i = Math.max(1,pageNum-2); i <= Math.min(pages,pageNum+2); i++) {
            html += '<button onclick="loadReaders(' + i + ')" class="page-btn' + (i===pageNum?' active':'') + '">' + i + '</button>';
        }
        html += '<button onclick="loadReaders(' + (pageNum+1) + ')" ' + (pageNum===pages?'disabled':'') + ' class="page-btn">下一页</button>';
        html += '<button onclick="loadReaders(' + pages + ')" ' + (pageNum===pages?'disabled':'') + ' class="page-btn">末页</button>';
    }
    pag.innerHTML = html;
}

function openAddModal() {
    document.getElementById('modalTitle').textContent = '添加读者';
    document.getElementById('editReaderId').value = '';
    document.getElementById('formReaderNo').value = '';
    document.getElementById('formName').value = '';
    document.getElementById('formPhone').value = '';
    document.getElementById('formMaxBorrow').value = '5';
    document.getElementById('readerModal').style.display = 'block';
}

function openEditModal(id) {
    ajaxGet('${pageContext.request.contextPath}/reader', {action:'get', id:id}, function(r) {
        document.getElementById('modalTitle').textContent = '编辑读者';
        document.getElementById('editReaderId').value = r.id;
        document.getElementById('formReaderNo').value = r.readerNo;
        document.getElementById('formName').value = r.name;
        document.getElementById('formPhone').value = r.phone || '';
        document.getElementById('formMaxBorrow').value = r.maxBorrow;
        document.getElementById('readerModal').style.display = 'block';
    });
}

function saveReader() {
    var id = document.getElementById('editReaderId').value;
    var data = {
        action: id ? 'edit' : 'add',
        id: id,
        readerNo: document.getElementById('formReaderNo').value,
        name: document.getElementById('formName').value,
        phone: document.getElementById('formPhone').value,
        maxBorrow: document.getElementById('formMaxBorrow').value
    };
    ajaxPost('${pageContext.request.contextPath}/reader', data, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) { closeModal(); loadReaders(currentPage); }
    });
}

function deleteReader(id) {
    if (!confirm('确定删除该读者吗？')) return;
    ajaxPost('${pageContext.request.contextPath}/reader', {action:'delete', id:id}, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) loadReaders(currentPage);
    });
}

function closeModal() {
    document.getElementById('readerModal').style.display = 'none';
}

window.onclick = function(e) {
    if (e.target === document.getElementById('readerModal')) closeModal();
}

loadReaders(1);
</script>
</body>
</html>
