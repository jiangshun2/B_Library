package com.library.dao;

import com.library.model.Book;
import com.library.util.DBUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class BookDao {

    public List<Book> findByPage(String keyword, String category, int pageNum, int pageSize) {
        List<Book> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT * FROM book WHERE 1=1");

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (book_name LIKE ? OR author LIKE ?)");
            }
            if (category != null && !category.trim().isEmpty()) {
                sql.append(" AND category = ?");
            }

            int offset = (pageNum - 1) * pageSize;
            if (pageNum > 0 && pageSize > 0) {
                sql.append(" LIMIT ").append(pageSize).append(" OFFSET ").append(offset);
            }

            ps = conn.prepareStatement(sql.toString());
            int index = 1;

            if (keyword != null && !keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                ps.setString(index++, like);
                ps.setString(index++, like);
            }
            if (category != null && !category.trim().isEmpty()) {
                ps.setString(index++, category.trim());
            }

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(rowToBook(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return list;
    }

    public int count(String keyword, String category) {
        int count = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM book WHERE 1=1");

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (book_name LIKE ? OR author LIKE ?)");
            }
            if (category != null && !category.trim().isEmpty()) {
                sql.append(" AND category = ?");
            }

            ps = conn.prepareStatement(sql.toString());
            int index = 1;

            if (keyword != null && !keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                ps.setString(index++, like);
                ps.setString(index++, like);
            }
            if (category != null && !category.trim().isEmpty()) {
                ps.setString(index++, category.trim());
            }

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

    public Book findById(Integer id) {
        Book book = null;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM book WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                book = rowToBook(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return book;
    }

    public boolean updateStock(Integer bookId, int change) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE book SET stock = stock + ? WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, change);
            ps.setInt(2, bookId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public boolean insert(Book book) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO book (book_name, isbn, author, publisher, category, stock) VALUES (?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, book.getBookName());
            ps.setString(2, book.getIsbn());
            ps.setString(3, book.getAuthor());
            ps.setString(4, book.getPublisher());
            ps.setString(5, book.getCategory());
            ps.setInt(6, book.getStock() != null ? book.getStock() : 0);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public boolean update(Book book) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE book SET book_name=?, isbn=?, author=?, publisher=?, category=?, stock=? WHERE id=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, book.getBookName());
            ps.setString(2, book.getIsbn());
            ps.setString(3, book.getAuthor());
            ps.setString(4, book.getPublisher());
            ps.setString(5, book.getCategory());
            ps.setInt(6, book.getStock() != null ? book.getStock() : 0);
            ps.setInt(7, book.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public boolean deleteById(Integer id) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM book WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public List<String> getDistinctCategories() {
        List<String> categories = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT DISTINCT category FROM book WHERE category IS NOT NULL AND category != '' ORDER BY category";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                categories.add(rs.getString("category"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return categories;
    }

    private Book rowToBook(ResultSet rs) throws Exception {
        Book book = new Book();
        book.setId(rs.getInt("id"));
        book.setBookName(rs.getString("book_name"));
        book.setIsbn(rs.getString("isbn"));
        book.setAuthor(rs.getString("author"));
        book.setPublisher(rs.getString("publisher"));
        book.setCategory(rs.getString("category"));
        book.setStock(rs.getInt("stock"));
        return book;
    }
}
