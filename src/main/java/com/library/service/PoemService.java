package com.library.service;

import com.library.dao.PoemDao;
import com.library.model.Poem;
import java.util.List;

public class PoemService {
    private PoemDao poemDao = new PoemDao();

    public List<Poem> getRandomPoems(int limit) { return poemDao.findRandom(limit); }
    public Poem getPoemById(int id) {
        poemDao.incrementViewCount(id);
        return poemDao.findById(id);
    }
    public List<Poem> getPoemsByCategory(String category, int limit) { return poemDao.findByCategory(category, limit); }
    public int getTotalCount() { return poemDao.count(); }
}
