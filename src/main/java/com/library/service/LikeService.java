package com.library.service;

import com.library.dao.LikeRecordDao;

public class LikeService {
    private LikeRecordDao likeRecordDao = new LikeRecordDao();

    public boolean isLiked(int readerId, int bookId) { return likeRecordDao.isLiked(readerId, bookId); }
    public boolean toggleLike(int readerId, int bookId) { return likeRecordDao.toggle(readerId, bookId); }
    public int getLikeCount(int bookId) { return likeRecordDao.countByBookId(bookId); }
}
