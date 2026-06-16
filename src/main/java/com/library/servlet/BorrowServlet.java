package com.library.servlet;

import com.library.service.BorrowService;
import com.library.util.JSONUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/borrow")
public class BorrowServlet extends HttpServlet {
    
    private BorrowService borrowService = new BorrowService();
    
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
        
        String readerNo = request.getParameter("readerNo");
        String bookIdStr = request.getParameter("bookId");
        
        Integer bookId = null;
        if (bookIdStr != null && !bookIdStr.trim().isEmpty()) {
            try {
                bookId = Integer.parseInt(bookIdStr.trim());
            } catch (NumberFormatException e) {
                bookId = null;
            }
        }
        
        String result = borrowService.borrowBook(readerNo, bookId);
        boolean success = result.startsWith("借阅成功");
        
        PrintWriter out = response.getWriter();
        out.write(JSONUtil.resultToJSON(success, result));
        out.flush();
    }
}
