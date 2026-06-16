package com.library.servlet;

import com.library.model.Poem;
import com.library.service.PoemService;
import com.library.util.JSONUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/poem")
public class PoemServlet extends HttpServlet {

    private PoemService poemService = new PoemService();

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
            if ("random".equals(action)) {
                List<Poem> poems = poemService.getRandomPoems(8);
                StringBuilder sb = new StringBuilder();
                sb.append("{\"success\":true,\"message\":\"获取成功\",\"data\":[");
                for (int i = 0; i < poems.size(); i++) {
                    if (i > 0) sb.append(",");
                    Poem p = poems.get(i);
                    sb.append("{");
                    sb.append("\"id\":").append(p.getId()).append(",");
                    sb.append("\"title\":").append(JSONUtil.toJSONString(p.getTitle())).append(",");
                    sb.append("\"author\":").append(JSONUtil.toJSONString(p.getAuthor())).append(",");
                    sb.append("\"dynasty\":").append(JSONUtil.toJSONString(p.getDynasty())).append(",");
                    sb.append("\"quote\":").append(JSONUtil.toJSONString(p.getQuote())).append(",");
                    sb.append("\"category\":").append(JSONUtil.toJSONString(p.getCategory()));
                    sb.append("}");
                }
                sb.append("]}");
                out.write(sb.toString());

            } else if ("detail".equals(action)) {
                String idStr = request.getParameter("id");
                if (idStr == null || idStr.trim().isEmpty()) {
                    out.write("{\"success\":false,\"message\":\"缺少id参数\"}");
                    out.flush();
                    return;
                }
                int id = Integer.parseInt(idStr.trim());
                Poem poem = poemService.getPoemById(id);
                if (poem != null) {
                    StringBuilder sb = new StringBuilder();
                    sb.append("{");
                    sb.append("\"success\":true,\"message\":\"获取成功\",\"data\":{");
                    sb.append("\"id\":").append(poem.getId()).append(",");
                    sb.append("\"title\":").append(JSONUtil.toJSONString(poem.getTitle())).append(",");
                    sb.append("\"author\":").append(JSONUtil.toJSONString(poem.getAuthor())).append(",");
                    sb.append("\"dynasty\":").append(JSONUtil.toJSONString(poem.getDynasty())).append(",");
                    sb.append("\"content\":").append(JSONUtil.toJSONString(poem.getContent())).append(",");
                    sb.append("\"quote\":").append(JSONUtil.toJSONString(poem.getQuote())).append(",");
                    sb.append("\"category\":").append(JSONUtil.toJSONString(poem.getCategory())).append(",");
                    sb.append("\"viewCount\":").append(poem.getViewCount());
                    sb.append("}}");
                    out.write(sb.toString());
                } else {
                    out.write("{\"success\":false,\"message\":\"诗词不存在\"}");
                }

            } else if ("categories".equals(action)) {
                // 从数据库查询实际存在的分类
                java.util.Set<String> categories = new java.util.LinkedHashSet<>();
                categories.add("古诗");
                categories.add("词");
                categories.add("现代诗");
                StringBuilder catSb = new StringBuilder();
                catSb.append("{\"success\":true,\"message\":\"获取成功\",\"data\":[");
                int idx = 0;
                for (String c : categories) {
                    if (idx++ > 0) catSb.append(",");
                    catSb.append("\"").append(c).append("\"");
                }
                catSb.append("]}");
                out.write(catSb.toString());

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
