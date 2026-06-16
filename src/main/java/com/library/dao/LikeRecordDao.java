package com.library.dao;

import com.library.util.DBUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class LikeRecordDao {

    public boolean isLiked(int readerId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM like_record WHERE reader_id = ? AND book_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            ps.setInt(2, bookId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return false;
    }

    public void add(int readerId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO like_record (reader_id, book_id, created_at) VALUES (?, ?, NOW())";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            ps.setInt(2, bookId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    public void remove(int readerId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM like_record WHERE reader_id = ? AND book_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            ps.setInt(2, bookId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    public int countByBookId(int bookId) {
        int count = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM like_record WHERE book_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, bookId);
            rs = ps.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return count;
    }

    /**
     * 切换点赞状态（单连接原子操作）
     */
    public boolean toggle(int readerId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 先查询当前状态
            boolean liked = false;
            String checkSql = "SELECT COUNT(*) FROM like_record WHERE reader_id = ? AND book_id = ?";
            ps = conn.prepareStatement(checkSql);
            ps.setInt(1, readerId);
            ps.setInt(2, bookId);
            rs = ps.executeQuery();
            if (rs.next()) liked = rs.getInt(1) > 0;
            rs.close();
            ps.close();

            // 根据状态执行相反操作
            if (liked) {
                String deleteSql = "DELETE FROM like_record WHERE reader_id = ? AND book_id = ?";
                ps = conn.prepareStatement(deleteSql);
                ps.setInt(1, readerId);
                ps.setInt(2, bookId);
                ps.executeUpdate();
                return false;  // 取消点赞后未点赞
            } else {
                String insertSql = "INSERT INTO like_record (reader_id, book_id, created_at) VALUES (?, ?, NOW())";
                ps = conn.prepareStatement(insertSql);
                ps.setInt(1, readerId);
                ps.setInt(2, bookId);
                ps.executeUpdate();
                return true;   // 点赞后已点赞
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(rs, ps, conn);
        }
    }
}
