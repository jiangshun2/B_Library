package com.library.servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.library.model.Reader;
import com.library.util.JSONUtil;

/**
 * 读者端通用 Servlet
 * - GET  /reader/login → 转发到登录页
 * - POST /reader/login → 登录验证
 * - GET  /reader/logout → 退出登录（清除session）
 * - POST /reader/register → 读者注册
 */
@WebServlet("/reader/*")
public class ReaderLoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();

        // 退出登录
        if ("/logout".equals(pathInfo)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.removeAttribute("reader");
                session.invalidate();
            }
            response.sendRedirect(request.getContextPath() + "/login.jsp?role=reader");
            return;
        }

        // 转发到登录页
        request.getRequestDispatcher("/reader_login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        System.out.println("=== [ReaderLoginServlet.doPost 被调用] ===");
        System.out.println("  RequestURI : " + request.getRequestURI());
        System.out.println("  ContextPath : " + request.getContextPath());
        System.out.println("  ServletPath : " + request.getServletPath());
        System.out.println("  PathInfo    : " + request.getPathInfo());
        System.out.println("  Method      : " + request.getMethod());
        System.out.println("  ContentType : " + request.getContentType());

        // 打印所有参数
        java.util.Enumeration<String> paramNames = request.getParameterNames();
        System.out.println("  参数列表:");
        while (paramNames.hasMoreElements()) {
            String name = paramNames.nextElement();
            System.out.println("    " + name + " = [" + request.getParameter(name) + "]");
        }

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String pathInfo = request.getPathInfo();
        System.out.println("  匹配 pathInfo: [" + pathInfo + "]");

        // 登录处理
        if ("/login".equals(pathInfo)) {
            System.out.println("  -> 进入 handleLogin()");
            handleLogin(request, response);
            return;
        }

        // 读者注册（表单提交，重定向方式）
        if ("/register".equals(pathInfo)) {
            handleRegister(request, response);
            return;
        }

        // 读者信息查询
        String action = request.getParameter("action");
        if ("info".equals(action)) {
            handleGetInfo(request, response);
            return;
        }

        PrintWriter out = response.getWriter();
        out.write("{\"success\":false,\"message\":\"未知操作\"}");
        out.flush();
    }

    /**
     * 处理读者登录
     */
    private void handleLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        com.library.dao.ReaderDao readerDao = new com.library.dao.ReaderDao();
        String readerNo = request.getParameter("readerNo");
        String password = request.getParameter("password");

        PrintWriter out = response.getWriter();

        if (readerNo == null || readerNo.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            out.write("{\"success\":false,\"message\":\"读者号和密码不能为空\",\"redirect\":\"\"}");
            out.flush();
            return;
        }

        try {
            Reader reader = readerDao.findByReaderNo(readerNo.trim());
            System.out.println("[LoginDebug] 输入 readerNo=[" + readerNo.trim() + "] password=[" + password + "]");
            System.out.println("[LoginDebug] 查询结果 reader=" + (reader != null ? "id=" + reader.getId() + ",pwd=[" + reader.getPassword() + "]" : "null"));

            if (reader != null && password.equals(reader.getPassword())) {
                // TODO: 课程设计阶段使用明文比对，生产环境应使用 BCrypt/MD5 等哈希算法
                // 示例: BCrypt.checkpw(password, reader.getPasswordHash())
                HttpSession session = request.getSession();
                session.setAttribute("reader", reader);
                out.write("{\"success\":true,\"message\":\"登录成功\",\"redirect\":\"" + request.getContextPath() + "/reader_home.jsp\"}");
            } else {
                out.write("{\"success\":false,\"message\":\"读者号或密码错误\",\"redirect\":\"" + request.getContextPath() + "/login.jsp?role=reader&error=读者号或密码错误\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\":false,\"message\":\"系统错误，请稍后重试\",\"redirect\":\"\"}");
        }

        out.flush();
    }

    /**
     * 返回当前登录读者的信息
     */
    private void handleGetInfo(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        PrintWriter out = response.getWriter();

        if (session == null || session.getAttribute("reader") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write(JSONUtil.resultToJSON(false, "未登录"));
            out.flush();
            return;
        }

        Reader reader = (Reader) session.getAttribute("reader");
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

        StringBuilder sb = new StringBuilder();
        sb.append("{\"success\":true,\"message\":\"获取成功\",");
        sb.append("\"reader\":{");
        sb.append("\"id\":").append(reader.getId()).append(",");
        sb.append("\"readerNo\":").append(JSONUtil.toJSONString(reader.getReaderNo())).append(",");
        sb.append("\"name\":").append(JSONUtil.toJSONString(reader.getName())).append(",");
        sb.append("\"phone\":").append(JSONUtil.toJSONString(reader.getPhone())).append(",");
        sb.append("\"maxBorrow\":").append(reader.getMaxBorrow() != null ? reader.getMaxBorrow() : 5).append(",");
        sb.append("\"currentBorrow\":").append(reader.getCurrentBorrow() != null ? reader.getCurrentBorrow() : 0);
        sb.append("}}");
        out.write(sb.toString());
        out.flush();
    }

    /**
     * 处理读者注册
     */
    private void handleRegister(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // 校验
        if (name == null || name.trim().isEmpty()) {
            redirectWithParam(request, response, "error", "姓名不能为空");
            return;
        }
        if (password == null || password.length() < 6) {
            redirectWithParam(request, response, "error", "密码长度不能少于6位");
            return;
        }
        if (!password.equals(confirmPassword)) {
            redirectWithParam(request, response, "error", "两次输入的密码不一致");
            return;
        }

        try {
            com.library.dao.ReaderDao readerDao = new com.library.dao.ReaderDao();

            // 自动生成读者编号：R + 3位序号（查询当前最大编号）
            int nextNo = readerDao.getNextReaderNo();
            String readerNo = "R" + String.format("%03d", nextNo);

            Reader newReader = new Reader();
            newReader.setReaderNo(readerNo);
            newReader.setName(name.trim());
            newReader.setPhone(phone != null ? phone.trim() : "");
            newReader.setPassword(password);
            newReader.setMaxBorrow(5);
            newReader.setCurrentBorrow(0);

            boolean success = readerDao.add(newReader);
            if (success) {
                // 注册成功，跳转到登录页并提示
                redirectWithParam(request, response, "success",
                    "注册成功！您的读者编号是 " + readerNo + "，请使用该编号登录");
            } else {
                redirectWithParam(request, response, "error", "注册失败，请稍后重试");
            }
        } catch (Exception e) {
            e.printStackTrace();
            redirectWithParam(request, response, "error", "系统错误，请稍后重试");
        }
    }

    /**
     * 带参数重定向到登录页
     */
    private void redirectWithParam(HttpServletRequest req, HttpServletResponse resp,
                                     String key, String value) throws IOException {
        StringBuilder url = new StringBuilder(req.getContextPath());
        url.append("/login.jsp?role=reader&").append(key).append("=")
           .append(java.net.URLEncoder.encode(value, "UTF-8"));
        resp.sendRedirect(url.toString());
    }
}
