package com.library.servlet;

import com.library.model.Reader;
import com.library.service.ReaderService;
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

@WebServlet("/reader")
public class ReaderServlet extends HttpServlet {

    private ReaderService readerService = new ReaderService();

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
            default:
                out.write(JSONUtil.resultToJSON(false, "未知操作"));
        }
        out.flush();
    }

    private void handleList(HttpServletRequest request, PrintWriter out) {
        String keyword = request.getParameter("keyword");
        int pageNum = parseInt(request.getParameter("pageNum"), 1);
        int pageSize = parseInt(request.getParameter("pageSize"), 10);

        List<Reader> readers = readerService.findByPage(keyword, pageNum, pageSize);
        int total = readerService.count(keyword);
        out.write(JSONUtil.readerPageResultToJSON(readers, total, pageNum, pageSize));
    }

    private void handleAdd(HttpServletRequest request, PrintWriter out) {
        Reader reader = new Reader();
        reader.setReaderNo(request.getParameter("readerNo"));
        reader.setName(request.getParameter("name"));
        reader.setPhone(request.getParameter("phone"));
        reader.setMaxBorrow(parseInt(request.getParameter("maxBorrow"), 5));

        String error = readerService.addReader(reader);
        out.write(JSONUtil.resultToJSON(error == null, error != null ? error : "添加成功"));
    }

    private void handleEdit(HttpServletRequest request, PrintWriter out) {
        Reader reader = new Reader();
        reader.setId(parseInt(request.getParameter("id"), null));
        reader.setReaderNo(request.getParameter("readerNo"));
        reader.setName(request.getParameter("name"));
        reader.setPhone(request.getParameter("phone"));
        reader.setMaxBorrow(parseInt(request.getParameter("maxBorrow"), 5));

        String error = readerService.updateReader(reader);
        out.write(JSONUtil.resultToJSON(error == null, error != null ? error : "更新成功"));
    }

    private void handleDelete(HttpServletRequest request, PrintWriter out) {
        Integer id = parseInt(request.getParameter("id"), null);
        String error = readerService.deleteReader(id);
        out.write(JSONUtil.resultToJSON(error == null, error != null ? error : "删除成功"));
    }

    private void handleGet(HttpServletRequest request, PrintWriter out) {
        Integer id = parseInt(request.getParameter("id"), null);
        Reader reader = readerService.findById(id);
        if (reader != null) {
            out.write(JSONUtil.readerToJSON(reader));
        } else {
            out.write(JSONUtil.resultToJSON(false, "读者不存在"));
        }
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
