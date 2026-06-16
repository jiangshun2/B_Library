package com.library.dao;

import com.library.model.Reader;
import com.library.util.DBUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ReaderDao {

    public List<Reader> findByPage(String keyword, int pageNum, int pageSize) {
        List<Reader> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT * FROM reader WHERE 1=1");

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (reader_no LIKE ? OR name LIKE ?)");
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

            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(rowToReader(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return list;
    }

    public int count(String keyword) {
        int count = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM reader WHERE 1=1");

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (reader_no LIKE ? OR name LIKE ?)");
            }

            ps = conn.prepareStatement(sql.toString());

            if (keyword != null && !keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                ps.setString(1, like);
                ps.setString(2, like);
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

    public Reader findById(Integer id) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Reader reader = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM reader WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                reader = rowToReader(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return reader;
    }

    public Reader findByReaderNo(String readerNo) {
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
                reader = rowToReader(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return reader;
    }

    public boolean insert(Reader reader) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO reader (reader_no, password, name, phone, max_borrow, current_borrow) VALUES (?, ?, ?, ?, ?, 0)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, reader.getReaderNo());
            ps.setString(2, reader.getPassword() != null ? reader.getPassword() : "123456");
            ps.setString(3, reader.getName());
            ps.setString(4, reader.getPhone());
            ps.setInt(5, reader.getMaxBorrow() != null ? reader.getMaxBorrow() : 5);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }

        return false;
    }

    public boolean update(Reader reader) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE reader SET reader_no=?, name=?, phone=?, max_borrow=? WHERE id=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, reader.getReaderNo());
            ps.setString(2, reader.getName());
            ps.setString(3, reader.getPhone());
            ps.setInt(4, reader.getMaxBorrow() != null ? reader.getMaxBorrow() : 5);
            ps.setInt(5, reader.getId());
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
            String sql = "DELETE FROM reader WHERE id = ?";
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

    private Reader rowToReader(ResultSet rs) throws Exception {
        Reader reader = new Reader();
        reader.setId(rs.getInt("id"));
        reader.setReaderNo(rs.getString("reader_no"));
        reader.setPassword(rs.getString("password"));
        reader.setName(rs.getString("name"));
        reader.setPhone(rs.getString("phone"));
        reader.setMaxBorrow(rs.getInt("max_borrow"));
        reader.setCurrentBorrow(rs.getInt("current_borrow"));
        return reader;
    }

    /**
     * 添加读者（注册用，别名方法）
     */
    public boolean add(Reader reader) {
        return insert(reader);
    }

    /**
     * 获取下一个可用的读者编号序号（如当前最大是 R005 → 返回 6）
     */
    public int getNextReaderNo() {
        int maxNo = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT MAX(CAST(SUBSTRING(reader_no, 2) AS UNSIGNED)) FROM reader";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next() && rs.getObject(1) != null) {
                maxNo = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }

        return maxNo + 1;
    }
}
