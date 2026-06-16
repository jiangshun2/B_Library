package com.library.service;

import com.library.dao.BookDao;
import com.library.model.Book;
import java.util.List;

public class BookService {

    private BookDao bookDao = new BookDao();

    public List<Book> findByPage(String keyword, String category, int pageNum, int pageSize) {
        if (pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize <= 0) {
            pageSize = 10;
        }
        return bookDao.findByPage(keyword, category, pageNum, pageSize);
    }

    public int count(String keyword, String category) {
        return bookDao.count(keyword, category);
    }

    public Book findById(Integer id) {
        if (id == null) {
            return null;
        }
        return bookDao.findById(id);
    }

    public List<String> getAllCategories() {
        return bookDao.getDistinctCategories();
    }

    public String addBook(Book book) {
        if (book.getBookName() == null || book.getBookName().trim().isEmpty()) {
            return "书名不能为空";
        }
        if (book.getIsbn() == null || book.getIsbn().trim().isEmpty()) {
            return "ISBN不能为空";
        }
        if (bookDao.insert(book)) {
            return null;
        }
        return "添加失败";
    }

    public String updateBook(Book book) {
        if (book.getId() == null) {
            return "图书ID不能为空";
        }
        if (book.getBookName() == null || book.getBookName().trim().isEmpty()) {
            return "书名不能为空";
        }
        if (bookDao.update(book)) {
            return null;
        }
        return "更新失败";
    }

    public String deleteBook(Integer id) {
        if (id == null) {
            return "图书ID不能为空";
        }
        if (bookDao.deleteById(id)) {
            return null;
        }
        return "删除失败";
    }
}
