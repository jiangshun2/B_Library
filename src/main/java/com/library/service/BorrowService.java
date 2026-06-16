package com.library.service;

import com.library.dao.BookDao;
import com.library.dao.BorrowDao;
import com.library.model.Book;
import com.library.model.Borrow;
import com.library.model.Reader;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

public class BorrowService {

    private BorrowDao borrowDao = new BorrowDao();
    private BookDao bookDao = new BookDao();

    public String borrowBook(String readerNo, Integer bookId) {
        if (readerNo == null || readerNo.trim().isEmpty()) {
            return "读者编号不能为空";
        }
        if (bookId == null) {
            return "图书ID不能为空";
        }

        Reader reader = borrowDao.findReaderByNo(readerNo.trim());
        if (reader == null) {
            return "读者不存在";
        }

        if (reader.getCurrentBorrow() >= reader.getMaxBorrow()) {
            return "借阅数量已达上限（最多" + reader.getMaxBorrow() + "本）";
        }
        Book book = bookDao.findById(bookId);
        if (book == null) {
            return "图书不存在";
        }

        if (book.getStock() <= 0) {
            return "图书库存不足";
        }

        Borrow borrow = new Borrow();
        borrow.setReaderId(reader.getId());
        borrow.setBookId(book.getId());
        borrow.setBorrowTime(new Date());

        Calendar calendar = Calendar.getInstance();
        calendar.setTime(new Date());
        calendar.add(Calendar.DAY_OF_MONTH, 30);
        borrow.setDueTime(calendar.getTime());
        borrow.setReturnTime(null);

        boolean success = borrowDao.insert(borrow);
        if (success) {
            return "借阅成功！图书：" + book.getBookName() + "，应还日期：30天后";
        } else {
            return "借阅失败，请稍后重试";
        }
    }

    public List<Borrow> getActiveBorrows(String keyword, int pageNum, int pageSize) {
        if (pageNum <= 0) pageNum = 1;
        if (pageSize <= 0) pageSize = 10;
        return borrowDao.findActiveBorrows(keyword, pageNum, pageSize);
    }

    public int countActiveBorrows(String keyword) {
        return borrowDao.countActiveBorrows(keyword);
    }

    public String returnBook(Integer borrowId) {
        if (borrowId == null) {
            return "借阅ID不能为空";
        }
        if (borrowDao.returnBook(borrowId)) {
            return "归还成功";
        }
        return "归还失败";
    }
}
