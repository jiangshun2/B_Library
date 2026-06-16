package com.library.servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.json.JSONArray;
import org.json.JSONObject;

import com.library.dao.BookDao;
import com.library.model.Book;

@WebServlet("/category")
public class CategoryServlet extends HttpServlet {

    private BookDao bookDao = new BookDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            PrintWriter out = resp.getWriter();
            out.write("{\"success\":false,\"message\":\"未登录\"}");
            out.flush();
            return;
        }

        PrintWriter out = resp.getWriter();

        String action = req.getParameter("action");
        JSONObject result = new JSONObject();

        if ("list".equals(action)) {
            // 返回分类列表
            List<String> categories = bookDao.getDistinctCategories();
            JSONArray catArray = new JSONArray();
            for (String c : categories) {
                catArray.put(c);
            }
            out.write(catArray.toString());

        } else if ("listBooks".equals(action)) {
            // 返回分类下的图书分页列表
            String keyword = req.getParameter("keyword");
            String category = req.getParameter("category");
            int pageNum = 1;
            int pageSize = 10;
            try {
                if (req.getParameter("pageNum") != null) {
                    pageNum = Integer.parseInt(req.getParameter("pageNum"));
                }
                if (req.getParameter("pageSize") != null) {
                    pageSize = Integer.parseInt(req.getParameter("pageSize"));
                }
            } catch (NumberFormatException e) {
                // 使用默认值
            }

            List<Book> books = bookDao.findByPage(keyword, category, pageNum, pageSize);
            int total = bookDao.count(keyword, category);
            int pages = (int) Math.ceil((double) total / pageSize);

            JSONArray booksArray = new JSONArray();
            for (Book b : books) {
                JSONObject bookJson = new JSONObject();
                bookJson.put("id", b.getId());
                bookJson.put("bookName", b.getBookName());
                bookJson.put("isbn", b.getIsbn());
                bookJson.put("author", b.getAuthor());
                bookJson.put("publisher", b.getPublisher());
                bookJson.put("category", b.getCategory());
                bookJson.put("stock", b.getStock());
                booksArray.put(bookJson);
            }

            JSONObject respData = new JSONObject();
            respData.put("books", booksArray);
            respData.put("pageNum", pageNum);
            respData.put("pageSize", pageSize);
            respData.put("pages", pages);
            respData.put("total", total);
            out.write(respData.toString());

        } else {
            result.put("success", false);
            result.put("message", "未知操作");
            out.write(result.toString());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            PrintWriter out = resp.getWriter();
            out.write("{\"success\":false,\"message\":\"未登录\"}");
            out.flush();
            return;
        }

        PrintWriter out = resp.getWriter();

        String action = req.getParameter("action");
        JSONObject result = new JSONObject();

        if ("update".equals(action)) {
            String bookIdStr = req.getParameter("bookId");
            String category = req.getParameter("category");

            if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                result.put("success", false);
                result.put("message", "图书ID不能为空");
                out.write(result.toString());
                return;
            }

            try {
                Integer bookId = Integer.parseInt(bookIdStr);
                Book book = bookDao.findById(bookId);
                if (book == null) {
                    result.put("success", false);
                    result.put("message", "图书不存在");
                    out.write(result.toString());
                    return;
                }

                book.setCategory(category != null ? category.trim() : "");
                boolean success = bookDao.update(book);

                result.put("success", success);
                result.put("message", success ? "分类更新成功" : "分类更新失败");
                out.write(result.toString());

            } catch (NumberFormatException e) {
                result.put("success", false);
                result.put("message", "无效的图书ID");
                out.write(result.toString());
            }

        } else {
            result.put("success", false);
            result.put("message", "未知操作");
            out.write(result.toString());
        }
    }
}
