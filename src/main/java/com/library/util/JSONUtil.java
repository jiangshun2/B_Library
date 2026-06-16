package com.library.util;

import com.library.model.Book;
import com.library.model.Borrow;
import com.library.model.Reader;
import java.text.SimpleDateFormat;
import java.util.List;

public class JSONUtil {

    private static final ThreadLocal<SimpleDateFormat> dateFormat =
        ThreadLocal.withInitial(() -> new SimpleDateFormat("yyyy-MM-dd HH:mm:ss"));

    public static String toJSONString(Object obj) {
        if (obj == null) {
            return "null";
        }
        if (obj instanceof String) {
            return "\"" + escapeString((String) obj) + "\"";
        }
        if (obj instanceof Number || obj instanceof Boolean) {
            return obj.toString();
        }
        if (obj instanceof List) {
            return listToJSON((List<?>) obj);
        }
        return obj.toString();
    }

    public static String bookToJSON(Book book) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"id\":").append(book.getId()).append(",");
        sb.append("\"bookName\":").append(toJSONString(book.getBookName())).append(",");
        sb.append("\"isbn\":").append(toJSONString(book.getIsbn())).append(",");
        sb.append("\"author\":").append(toJSONString(book.getAuthor())).append(",");
        sb.append("\"publisher\":").append(toJSONString(book.getPublisher())).append(",");
        sb.append("\"category\":").append(toJSONString(book.getCategory())).append(",");
        sb.append("\"stock\":").append(book.getStock());
        sb.append("}");
        return sb.toString();
    }

    public static String bookListToJSON(List<Book> books) {
        StringBuilder sb = new StringBuilder();
        sb.append("[");
        for (int i = 0; i < books.size(); i++) {
            if (i > 0) {
                sb.append(",");
            }
            sb.append(bookToJSON(books.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }

    public static String pageResultToJSON(List<Book> books, int total, int pageNum, int pageSize) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"books\":").append(bookListToJSON(books)).append(",");
        sb.append("\"total\":").append(total).append(",");
        sb.append("\"pageNum\":").append(pageNum).append(",");
        sb.append("\"pageSize\":").append(pageSize).append(",");
        sb.append("\"pages\":").append((total + pageSize - 1) / pageSize);
        sb.append("}");
        return sb.toString();
    }

    public static String resultToJSON(boolean success, String message) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"success\":").append(success).append(",");
        sb.append("\"message\":").append(toJSONString(message));
        sb.append("}");
        return sb.toString();
    }

    public static String readerToJSON(Reader reader) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"id\":").append(reader.getId()).append(",");
        sb.append("\"readerNo\":").append(toJSONString(reader.getReaderNo())).append(",");
        sb.append("\"name\":").append(toJSONString(reader.getName())).append(",");
        sb.append("\"phone\":").append(toJSONString(reader.getPhone())).append(",");
        sb.append("\"maxBorrow\":").append(reader.getMaxBorrow()).append(",");
        sb.append("\"currentBorrow\":").append(reader.getCurrentBorrow());
        sb.append("}");
        return sb.toString();
    }

    public static String readerListToJSON(List<Reader> readers) {
        StringBuilder sb = new StringBuilder();
        sb.append("[");
        for (int i = 0; i < readers.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(readerToJSON(readers.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }

    public static String readerPageResultToJSON(List<Reader> readers, int total, int pageNum, int pageSize) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"readers\":").append(readerListToJSON(readers)).append(",");
        sb.append("\"total\":").append(total).append(",");
        sb.append("\"pageNum\":").append(pageNum).append(",");
        sb.append("\"pageSize\":").append(pageSize).append(",");
        sb.append("\"pages\":").append((total + pageSize - 1) / pageSize);
        sb.append("}");
        return sb.toString();
    }

    public static String borrowToJSON(Borrow borrow) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"id\":").append(borrow.getId()).append(",");
        sb.append("\"readerId\":").append(borrow.getReaderId()).append(",");
        sb.append("\"bookId\":").append(borrow.getBookId()).append(",");
        sb.append("\"bookName\":").append(toJSONString(borrow.getBookName())).append(",");
        sb.append("\"readerName\":").append(toJSONString(borrow.getReaderName())).append(",");
        sb.append("\"readerNo\":").append(toJSONString(borrow.getReaderNo())).append(",");
        sb.append("\"borrowTime\":").append(toJSONString(
            borrow.getBorrowTime() != null ? dateFormat.get().format(borrow.getBorrowTime()) : null)).append(",");
        sb.append("\"dueTime\":").append(toJSONString(
            borrow.getDueTime() != null ? dateFormat.get().format(borrow.getDueTime()) : null)).append(",");
        sb.append("\"returnTime\":").append(toJSONString(
            borrow.getReturnTime() != null ? dateFormat.get().format(borrow.getReturnTime()) : null));
        sb.append("}");
        return sb.toString();
    }

    public static String borrowListToJSON(List<Borrow> borrows) {
        StringBuilder sb = new StringBuilder();
        sb.append("[");
        for (int i = 0; i < borrows.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(borrowToJSON(borrows.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }

    public static String borrowPageResultToJSON(List<Borrow> borrows, int total, int pageNum, int pageSize) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        sb.append("\"borrows\":").append(borrowListToJSON(borrows)).append(",");
        sb.append("\"total\":").append(total).append(",");
        sb.append("\"pageNum\":").append(pageNum).append(",");
        sb.append("\"pageSize\":").append(pageSize).append(",");
        sb.append("\"pages\":").append((total + pageSize - 1) / pageSize);
        sb.append("}");
        return sb.toString();
    }

    public static String categoriesToJSON(List<String> categories) {
        return listToJSON(categories);
    }

    private static String listToJSON(List<?> list) {
        StringBuilder sb = new StringBuilder();
        sb.append("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) {
                sb.append(",");
            }
            sb.append(toJSONString(list.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }

    private static String escapeString(String str) {
        if (str == null) {
            return "";
        }
        return str.replace("\\", "\\\\")
                  .replace("\"", "\\\"")
                  .replace("\n", "\\n")
                  .replace("\r", "\\r")
                  .replace("\t", "\\t");
    }
}
