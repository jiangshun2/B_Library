-- 为已有数据库增加 category 列
-- 使用方法：在 MySQL 中执行 source alter_book.sql
USE library_jiangshun;
ALTER TABLE book ADD COLUMN category VARCHAR(50) DEFAULT NULL AFTER publisher;
