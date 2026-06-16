package com.library.model;

public class LikeRecord {
    private Integer id;
    private Integer readerId;
    private Integer bookId;
    private String createdAt;

    public LikeRecord() {}

    public LikeRecord(Integer id, Integer readerId, Integer bookId, String createdAt) {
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
}
