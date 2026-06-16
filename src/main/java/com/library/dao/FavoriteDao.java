package com.library.dao;

import com.library.model.Favorite;
import com.library.util.DBUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class FavoriteDao {

    public boolean isFavorited(int readerId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM favorite WHERE reader_id = ? AND book_id = ?";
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
            String sql = "INSERT INTO favorite (reader_id, book_id, created_at) VALUES (?, ?, NOW())";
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
            String sql = "DELETE FROM favorite WHERE reader_id = ? AND book_id = ?";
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

    public List<Favorite> findByReaderId(int readerId) {
        List<Favorite> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT f.*, b.book_name, b.author, b.category, b.stock " +
                         "FROM favorite f " +
                         "JOIN book b ON f.book_id = b.id " +
                         "WHERE f.reader_id = ? " +
                         "ORDER BY f.created_at DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Favorite fav = new Favorite();
                fav.setId(rs.getInt("id"));
                fav.setReaderId(rs.getInt("reader_id"));
                fav.setBookId(rs.getInt("book_id"));
                fav.setCreatedAt(rs.getString("created_at"));
                fav.setBookName(rs.getString("book_name"));
                fav.setAuthor(rs.getString("author"));
                fav.setCategory(rs.getString("category"));
                fav.setStock(rs.getInt("stock"));
                list.add(fav);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return list;
    }

    public int countByReaderId(int readerId) {
        int count = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM favorite WHERE reader_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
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
}
