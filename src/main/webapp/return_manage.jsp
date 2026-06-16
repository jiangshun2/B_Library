<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书归还管理 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <%@ include file="common/header.jsp" %>

    <main class="main-content">
        <h2 class="page-title">图书归还管理</h2>

        <div class="search-bar">
            <input type="text" id="keyword" placeholder="按书名或读者信息搜索...">
            <button onclick="loadBorrows(1)" class="search-btn">搜索</button>
        </div>

        <table class="book-table">
            <thead>
                <tr>
                    <th>ID</th><th>图书名称</th><th>读者编号</th><th>读者姓名</th><th>借阅时间</th><th>应还日期</th><th>状态</th><th>操作</th>
                </tr>
            </thead>
            <tbody id="tableBody"></tbody>
        </table>

        <div class="pagination" id="pagination"></div>
    </main>
</div>

<div id="messageBox" class="message-box">
    <span id="messageText"></span>
</div>

<script src="${pageContext.request.contextPath}/js/common.js"></script>
<script>
var currentPage = 1;

function loadBorrows(page) {
    currentPage = page;
    ajaxGet('${pageContext.request.contextPath}/return', {
        action:'list', pageNum:page, pageSize:10,
        keyword: document.getElementById('keyword').value
    }, function(resp) {
        renderTable(resp.borrows);
        renderPagination(resp.pageNum, resp.pages, resp.total);
    });
}

function renderTable(borrows) {
    var tbody = document.getElementById('tableBody');
    if (!borrows || borrows.length === 0) {
        tbody.innerHTML = '<tr><td colspan="8" class="no-data">暂无在借记录</td></tr>';
        return;
    }
    var html = '';
    var now = new Date();
    borrows.forEach(function(b) {
        var dueTime = new Date(b.dueTime);
        var isOverdue = dueTime < now;
        var statusClass = isOverdue ? 'overdue' : '';
        var statusText = isOverdue ? '已逾期' : '正常';
        html += '<tr class="' + statusClass + '">' +
            '<td>' + b.id + '</td>' +
            '<td>' + b.bookName + '</td>' +
            '<td>' + b.readerNo + '</td>' +
            '<td>' + b.readerName + '</td>' +
            '<td>' + b.borrowTime + '</td>' +
            '<td>' + b.dueTime + '</td>' +
            '<td><span class="status-tag' + (isOverdue?' overdue-tag':'') + '">' + statusText + '</span></td>' +
            '<td><button onclick="returnBook(' + b.id + ')" class="return-btn">归还</button></td>' +
        '</tr>';
    });
    tbody.innerHTML = html;
}

function renderPagination(pageNum, pages, total) {
    var pag = document.getElementById('pagination');
    var html = '<span class="total-info">共 ' + total + ' 条</span>';
    if (pages > 1) {
        html += '<button onclick="loadBorrows(1)" ' + (pageNum===1?'disabled':'') + ' class="page-btn">首页</button>';
        html += '<button onclick="loadBorrows(' + (pageNum-1) + ')" ' + (pageNum===1?'disabled':'') + ' class="page-btn">上一页</button>';
        for (var i = Math.max(1,pageNum-2); i <= Math.min(pages,pageNum+2); i++) {
            html += '<button onclick="loadBorrows(' + i + ')" class="page-btn' + (i===pageNum?' active':'') + '">' + i + '</button>';
        }
        html += '<button onclick="loadBorrows(' + (pageNum+1) + ')" ' + (pageNum===pages?'disabled':'') + ' class="page-btn">下一页</button>';
        html += '<button onclick="loadBorrows(' + pages + ')" ' + (pageNum===pages?'disabled':'') + ' class="page-btn">末页</button>';
    }
    pag.innerHTML = html;
}

function returnBook(borrowId) {
    if (!confirm('确认归还该图书吗？')) return;
    ajaxPost('${pageContext.request.contextPath}/return', {
        action:'return', borrowId: borrowId
    }, function(resp) {
        showMessage(resp.message, resp.success);
        if (resp.success) loadBorrows(currentPage);
    });
}

loadBorrows(1);
</script>
</body>
</html>
