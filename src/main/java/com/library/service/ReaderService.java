package com.library.service;

import com.library.dao.ReaderDao;
import com.library.model.Reader;
import java.util.List;

public class ReaderService {

    private ReaderDao readerDao = new ReaderDao();

    public List<Reader> findByPage(String keyword, int pageNum, int pageSize) {
        if (pageNum <= 0) pageNum = 1;
        if (pageSize <= 0) pageSize = 10;
        return readerDao.findByPage(keyword, pageNum, pageSize);
    }

    public int count(String keyword) {
        return readerDao.count(keyword);
    }

    public Reader findById(Integer id) {
        if (id == null) return null;
        return readerDao.findById(id);
    }

    public String addReader(Reader reader) {
        if (reader.getReaderNo() == null || reader.getReaderNo().trim().isEmpty()) {
            return "读者编号不能为空";
        }
        if (reader.getName() == null || reader.getName().trim().isEmpty()) {
            return "姓名不能为空";
        }
        Reader exist = readerDao.findByReaderNo(reader.getReaderNo().trim());
        if (exist != null) {
            return "读者编号已存在";
        }
        if (readerDao.insert(reader)) {
            return null;
        }
        return "添加失败";
    }

    public String updateReader(Reader reader) {
        if (reader.getId() == null) {
            return "读者ID不能为空";
        }
        if (reader.getReaderNo() == null || reader.getReaderNo().trim().isEmpty()) {
            return "读者编号不能为空";
        }
        if (reader.getName() == null || reader.getName().trim().isEmpty()) {
            return "姓名不能为空";
        }
        if (readerDao.update(reader)) {
            return null;
        }
        return "更新失败";
    }

    public String deleteReader(Integer id) {
        if (id == null) {
            return "读者ID不能为空";
        }
        if (readerDao.deleteById(id)) {
            return null;
        }
        return "删除失败";
    }
}
