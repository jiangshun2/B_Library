package com.library.servlet;

import com.library.dao.BorrowDao;
import com.library.model.Borrow;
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
import java.util.List;

@WebServlet("/borrow")
public class BorrowServlet extends HttpServlet {

    private BorrowService borrowService = new BorrowService();
    private BorrowDao borrowDao = new BorrowDao();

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

        String action = request.getParameter("action");
        PrintWriter out = response.getWriter();

        try {
            // ===== 管理员操作：借阅图书（原有逻辑）=====
            if ("borrow".equals(action)) {
                HttpSession session = request.getSession(false);
                if (session == null || session.getAttribute("admin") == null) {
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    out.write(JSONUtil.resultToJSON(false, "未登录"));
                    out.flush();
                    return;
                }

                String readerNo = request.getParameter("readerNo");
                String bookIdStr = request.getParameter("bookId");

                Integer bookId = null;
                if (bookIdStr != null && !bookIdStr.trim().isEmpty()) {
                    bookId = Integer.parseInt(bookIdStr.trim());
                }

                String result = borrowService.borrowBook(readerNo, bookId);
                boolean success = result.startsWith("借阅成功");
                out.write(JSONUtil.resultToJSON(success, result));

            // ===== 读者操作：我的在借记录（书架页用）=====
            } else if ("myBorrows".equals(action)) {
                HttpSession session = request.getSession(false);
                if (session == null || session.getAttribute("reader") == null) {
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    out.write(JSONUtil.resultToJSON(false, "未登录"));
                    out.flush();
                    return;
                }

                Reader reader = (Reader) session.getAttribute("reader");
                List<Borrow> borrows = borrowDao.findActiveByReaderId(reader.getId());

                StringBuilder sb = new StringBuilder();
                sb.append("{\"success\":true,\"message\":\"获取成功\",\"records\":[");
                for (int i = 0; i < borrows.size(); i++) {
                    if (i > 0) sb.append(",");
                    sb.append(borrowToRecordJSON(borrows.get(i)));
                }
                sb.append("]}");
                out.write(sb.toString());

            // ===== 读者操作：借阅历史（个人中心足迹页用）=====
            } else if ("history".equals(action)) {
                HttpSession session = request.getSession(false);
                if (session == null || session.getAttribute("reader") == null) {
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    out.write(JSONUtil.resultToJSON(false, "未登录"));
                    out.flush();
                    return;
                }

                Reader reader = (Reader) session.getAttribute("reader");
                String filter = request.getParameter("filter"); // all/month/three_month
                if (filter == null) filter = "all";
                // 前端传 quarter，后端接收 three_month
                if ("quarter".equals(filter)) filter = "three_month";

                List<Borrow> borrows = borrowDao.findHistoryByReaderId(reader.getId(), filter);

                StringBuilder sb = new StringBuilder();
                sb.append("{\"success\":true,\"message\":\"获取成功\",\"records\":[");
                for (int i = 0; i < borrows.size(); i++) {
                    if (i > 0) sb.append(",");
                    sb.append(borrowToHistoryJSON(borrows.get(i)));
                }
                sb.append("]}");
                out.write(sb.toString());

            } else {
                out.write(JSONUtil.resultToJSON(false, "未知操作"));
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.write(JSONUtil.resultToJSON(false, "系统错误"));
        }

        out.flush();
    }

    /**
     * 书架页用的借阅记录JSON格式
     */
    private String borrowToRecordJSON(Borrow b) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"id\":").append(b.getId()).append(",");
        sb.append("\"bookId\":").append(b.getBookId()).append(",");
        sb.append("\"bookName\":").append(JSONUtil.toJSONString(b.getBookName())).append(",");
        sb.append("\"author\":").append(JSONUtil.toJSONString(b.getReaderName())).append(",");
        sb.append("\"borrowDate\":").append(
            JSONUtil.toJSONString(b.getBorrowTime() != null ?
                new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(b.getBorrowTime()) : null)).append(",");
        sb.append("\"dueDate\":").append(
            JSONUtil.toJSONString(b.getDueTime() != null ?
                new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(b.getDueTime()) : null)).append(",");
        sb.append("\"returnDate\":").append(
            JSONUtil.toJSONString(b.getReturnTime() != null ?
                new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(b.getReturnTime()) : null));
        sb.append("}");
        return sb.toString();
    }

    /**
     * 个人中心足迹页用的借阅记录JSON格式
     */
    private String borrowToHistoryJSON(Borrow b) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"id\":").append(b.getId()).append(",");
        sb.append("\"bookName\":").append(JSONUtil.toJSONString(b.getBookName())).append(",");
        sb.append("\"borrowDate\":").append(
            JSONUtil.toJSONString(b.getBorrowTime() != null ?
                new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(b.getBorrowTime()) : null)).append(",");
        sb.append("\"returnDate\":").append(
            JSONUtil.toJSONString(b.getReturnTime() != null ?
                new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(b.getReturnTime()) : null));
        sb.append("}");
        return sb.toString();
    }
}
