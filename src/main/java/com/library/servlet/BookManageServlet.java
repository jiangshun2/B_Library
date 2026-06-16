package com.library.servlet;

import com.library.model.Book;
import com.library.service.BookService;
import com.library.util.JSONUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/bookManage")
public class BookManageServlet extends HttpServlet {

    private BookService bookService = new BookService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        HttpSession session = request.getSession(false);
        boolean isAdmin = session != null && session.getAttribute("admin") != null;
        boolean isReader = session != null && session.getAttribute("reader") != null;

        String action = request.getParameter("action");
        if (action == null) action = "list";

        // 读操作：admin 和 reader 均可访问
        boolean isReadAction = "list".equals(action) || "get".equals(action) || "categories".equals(action);

        if (!isAdmin && !(isReader && isReadAction)) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            PrintWriter out = response.getWriter();
            out.write(JSONUtil.resultToJSON(false, "未登录"));
            out.flush();
            return;
        }

        PrintWriter out = response.getWriter();

        switch (action) {
            case "list":
                handleList(request, out);
                break;
            case "add":
                handleAdd(request, out);
                break;
            case "edit":
                handleEdit(request, out);
                break;
            case "delete":
                handleDelete(request, out);
                break;
            case "get":
                handleGet(request, out);
                break;
            case "categories":
                handleCategories(out);
                break;
            default:
                out.write(JSONUtil.resultToJSON(false, "未知操作"));
        }
        out.flush();
    }

    private void handleList(HttpServletRequest request, PrintWriter out) {
        String keyword = request.getParameter("keyword");
        String category = request.getParameter("category");
        int pageNum = parseInt(request.getParameter("pageNum"), 1);
        int pageSize = parseInt(request.getParameter("pageSize"), 10);

        List<Book> books = bookService.findByPage(keyword, category, pageNum, pageSize);
        int total = bookService.count(keyword, category);
        out.write(JSONUtil.pageResultToJSON(books, total, pageNum, pageSize));
    }

    private void handleAdd(HttpServletRequest request, PrintWriter out) {
        Book book = new Book();
        book.setBookName(request.getParameter("bookName"));
        book.setIsbn(request.getParameter("isbn"));
        book.setAuthor(request.getParameter("author"));
        book.setPublisher(request.getParameter("publisher"));
        book.setCategory(request.getParameter("category"));
        book.setStock(parseInt(request.getParameter("stock"), 0));

        String error = bookService.addBook(book);
        out.write(JSONUtil.resultToJSON(error == null, error != null ? error : "添加成功"));
    }

    private void handleEdit(HttpServletRequest request, PrintWriter out) {
        Book book = new Book();
        book.setId(parseInt(request.getParameter("id"), null));
        book.setBookName(request.getParameter("bookName"));
        book.setIsbn(request.getParameter("isbn"));
        book.setAuthor(request.getParameter("author"));
        book.setPublisher(request.getParameter("publisher"));
        book.setCategory(request.getParameter("category"));
        book.setStock(parseInt(request.getParameter("stock"), 0));

        String error = bookService.updateBook(book);
        out.write(JSONUtil.resultToJSON(error == null, error != null ? error : "更新成功"));
    }

    private void handleDelete(HttpServletRequest request, PrintWriter out) {
        Integer id = parseInt(request.getParameter("id"), null);
        String error = bookService.deleteBook(id);
        out.write(JSONUtil.resultToJSON(error == null, error != null ? error : "删除成功"));
    }

    private void handleGet(HttpServletRequest request, PrintWriter out) {
        Integer id = parseInt(request.getParameter("id"), null);
        Book book = bookService.findById(id);
        if (book != null) {
            out.write(JSONUtil.bookToJSON(book));
        } else {
            out.write(JSONUtil.resultToJSON(false, "图书不存在"));
        }
    }

    private void handleCategories(PrintWriter out) {
        List<String> categories = bookService.getAllCategories();
        out.write(JSONUtil.categoriesToJSON(categories));
    }

    private int parseInt(String value, int defaultValue) {
        if (value == null || value.trim().isEmpty()) return defaultValue;
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private Integer parseInt(String value, Integer defaultValue) {
        if (value == null || value.trim().isEmpty()) return defaultValue;
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
