package com.library.servlet;

import com.library.dao.BookDao;
import com.library.dao.BorrowDao;
import com.library.dao.ReaderDao;
import com.library.model.Book;
import com.library.model.Borrow;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/**
 * AI 智能问答 Servlet
 * 对接 Agnes AI 大模型（兼容OpenAI协议），结合图书馆数据库数据提供智能问答服务
 */
@WebServlet("/ai/chat")
public class AiChatServlet extends HttpServlet {

    private static final String API_URL = "https://apihub.agnes-ai.com/v1/chat/completions";
    private static final String MODEL_ID = "agnes-2.0-flash";
    private static final String API_KEY = "sk-6ZPaY6mFya1shYzYbRCCS1hwUQVrm3lGyZYdVi47mJQAC5jq";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        JSONObject result = new JSONObject();

        try {
            // 读取前端传来的问题（form-urlencoded 格式）
            String question = req.getParameter("question");
            if (question == null) question = "";
            question = question.trim();

            if (question.isEmpty()) {
                result.put("success", false);
                result.put("message", "请输入问题");
                resp.getWriter().write(result.toString());
                return;
            }

            // 构建数据库上下文
            String dbContext = buildDbContext();

            // 调用Agnes AI API
            String aiResponse = callAgnesApi(question, dbContext);

            result.put("success", true);
            result.put("reply", aiResponse);

        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "AI 服务异常: " + e.getMessage());
        }

        resp.getWriter().write(result.toString());
    }

    /**
     * 查询数据库构建当前图书馆数据上下文
     */
    private String buildDbContext() {
        BookDao bookDao = new BookDao();
        BorrowDao borrowDao = new BorrowDao();
        ReaderDao readerDao = new ReaderDao();

        StringBuilder context = new StringBuilder();
        context.append("你是「智能图书助手」，基于以下图书馆实时数据回答用户问题。\n\n");

        context.append("=== 图书馆统计数据 ===\n");

        // 图书总量和总库存
        int totalBooks = bookDao.count("", "");
        List<Book> allBooks = bookDao.findByPage("", "", 1, 1000);
        int totalStock = 0;
        StringBuilder bookList = new StringBuilder();
        for (Book b : allBooks) {
            totalStock += b.getStock();
            bookList.append(String.format("- 《%s》 作者:%s 出版社:%s 分类:%s 库存:%d本\n",
                    b.getBookName(), b.getAuthor(), b.getPublisher(),
                    b.getCategory() != null ? b.getCategory() : "未分类", b.getStock()));
        }

        context.append(String.format("图书种类总数: %d 种\n", totalBooks));
        context.append(String.format("图书库存总量: %d 本\n\n", totalStock));

        // 借阅统计
        int activeBorrows = borrowDao.countActiveBorrows("");
        List<Borrow> activeBorrowList = borrowDao.findActiveBorrows("", 1, 1000);
        context.append(String.format("当前在借数量: %d 本\n", activeBorrows));
        context.append(String.format("当前可借阅: %d 本\n\n", totalStock - activeBorrows));

        // 在借详情
        if (!activeBorrowList.isEmpty()) {
            context.append("--- 当前借阅记录 ---\n");
            for (Borrow b : activeBorrowList) {
                context.append(String.format("- 读者[%s] 借了《%s》，应还时间: %s\n",
                        b.getReaderName(), b.getBookName(),
                        b.getDueTime() != null ? b.getDueTime().toString().replace(".0", "") : "未知"));
            }
            context.append("\n");
        }

        // 分类统计
        List<String> categories = bookDao.getDistinctCategories();
        context.append("--- 图书分类 ---\n");
        for (String cat : categories) {
            int count = bookDao.count("", cat);
            int catStock = 0;
            for (Book b : allBooks) {
                if (cat.equals(b.getCategory())) {
                    catStock += b.getStock();
                }
            }
            context.append(String.format("- %s: %d种/%d本\n", cat, count, catStock));
        }
        context.append("\n");

        // 图书列表（用于推荐）
        context.append("--- 全部图书列表(可用于推荐) ---\n");
        context.append(bookList.toString());
        context.append("\n");

        context.append("=== 回答要求 ===\n");
        context.append("1. 基于以上数据回答，不要编造数据\n");
        context.append("2. 如果用户问借书/还书/管理等操作，引导他们使用对应功能页面\n");
        context.append("3. 推荐书籍时从上述图书列表中选择，说明作者、分类和剩余库存\n");
        context.append("4. 回答简洁友好，使用中文，适当使用emoji增加亲和力\n");
        context.append("5. 如果涉及数量计算，请基于上述数据准确计算后回答\n");

        return context.toString();
    }

    /**
     * 调用 Agnes AI 大模型API（兼容OpenAI协议）
     */
    private String callAgnesApi(String userQuestion, String dbContext) throws IOException {
        URL url = new URL(API_URL);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json; charset=utf-8");
        conn.setRequestProperty("Authorization", "Bearer " + API_KEY);
        conn.setDoOutput(true);
        conn.setConnectTimeout(15000);
        conn.setReadTimeout(30000);

        // 构建消息
        JSONArray messages = new JSONArray();
        messages.put(new JSONObject()
                .put("role", "system")
                .put("content", dbContext));
        messages.put(new JSONObject()
                .put("role", "user")
                .put("content", userQuestion));

        JSONObject requestBody = new JSONObject();
        requestBody.put("model", MODEL_ID);
        requestBody.put("messages", messages);
        requestBody.put("max_tokens", 1024);
        requestBody.put("temperature", 0.7);

        // 发送请求
        try (OutputStream os = conn.getOutputStream()) {
            os.write(requestBody.toString().getBytes(StandardCharsets.UTF_8));
            os.flush();
        }

        // 读取响应
        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            BufferedReader responseReader = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
            StringBuilder responseSb = new StringBuilder();
            String responseLine;
            while ((responseLine = responseReader.readLine()) != null) {
                responseSb.append(responseLine);
            }
            responseReader.close();

            JSONObject jsonResponse = new JSONObject(responseSb.toString());
            JSONArray choices = jsonResponse.optJSONArray("choices");
            if (choices != null && choices.length() > 0) {
                JSONObject message = choices.getJSONObject(0).optJSONObject("message");
                if (message != null) {
                    return message.optString("content", "抱歉，我暂时无法回答这个问题。");
                }
            }
            return "抱歉，AI 返回了异常响应。";
        } else {
            BufferedReader errorReader = new BufferedReader(
                    new InputStreamReader(conn.getErrorStream(), StandardCharsets.UTF_8));
            StringBuilder errorSb = new StringBuilder();
            String errorLine;
            while ((errorLine = errorReader.readLine()) != null) {
                errorSb.append(errorLine);
            }
            errorReader.close();
            throw new IOException("Agnes AI API调用失败 HTTP " + responseCode + ": " + errorSb.toString());
        }
    }
}
