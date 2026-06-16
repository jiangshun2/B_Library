package com.library.servlet;

import com.library.model.Admin;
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

@WebServlet("/bookList")
public class BookListServlet extends HttpServlet {
    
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
        if (session == null || session.getAttribute("admin") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            PrintWriter out = response.getWriter();
            out.write(JSONUtil.resultToJSON(false, "未登录"));
            out.flush();
            return;
        }
        
        String keyword = request.getParameter("keyword");
        String pageNumStr = request.getParameter("pageNum");
        String pageSizeStr = request.getParameter("pageSize");
        
        int pageNum = 1;
        int pageSize = 10;
        
        if (pageNumStr != null && !pageNumStr.trim().isEmpty()) {
            try {
                pageNum = Integer.parseInt(pageNumStr.trim());
            } catch (NumberFormatException e) {
                pageNum = 1;
            }
        }
        
        if (pageSizeStr != null && !pageSizeStr.trim().isEmpty()) {
            try {
                pageSize = Integer.parseInt(pageSizeStr.trim());
            } catch (NumberFormatException e) {
                pageSize = 10;
            }
        }
        
        List<Book> books = bookService.findByPage(keyword, null, pageNum, pageSize);
        int total = bookService.count(keyword, null);
        
        PrintWriter out = response.getWriter();
        out.write(JSONUtil.pageResultToJSON(books, total, pageNum, pageSize));
        out.flush();
    }
}
