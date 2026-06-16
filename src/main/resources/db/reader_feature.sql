-- =============================================
-- 读者端功能新增表（追加到现有库）
-- 执行方式: 在 MySQL 中直接运行此文件
-- =============================================

USE library_jiangshun;

-- 给reader表添加password字段（兼容所有MySQL版本，不存在才添加）
SET @dbname = DATABASE();
SELECT COUNT(*) INTO @col_exists
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @dbname AND TABLE_NAME = 'reader' AND COLUMN_NAME = 'password';

SET @sql = IF(@col_exists = 0,
    'ALTER TABLE reader ADD COLUMN password VARCHAR(100) DEFAULT ''123456'' AFTER reader_no',
    'SELECT ''password column already exists'' AS info');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 更新现有读者的密码
UPDATE reader SET password = '123456' WHERE password IS NULL OR password = '';

-- ========== 1. 诗词表 ==========
CREATE TABLE IF NOT EXISTS poem (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL COMMENT '诗词标题',
    author VARCHAR(50) NOT NULL COMMENT '作者',
    dynasty VARCHAR(20) NOT NULL COMMENT '朝代',
    quote VARCHAR(200) NOT NULL COMMENT '经典名句（首页展示用）',
    content TEXT NOT NULL COMMENT '完整内容',
    category VARCHAR(30) DEFAULT '古诗词' COMMENT '分类：古诗/词/名句/现代诗',
    view_count INT DEFAULT 0 COMMENT '浏览次数'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='经典诗词表';

-- ========== 2. 收藏表 ==========
CREATE TABLE IF NOT EXISTS favorite (
    id INT PRIMARY KEY AUTO_INCREMENT,
    reader_id INT NOT NULL COMMENT '读者ID',
    book_id INT NOT NULL COMMENT '图书ID',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    UNIQUE KEY uk_reader_book (reader_id, book_id),
    FOREIGN KEY (reader_id) REFERENCES reader(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES book(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='读者收藏表';

-- ========== 3. 点赞表 ==========
CREATE TABLE IF NOT EXISTS like_record (
    id INT PRIMARY KEY AUTO_INCREMENT,
    reader_id INT NOT NULL COMMENT '读者ID',
    book_id INT NOT NULL COMMENT '图书ID',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
    UNIQUE KEY uk_reader_book (reader_id, book_id),
    FOREIGN KEY (reader_id) REFERENCES reader(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES book(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书点赞表';

-- ========== 插入20首经典诗词 ==========
INSERT INTO poem (title, author, dynasty, quote, content, category) VALUES
('静夜思', '李白', '唐', '床前明月光，疑是地上霜。', '床前明月光，疑是地上霜。举头望明月，低头思故乡。', '古诗'),
('春晓', '孟浩然', '唐', '春眠不觉晓，处处闻啼鸟。', '春眠不觉晓，处处闻啼鸟。夜来风雨声，花落知多少。', '古诗'),
('登鹳雀楼', '王之涣', '唐', '欲穷千里目，更上一层楼。', '白日依山尽，黄河入海流。欲穷千里目，更上一层楼。', '古诗'),
('相思', '王维', '唐', '愿君多采撷，此物最相思。', '红豆生南国，春来发几枝。愿君多采撷，此物最相思。', '古诗'),
('江雪', '柳宗元', '唐', '孤舟蓑笠翁，独钓寒江雪。', '千山鸟飞绝，万径人踪灭。孤舟蓑笠翁，独钓寒江雪。', '古诗'),
('游子吟', '孟郊', '唐', '谁言寸草心，报得三春晖。', '慈母手中线，游子身上衣。临行密密缝，意恐迟迟归。谁言寸草心，报得三春晖。', '古诗'),
('水调歌头·明月几时有', '苏轼', '宋', '但愿人长久，千里共婵娟。', '丙辰中秋，欢饮达旦，大醉，作此篇，兼怀子由。明月几时有？把酒问青天。不知天上宫阙，今夕是何年。我欲乘风归去，又恐琼楼玉宇，高处不胜寒。起舞弄清影，何似在人间。转朱阁，低绮户，照无眠。不应有恨，何事长向别圆？人有悲欢离合，月有阴晴圆缺，此事古难全。但愿人长久，千里共婵娟。', '词'),
('念奴娇·赤壁怀古', '苏轼', '宋', '大江东去，浪淘尽，千古风流人物。', '大江东去，浪淘尽，千古风流人物。故垒西边，人道是，三国周郎赤壁。乱石穿空，惊涛拍岸，卷起千堆雪。江山如画，一时多少豪杰。遥想公瑾当年，小乔初嫁了，雄姿英发。羽扇纶巾，谈笑间，樯橹灰飞烟灭。故国神游，多情应笑我，早生华发。人生如梦，一尊还酹江月。', '词'),
('声声慢·寻寻觅觅', '李清照', '宋', '这次第，怎一个愁字了得。', '寻寻觅觅，冷冷清清，凄凄惨惨戚戚。乍暖还寒时候，最难将息。三杯两盏淡酒，怎敌他、晚来风急！雁过也，正伤心，却是旧时相识。满地黄花堆积，憔悴损，如今有谁堪摘？守着窗儿，独自怎生得黑！梧桐更兼细雨，到黄昏、点点滴滴。这次第，怎一个愁字了得！', '词'),
('虞美人·春花秋月何时了', '李煜', '南唐', '问君能有几多愁？恰似一江春水向东流。', '春花秋月何时了？往事知多少。小楼昨夜又故国，不堪回首月明中。雕栏玉砌应犹在，只是朱颜改。问君能有几多愁？恰似一江春水向东流。', '词'),
('观沧海', '曹操', '汉', '日月之行，若出其中；星汉灿烂，若出其里。', '东临碣石，以观沧海。水何澹澹，山岛竦峙。树木丛生，百草丰茂。秋风萧瑟，洪波涌起。日月之行，若出其中；星汉灿烂，若出其里。幸甚至哉，歌以咏志。', '古诗'),
('饮酒·其五', '陶渊明', '东晋', '采菊东篱下，悠然见南山。', '结庐在人境，而无车马喧。问君何能尔？心远地自偏。采菊东篱下，悠然见南山。山气日夕佳，飞鸟相与还。此中有真意，欲辨已忘言。', '古诗'),
('送杜少府之任蜀州', '王勃', '唐', '海内存知己，天涯若比邻。', '城阙辅三秦，风烟望五津。与君离别意，同是宦游人。海内存知己，天涯若比邻。无为在歧路，儿女共沾巾。', '古诗'),
('过零丁洋', '文天祥', '宋', '人生自古谁无死？留取丹心照汗青。', '辛苦遭逢起一经，干戈寥落四周星。山河破碎风飘絮，身世浮沉雨打萍。惶恐滩头说惶恐，零丁洋里叹零丁。人生自古谁无死？留取丹心照汗青。', '古诗'),
('长恨歌（节选）', '白居易', '唐', '在天愿作比翼鸟，在地愿为连理枝。', '汉皇重色思倾国，御宇多年求不得。杨家有女初长成，养在深闺人未识。天生丽质难自弃，一朝选在君王侧。回眸一笑百媚生，六宫粉黛无颜色。七月七日长生殿，夜半无人私语时。在天愿作比翼鸟，在地愿为连理枝。天长地久有时尽，此恨绵绵无绝期。', '古诗'),
('再别康桥', '徐志摩', '现代', '轻轻的我走了，正如我轻轻的来。', '轻轻的我走了，正如我轻轻的来；我轻轻的招手，作别西天的云彩。那河畔的金柳，是夕阳中的新娘；波光里的艳影，在我的心头荡漾。软泥上的青荇，油油的在水底招摇；在康河的柔波里，我甘心做一条水草！那榆荫下的一潭，不是清泉，是彩虹；揉碎在浮藻间，沉淀着彩虹似的梦。寻梦？撑一支长篙，向青草更青处漫溯；满载一船星辉，在星辉斑斓里放歌。但我不能放歌，悄悄是别离的笙箫；夏虫也为我沉默，沉默是今晚的康桥！悄悄的我走了，正如悄悄的来；我挥一挥衣袖，不带走一片云彩。', '现代诗'),
('面朝大海，春暖花开', '海子', '现代', '从明天起，做一个幸福的人。', '从明天起，做一个幸福的人。喂马、劈柴，周游世界。从明天起，关心粮食和蔬菜。我有一所房子，面朝大海，春暖花开。从明天起，和每一个亲人通信，告诉他们我的幸福。那幸福的闪电告诉我的，我将告诉每一个人。给每一条河每一座山取一个温暖的名字。陌生人，我也为你祝福。愿你有一个灿烂的前程。愿有情人终成眷属。愿你在尘世获得幸福。我只愿面朝大海，春暖花开。', '现代诗'),
('雨巷', '戴望舒', '现代', '撑着油纸伞，独自彷徨在悠长、悠长、又寂寥的雨巷。', '撑着油纸伞，独自彷徨在悠长、悠长又寂寥的雨巷，我希望逢着一个丁香一样地结着愁怨的姑娘。她是有丁香一样的颜色，丁香一样的芬芳，丁香一样的忧怨，在雨中哀怨，哀怨又彷徨。她彷徨在这寂寥的雨巷，撑着油纸伞，像我一样，像我一样地默默行着，冷漠、凄清，又惆怅。她静默地走近，走近，又投出太息一般的眼光，她飘过，像梦一般地，像梦一般地凄婉迷茫。像梦中飘过一枝丁香的，我身旁飘过这女郎，她静默地远了、远了，到了颓圮的篱墙，走尽这雨巷。在雨的哀曲里，消了她的颜色，散了她的芬芳，消散了甚至她的太息般的眼光，丁香般的惆怅。撑着油纸伞，独自彷徨在悠长、悠长又寂寥的雨巷，我希望飘过一个丁香一样地结着愁怨的姑娘。', '现代诗'),
('乡愁', '余光中', '现代', '乡愁是一枚小小的邮票，我在这头，母亲在那头。', '小时候，乡愁是一枚小小的邮票，我在这头，母亲在那头。长大后，乡愁是一张窄窄的船票，我在这头，新娘在那头。后来啊，乡愁是一方矮矮的坟墓，我在外头，母亲在里头。而现在，乡愁是一湾浅浅的海峡，我在这头，大陆在那头。', '现代诗');
