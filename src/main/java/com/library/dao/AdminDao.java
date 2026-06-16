package com.library.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.library.model.Admin;
import com.library.util.DBUtil;

public class AdminDao {

    public Admin findByUsernameAndPassword(String username, String password) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Admin admin = null;

        try {
            conn = DBUtil.getConnection();
            System.out.println("[AdminDao] 数据库连接成功");
            String sql = "SELECT * FROM admin WHERE username = ? AND password = ?";
            System.out.println("[AdminDao] 执行SQL: " + sql);
            System.out.println("[AdminDao] 查询条件: username=" + username);
            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if (rs.next()) {
                System.out.println("[AdminDao] 找到用户: " + rs.getString("username"));
                admin = new Admin();
                admin.setId(rs.getInt("id"));
                admin.setUsername(rs.getString("username"));
                admin.setPassword(rs.getString("password"));
                admin.setName(rs.getString("name"));
            } else {
                System.out.println("[AdminDao] 未找到用户: " + username);
            }
        } catch (Exception e) {
            System.err.println("[AdminDao] 数据库连接失败: " + e.getClass().getName());
            System.err.println("[AdminDao] 错误消息: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        System.out.println("[AdminDao] 返回: " + (admin != null ? "Admin对象" : "null"));
        return admin;
    }

    public Admin findByUsername(String username) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Admin admin = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM admin WHERE username = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            rs = ps.executeQuery();

            if (rs.next()) {
                admin = new Admin();
                admin.setId(rs.getInt("id"));
                admin.setUsername(rs.getString("username"));
                admin.setPassword(rs.getString("password"));
                admin.setName(rs.getString("name"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return admin;
    }

    public boolean insert(Admin admin) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO admin (username, password, name) VALUES (?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, admin.getUsername());
            ps.setString(2, admin.getPassword());
            ps.setString(3, admin.getName());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }

        return false;
    }
}
