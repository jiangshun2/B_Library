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
    <title>图书列表 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <h1>图书馆管理系统</h1>
            <div class="user-info">
                <span>欢迎，<%= admin.getName() %></span>
                <a href="${pageContext.request.contextPath}/login" class="logout-btn">退出登录</a>
            </div>
        </header>
        
        <main class="main-content">
            <div class="search-bar">
                <input type="text" id="keyword" placeholder="按书名或作者搜索...">
                <button onclick="searchBooks()" class="search-btn">搜索</button>
            </div>
            
            <table class="book-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>书名</th>
                        <th>ISBN</th>
                        <th>作者</th>
                        <th>出版社</th>
                        <th>库存</th>
                        <th>操作</th>
                    </tr>
                </thead>
                <tbody id="bookTableBody">
                </tbody>
            </table>
            
            <div class="pagination" id="pagination">
            </div>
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
        let currentPage = 1;
        let currentBookId = null;
        
        function loadBooks(page) {
            currentPage = page;
            const keyword = document.getElementById('keyword').value;
            const data = {
                pageNum: page,
                pageSize: 10
            };
            if (keyword.trim()) {
                data.keyword = keyword.trim();
            }
            
            ajaxGet('${pageContext.request.contextPath}/bookList', data, function(response) {
                renderTable(response.books);
                renderPagination(response.pageNum, response.pages, response.total);
            }, function() {
                showMessage('加载图书列表失败', false);
            });
        }
        
        function searchBooks() {
            loadBooks(1);
        }
        
        function renderTable(books) {
            const tbody = document.getElementById('bookTableBody');
            if (!books || books.length === 0) {
                tbody.innerHTML = '<tr><td colspan="7" class="no-data">暂无数据</td></tr>';
                return;
            }
            
            let html = '';
            books.forEach(function(book) {
                html += '<tr>' +
                    '<td>' + book.id + '</td>' +
                    '<td>' + book.bookName + '</td>' +
                    '<td>' + book.isbn + '</td>' +
                    '<td>' + book.author + '</td>' +
                    '<td>' + book.publisher + '</td>' +
                    '<td>' + book.stock + '</td>' +
                    '<td>' +
                        '<button onclick="openBorrowModal(' + book.id + ', \'' + book.bookName + '\', ' + book.stock + ')" ' +
                        'class="borrow-btn" ' + (book.stock <= 0 ? 'disabled' : '') + '>' +
                        (book.stock <= 0 ? '无库存' : '借阅') +
                        '</button>' +
                    '</td>' +
                '</tr>';
            });
            tbody.innerHTML = html;
        }
        
        function renderPagination(pageNum, pages, total) {
            const pagination = document.getElementById('pagination');
            let html = '<span class="total-info">共 ' + total + ' 条记录</span>';
            
            if (pages > 1) {
                html += '<button onclick="loadBooks(1)" ' + (pageNum === 1 ? 'disabled' : '') + ' class="page-btn">首页</button>';
                html += '<button onclick="loadBooks(' + (pageNum - 1) + ')" ' + (pageNum === 1 ? 'disabled' : '') + ' class="page-btn">上一页</button>';
                
                const start = Math.max(1, pageNum - 2);
                const end = Math.min(pages, pageNum + 2);
                
                for (let i = start; i <= end; i++) {
                    html += '<button onclick="loadBooks(' + i + ')" ' + (i === pageNum ? 'class="page-btn active"' : 'class="page-btn"') + '>' + i + '</button>';
                }
                
                html += '<button onclick="loadBooks(' + (pageNum + 1) + ')" ' + (pageNum === pages ? 'disabled' : '') + ' class="page-btn">下一页</button>';
                html += '<button onclick="loadBooks(' + pages + ')" ' + (pageNum === pages ? 'disabled' : '') + ' class="page-btn">末页</button>';
            }
            
            pagination.innerHTML = html;
        }
        
        function openBorrowModal(bookId, bookName, stock) {
            if (stock <= 0) {
                showMessage('库存不足，无法借阅', false);
                return;
            }
            currentBookId = bookId;
            document.getElementById('borrowBookInfo').textContent = '图书：' + bookName;
            document.getElementById('readerNo').value = '';
            document.getElementById('borrowModal').style.display = 'block';
        }
        
        function closeModal() {
            document.getElementById('borrowModal').style.display = 'none';
        }
        
        function confirmBorrow() {
            const readerNo = document.getElementById('readerNo').value.trim();
            if (!readerNo) {
                showMessage('请输入读者编号', false);
                return;
            }
            
            ajaxPost('${pageContext.request.contextPath}/borrow', {
                readerNo: readerNo,
                bookId: currentBookId
            }, function(response) {
                showMessage(response.message, response.success);
                if (response.success) {
                    closeModal();
                    loadBooks(currentPage);
                }
            }, function() {
                showMessage('借阅失败', false);
            });
        }
        
        window.onclick = function(event) {
            const modal = document.getElementById('borrowModal');
            if (event.target === modal) {
                closeModal();
            }
        }
        
        loadBooks(1);
    </script>
</body>
</html>
