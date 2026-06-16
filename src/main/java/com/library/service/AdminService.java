package com.library.service;

import com.library.dao.AdminDao;
import com.library.model.Admin;

public class AdminService {
    
    private AdminDao adminDao = new AdminDao();
    
    public Admin login(String username, String password) {
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            return null;
        }
        return adminDao.findByUsernameAndPassword(username.trim(), password.trim());
    }

    public String register(String username, String password, String name) {
        if (username == null || username.trim().isEmpty()) {
            return "用户名不能为空";
        }
        if (password == null || password.trim().isEmpty()) {
            return "密码不能为空";
        }
        if (name == null || name.trim().isEmpty()) {
            return "姓名不能为空";
        }
        username = username.trim();
        password = password.trim();
        name = name.trim();

        if (username.length() < 3) {
            return "用户名长度不能少于3位";
        }
        if (password.length() < 6) {
            return "密码长度不能少于6位";
        }

        Admin exist = adminDao.findByUsername(username);
        if (exist != null) {
            return "用户名已存在";
        }

        Admin admin = new Admin();
        admin.setUsername(username);
        admin.setPassword(password);
        admin.setName(name);

        if (adminDao.insert(admin)) {
            return null;
        }
        return "注册失败，请重试";
    }
}
