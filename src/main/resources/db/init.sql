CREATE DATABASE IF NOT EXISTS library_jiangshun DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library_jiangshun;

DROP TABLE IF EXISTS borrow;
DROP TABLE IF EXISTS reader;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS admin;

CREATE TABLE admin (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    name VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE book (
    id INT PRIMARY KEY AUTO_INCREMENT,
    book_name VARCHAR(200) NOT NULL,
    isbn VARCHAR(50) NOT NULL UNIQUE,
    author VARCHAR(100) NOT NULL,
    publisher VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    stock INT DEFAULT 0 CHECK (stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE reader (
    id INT PRIMARY KEY AUTO_INCREMENT,
    reader_no VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) DEFAULT '123456',
    name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    max_borrow INT DEFAULT 5,
    current_borrow INT DEFAULT 0 CHECK (current_borrow >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE borrow (
    id INT PRIMARY KEY AUTO_INCREMENT,
    reader_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_time DATETIME NOT NULL,
    due_time DATETIME NOT NULL,
    return_time DATETIME,
    FOREIGN KEY (reader_id) REFERENCES reader(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES book(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO admin (username, password, name) VALUES
('admin', '123456', '管理员'),
('jiangshun', '123456', '蒋顺');

INSERT INTO book (book_name, isbn, author, publisher, category, stock) VALUES
('Java编程思想', '9787111213826', 'Bruce Eckel', '机械工业出版社', 'Java', 5),
('深入理解Java虚拟机', '9787111421902', '周志明', '机械工业出版社', 'Java', 3),
('算法导论', '9787111407010', 'Thomas H. Cormen', '机械工业出版社', '算法', 4),
('计算机网络', '9787115252472', '谢希仁', '人民邮电出版社', '网络', 6),
('操作系统', '9787111222385', '汤子瀛', '西安电子科技大学出版社', '操作系统', 2),
('数据结构', '9787302147510', '严蔚敏', '清华大学出版社', '数据结构', 8),
('数据库系统概论', '9787040311754', '王珊', '高等教育出版社', '数据库', 3),
('软件工程导论', '9787302164784', '张海藩', '清华大学出版社', '软件工程', 5),
('设计模式', '9787111211266', 'Erich Gamma', '机械工业出版社', '设计模式', 4),
('JavaScript高级程序设计', '9787115545381', 'Matt Frisbie', '人民邮电出版社', '前端', 6),
('HTML5与CSS3基础教程', '9787115433511', 'Elizabeth Castro', '人民邮电出版社', '前端', 7),
('Vue.js设计与实现', '9787115583864', '霍春阳', '人民邮电出版社', '前端', 3),
('深入浅出MySQL', '9787121293760', '翟振兴', '电子工业出版社', '数据库', 5),
('Redis设计与实现', '9787111550251', '黄健宏', '机械工业出版社', '数据库', 4),
('Spring实战', '9787115417305', 'Craig Walls', '人民邮电出版社', 'Java', 5);

INSERT INTO reader (reader_no, password, name, phone, max_borrow, current_borrow) VALUES
('R001', '123456', '张三', '13800138001', 5, 0),
('R002', '123456', '李四', '13800138002', 5, 0),
('R003', '123456', '王五', '13800138003', 5, 0),
('R004', '123456', '赵六', '13800138004', 5, 0),
('R005', '123456', '钱七', '13800138005', 5, 0);
