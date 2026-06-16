package com.library.servlet;

import com.library.model.Borrow;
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
import java.util.List;

@WebServlet("/return")
public class ReturnServlet extends HttpServlet {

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

        String action = request.getParameter("action");
        if (action == null) action = "list";

        PrintWriter out = response.getWriter();

        switch (action) {
            case "list":
                handleList(request, out);
                break;
            case "return":
                handleReturn(request, out);
                break;
            default:
                out.write(JSONUtil.resultToJSON(false, "未知操作"));
        }
        out.flush();
    }

    private void handleList(HttpServletRequest request, PrintWriter out) {
        String keyword = request.getParameter("keyword");
        int pageNum = parseInt(request.getParameter("pageNum"), 1);
        int pageSize = parseInt(request.getParameter("pageSize"), 10);

        List<Borrow> borrows = borrowService.getActiveBorrows(keyword, pageNum, pageSize);
        int total = borrowService.countActiveBorrows(keyword);
        out.write(JSONUtil.borrowPageResultToJSON(borrows, total, pageNum, pageSize));
    }

    private void handleReturn(HttpServletRequest request, PrintWriter out) {
        Integer borrowId = parseInt(request.getParameter("borrowId"), null);
        String message = borrowService.returnBook(borrowId);
        boolean success = "归还成功".equals(message);
        out.write(JSONUtil.resultToJSON(success, message));
    }

    private int parseInt(String value, int defaultValue) {
        if (value == null || value.trim().isEmpty()) return defaultValue;
        try { return Integer.parseInt(value.trim()); } catch (NumberFormatException e) { return defaultValue; }
    }

    private Integer parseInt(String value, Integer defaultValue) {
        if (value == null || value.trim().isEmpty()) return defaultValue;
        try { return Integer.parseInt(value.trim()); } catch (NumberFormatException e) { return defaultValue; }
    }
}
