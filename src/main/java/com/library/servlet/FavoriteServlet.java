package com.library.servlet;

import com.library.model.Favorite;
import com.library.model.Reader;
import com.library.service.FavoriteService;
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

@WebServlet("/favorite")
public class FavoriteServlet extends HttpServlet {

    private FavoriteService favoriteService = new FavoriteService();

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
        int readerId = reader.getId();
        String action = request.getParameter("action");
        PrintWriter out = response.getWriter();

        try {
            if ("add".equals(action)) {
                String bookIdStr = request.getParameter("bookId");
                if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                    out.write("{\"success\":false,\"message\":\"缺少bookId参数\"}");
                    out.flush();
                    return;
                }
                int bookId = Integer.parseInt(bookIdStr.trim());
                favoriteService.addFavorite(readerId, bookId);
                out.write("{\"success\":true,\"message\":\"收藏成功\"}");

            } else if ("remove".equals(action)) {
                String bookIdStr = request.getParameter("bookId");
                if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                    out.write("{\"success\":false,\"message\":\"缺少bookId参数\"}");
                    out.flush();
                    return;
                }
                int bookId = Integer.parseInt(bookIdStr.trim());
                favoriteService.removeFavorite(readerId, bookId);
                out.write("{\"success\":true,\"message\":\"取消收藏成功\"}");

            } else if ("list".equals(action)) {
                List<Favorite> favorites = favoriteService.getMyFavorites(readerId);
                StringBuilder sb = new StringBuilder();
                sb.append("{\"success\":true,\"message\":\"获取成功\",\"data\":[");
                for (int i = 0; i < favorites.size(); i++) {
                    if (i > 0) sb.append(",");
                    Favorite f = favorites.get(i);
                    sb.append("{");
                    sb.append("\"id\":").append(f.getId()).append(",");
                    sb.append("\"readerId\":").append(f.getReaderId()).append(",");
                    sb.append("\"bookId\":").append(f.getBookId()).append(",");
                    sb.append("\"createdAt\":").append(JSONUtil.toJSONString(f.getCreatedAt()));
                    // 扩展字段（JOIN book表）
                    sb.append(",\"bookName\":").append(JSONUtil.toJSONString(f.getBookName())).append(",");
                    sb.append("\"author\":").append(JSONUtil.toJSONString(f.getAuthor())).append(",");
                    sb.append("\"category\":").append(JSONUtil.toJSONString(f.getCategory()));
                    sb.append("}");
                }
                sb.append("]}");
                out.write(sb.toString());

            } else if ("check".equals(action)) {
                String bookIdStr = request.getParameter("bookId");
                if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                    out.write("{\"success\":false,\"message\":\"缺少bookId参数\"}");
                    out.flush();
                    return;
                }
                int bookId = Integer.parseInt(bookIdStr.trim());
                boolean favorited = favoriteService.isFavorited(readerId, bookId);
                out.write("{\"success\":true,\"message\":\"查询成功\",\"data\":{\"favorited\":" + favorited + "}}");

            } else {
                out.write("{\"success\":false,\"message\":\"未知操作\"}");
            }
        } catch (NumberFormatException e) {
            out.write("{\"success\":false,\"message\":\"参数格式错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\":false,\"message\":\"系统错误\"}");
        }

        out.flush();
    }
}
