package com.library.servlet;

import com.library.model.Reader;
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

@WebServlet("/reader/borrow")
public class ReaderBorrowServlet extends HttpServlet {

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
        if (session == null || session.getAttribute("reader") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            PrintWriter out = response.getWriter();
            out.write(JSONUtil.resultToJSON(false, "未登录"));
            out.flush();
            return;
        }

        Reader reader = (Reader) session.getAttribute("reader");
        String action = request.getParameter("action");
        PrintWriter out = response.getWriter();

        try {
            if ("borrow".equals(action)) {
                String bookIdStr = request.getParameter("bookId");
                if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                    out.write("{\"success\":false,\"message\":\"缺少bookId参数\"}");
                    out.flush();
                    return;
                }

                int bookId = Integer.parseInt(bookIdStr.trim());
                String result = borrowService.borrowBook(reader.getReaderNo(), bookId);

                boolean success = result.startsWith("借阅成功");
                out.write("{\"success\":" + success + ",\"message\":\"" + result.replace("\"", "\\\"") + "\"}");

            } else {
                out.write("{\"success\":false,\"message\":\"未知操作\"}");
            }
        } catch (NumberFormatException e) {
            out.write("{\"success\":false,\"message\":\"参数格式错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\":false,\"message\":\"系统错误，请稍后重试\"}");
        }

        out.flush();
    }
}
