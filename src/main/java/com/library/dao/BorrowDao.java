package com.library.dao;

import com.library.model.Borrow;
import com.library.model.Reader;
import com.library.util.DBUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class BorrowDao {

    public Reader findReaderByNo(String readerNo) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Reader reader = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM reader WHERE reader_no = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, readerNo);
            rs = ps.executeQuery();

            if (rs.next()) {
                reader = new Reader();
                reader.setId(rs.getInt("id"));
                reader.setReaderNo(rs.getString("reader_no"));
                reader.setPassword(rs.getString("password"));
                reader.setName(rs.getString("name"));
                reader.setPhone(rs.getString("phone"));
                reader.setMaxBorrow(rs.getInt("max_borrow"));
                reader.setCurrentBorrow(rs.getInt("current_borrow"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return reader;
    }

    public boolean insert(Borrow borrow) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            String insertSql = "INSERT INTO borrow (reader_id, book_id, borrow_time, due_time, return_time) VALUES (?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(insertSql);
            ps.setInt(1, borrow.getReaderId());
            ps.setInt(2, borrow.getBookId());
            ps.setTimestamp(3, new Timestamp(borrow.getBorrowTime().getTime()));
            ps.setTimestamp(4, new Timestamp(borrow.getDueTime().getTime()));
            ps.setTimestamp(5, borrow.getReturnTime() != null ? new Timestamp(borrow.getReturnTime().getTime()) : null);
            ps.executeUpdate();

            String updateReaderSql = "UPDATE reader SET current_borrow = current_borrow + 1 WHERE id = ?";
            ps.close();
            ps = conn.prepareStatement(updateReaderSql);
            ps.setInt(1, borrow.getReaderId());
            ps.executeUpdate();

            String updateBookSql = "UPDATE book SET stock = stock - 1 WHERE id = ?";
            ps.close();
            ps = conn.prepareStatement(updateBookSql);
            ps.setInt(1, borrow.getBookId());
            ps.executeUpdate();

            conn.commit();
            return true;
        } catch (Exception e) {
            try {
                if (conn != null) conn.rollback();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        } finally {
            try {
                if (conn != null) conn.setAutoCommit(true);
            } catch (Exception e) {
                e.printStackTrace();
            }
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public List<Borrow> findActiveBorrows(String keyword, int pageNum, int pageSize) {
        List<Borrow> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder(
                "SELECT b.*, bk.book_name, r.name as reader_name, r.reader_no " +
                "FROM borrow b " +
                "JOIN book bk ON b.book_id = bk.id " +
                "JOIN reader r ON b.reader_id = r.id " +
                "WHERE b.return_time IS NULL"
            );

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (bk.book_name LIKE ? OR r.name LIKE ? OR r.reader_no LIKE ?)");
            }

            sql.append(" ORDER BY b.due_time ASC");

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
                ps.setString(index++, like);
            }

            rs = ps.executeQuery();

            while (rs.next()) {
                Borrow borrow = new Borrow();
                borrow.setId(rs.getInt("id"));
                borrow.setReaderId(rs.getInt("reader_id"));
                borrow.setBookId(rs.getInt("book_id"));
                borrow.setBorrowTime(rs.getTimestamp("borrow_time"));
                borrow.setDueTime(rs.getTimestamp("due_time"));
                borrow.setReturnTime(rs.getTimestamp("return_time"));
                borrow.setBookName(rs.getString("book_name"));
                borrow.setReaderName(rs.getString("reader_name"));
                borrow.setReaderNo(rs.getString("reader_no"));
                list.add(borrow);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return list;
    }

    public int countActiveBorrows(String keyword) {
        int count = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM borrow b " +
                "JOIN book bk ON b.book_id = bk.id " +
                "JOIN reader r ON b.reader_id = r.id " +
                "WHERE b.return_time IS NULL"
            );

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (bk.book_name LIKE ? OR r.name LIKE ? OR r.reader_no LIKE ?)");
            }

            ps = conn.prepareStatement(sql.toString());

            if (keyword != null && !keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                ps.setString(1, like);
                ps.setString(2, like);
                ps.setString(3, like);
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

    public boolean returnBook(Integer borrowId) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            ps = conn.prepareStatement("UPDATE borrow SET return_time = NOW() WHERE id = ?");
            ps.setInt(1, borrowId);
            ps.executeUpdate();
            ps.close();

            ps = conn.prepareStatement(
                "UPDATE book SET stock = stock + 1 WHERE id = (SELECT book_id FROM borrow WHERE id = ?)"
            );
            ps.setInt(1, borrowId);
            ps.executeUpdate();
            ps.close();

            ps = conn.prepareStatement(
                "UPDATE reader SET current_borrow = current_borrow - 1 WHERE id = (SELECT reader_id FROM borrow WHERE id = ?)"
            );
            ps.setInt(1, borrowId);
            ps.executeUpdate();

            conn.commit();
            return true;
        } catch (Exception e) {
            try {
                if (conn != null) conn.rollback();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        } finally {
            try {
                if (conn != null) conn.setAutoCommit(true);
            } catch (Exception e) {
                e.printStackTrace();
            }
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public Borrow findById(Integer id) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM borrow WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rowToBorrow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * 查询某读者的当前在借记录（书架页用）
     */
    public List<Borrow> findActiveByReaderId(int readerId) {
        List<Borrow> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT b.*, bk.book_name, r.name AS reader_name " +
                "FROM borrow b JOIN book bk ON b.book_id = bk.id " +
                "JOIN reader r ON b.reader_id = r.id " +
                "WHERE b.reader_id = ? AND b.return_time IS NULL " +
                "ORDER BY b.due_time ASC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Borrow borrow = rowToBorrow(rs);
                borrow.setBookName(rs.getString("book_name"));
                borrow.setReaderName(rs.getString("reader_name"));
                list.add(borrow);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * 查询某读者的全部借阅历史（足迹页用，含已归还）
     * filter: all/month/three_month
     */
    public List<Borrow> findHistoryByReaderId(int readerId, String filter) {
        List<Borrow> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder(
                "SELECT b.*, bk.book_name, r.name AS reader_name " +
                "FROM borrow b JOIN book bk ON b.book_id = bk.id " +
                "JOIN reader r ON b.reader_id = r.id " +
                "WHERE b.reader_id = ?"
            );

            if ("month".equals(filter)) {
                sql.append(" AND b.borrow_time >= DATE_SUB(NOW(), INTERVAL 1 MONTH)");
            } else if ("three_month".equals(filter)) {
                sql.append(" AND b.borrow_time >= DATE_SUB(NOW(), INTERVAL 3 MONTH)");
            }

            sql.append(" ORDER BY b.borrow_time DESC");

            ps = conn.prepareStatement(sql.toString());
            ps.setInt(1, readerId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Borrow borrow = rowToBorrow(rs);
                borrow.setBookName(rs.getString("book_name"));
                borrow.setReaderName(rs.getString("reader_name"));
                list.add(borrow);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return list;
    }

    private Borrow rowToBorrow(ResultSet rs) throws Exception {
        Borrow borrow = new Borrow();
        borrow.setId(rs.getInt("id"));
        borrow.setReaderId(rs.getInt("reader_id"));
        borrow.setBookId(rs.getInt("book_id"));
        borrow.setBorrowTime(rs.getTimestamp("borrow_time"));
        borrow.setDueTime(rs.getTimestamp("due_time"));
        borrow.setReturnTime(rs.getTimestamp("return_time"));
        return borrow;
    }
}
