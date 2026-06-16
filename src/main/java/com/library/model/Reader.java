package com.library.model;

public class Reader {
    private Integer id;
    private String readerNo;
    private String password;
    private String name;
    private String phone;
    private Integer maxBorrow;
    private Integer currentBorrow;

    public Reader() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    public String getReaderNo() { return readerNo; }
    public void setReaderNo(String readerNo) { this.readerNo = readerNo; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public Integer getMaxBorrow() { return maxBorrow; }
    public void setMaxBorrow(Integer maxBorrow) { this.maxBorrow = maxBorrow; }
    public Integer getCurrentBorrow() { return currentBorrow; }
    public void setCurrentBorrow(Integer currentBorrow) { this.currentBorrow = currentBorrow; }
}
