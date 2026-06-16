package com.library.service;

import com.library.dao.FavoriteDao;
import com.library.model.Favorite;
import java.util.List;

public class FavoriteService {
    private FavoriteDao favoriteDao = new FavoriteDao();

    public boolean isFavorited(int readerId, int bookId) { return favoriteDao.isFavorited(readerId, bookId); }
    public void addFavorite(int readerId, int bookId) { favoriteDao.add(readerId, bookId); }
    public void removeFavorite(int readerId, int bookId) { favoriteDao.remove(readerId, bookId); }
    public List<Favorite> getMyFavorites(int readerId) { return favoriteDao.findByReaderId(readerId); }
    public int getFavoriteCount(int readerId) { return favoriteDao.countByReaderId(readerId); }
}
