package com.library.model;

public class Favorite {
    private Integer id;
    private Integer readerId;
    private Integer bookId;
    private String createdAt;

    private String bookName;
    private String author;
    private String category;
    private Integer stock;

    public Favorite() {}

    public Favorite(Integer id, Integer readerId, Integer bookId, String createdAt) {
        this.id = id;
        this.readerId = readerId;
        this.bookId = bookId;
        this.createdAt = createdAt;
    }

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    public Integer getReaderId() { return readerId; }
    public void setReaderId(Integer readerId) { this.readerId = readerId; }
    public Integer getBookId() { return bookId; }
    public void setBookId(Integer bookId) { this.bookId = bookId; }
    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }
    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public Integer getStock() { return stock; }
    public void setStock(Integer stock) { this.stock = stock; }
}
