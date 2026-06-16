package com.library.model;

public class Poem {
    private Integer id;
    private String title;
    private String author;
    private String dynasty;
    private String quote;
    private String content;
    private String category;
    private Integer viewCount;

    public Poem() {}

    public Poem(Integer id, String title, String author, String dynasty, String quote, String content, String category, Integer viewCount) {
        this.id = id;
        this.title = title;
        this.author = author;
        this.dynasty = dynasty;
        this.quote = quote;
        this.content = content;
        this.category = category;
        this.viewCount = viewCount;
    }

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    public String getDynasty() { return dynasty; }
    public void setDynasty(String dynasty) { this.dynasty = dynasty; }
    public String getQuote() { return quote; }
    public void setQuote(String quote) { this.quote = quote; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public Integer getViewCount() { return viewCount; }
    public void setViewCount(Integer viewCount) { this.viewCount = viewCount; }
}
