# 图书管理系统（B_Library）—— 毕业设计答辩PPT设计大纲

> **总页数建议**：20~25页
> **风格定位**：学术答辩型 + Greenly森林绿主题色（与系统UI风格一致）
> **每页原则**：一页一个核心观点，图多字少

---

## 第一部分：开篇（3页）

### P1：封面页
- **主标题**：图书馆管理系统的设计与实现
- **副标题**：基于 JSP + Servlet + MySQL 的 Web 应用开发
- **信息栏**：
  - 学院：软件学院
  - 专业：软件工程（计算机科学技术）
  - 年级：2024级
  - 姓名：蒋顺
  - 指导教师：孙畅畅
  - 日期：2026年6月16日
- **背景元素**：系统登录页截图 / Dashboard截图作为半透明底图
- **配色**：深绿(#062418)标题 + 亮绿(#31cf6a)装饰线

### P2：目录页
```
一、项目背景与意义
二、需求分析
三、系统设计
四、详细设计与实现
五、系统演示
六、总结与展望
七、致谢
```
- **布局**：左侧竖线编号 + 右侧章节名，当前汇报章节高亮

### P3：自我介绍（可选，30秒）
- 姓名 / 专业 / 项目角色
- 一句话概括项目："一套具备AI智能问答能力的现代化图书馆管理平台"

---

## 第二部分：项目背景与意义（2~3页）

### P4：研究背景
**左侧文字（3个要点）**：
1. 传统手工管理模式效率低、易出错
2. 图书馆藏书量增长，亟需数字化管理工具
3. AI大模型技术爆发，为智能化服务提供新可能

**右侧配图**：
- 传统Excel记录 vs 现代化系统界面对比图
- 或：数据趋势图（图书馆数字化渗透率）

### P5：研究目的与意义
**分两栏展示**：

| 研究目的 | 研究意义 |
|---------|---------|
| 构建图书全生命周期管理 | 实践MVC+DAO架构模式 |
| 借阅/归还事务一致性保障 | 验证跨表事务设计方案 |
| Session双重安全守卫机制 | 探索AI+传统信息系统融合路径 |
| DeepSeek API智能问答集成 | 纯CSS动画替代JS库的实践 |

---

## 第三部分：需求分析（3~4页）

### P6：系统参与者与功能全景
**中心放射状图**：

```
                    ┌─────────────┐
                    │  管理员(核心) │
                    └──────┬──────┘
           ┌──────────┬───┴───┬──────────┐
           ▼          ▼       ▼          ▼
      ┌────────┐ ┌──────┐ ┌──────┐ ┌────────┐
      │ 用户认证│ │图书管理│ │借还管理│ │ 智能辅助│
      │ 登录/注册│ │CRUD  │ │事务化 │ │AI问答  │
      └────────┘ └──────┘ └──────┘ └────────┘
           │          │       │
           ▼          ▼       ▼
      ┌────────┐ ┌──────┐ ┌──────┐
      │读者管理│ │分类管理│ │仪表盘│
      └────────┘ └──────┘ └──────┘
```

### P7：核心用例（选取3个最有代表性的）
**三列卡片式布局**：

| 用例名称 | 前置条件 | 核心流程 | 成功标志 |
|---------|---------|---------|---------|
| **UC-A1 登录** | 已注册账号 | 输入凭据→验证→创建Session | 跳转仪表盘 |
| **UC-D2 借阅** | 库存>0,读者有效 | 输入读者号→校验链→事务写入三条SQL | 库存-1,借阅数+1 |
| **UC-E2 归还** | 存在在借记录 | 确认→事务更新归还时间/库存/借阅数 | 记录从列表移除 |

### P8：非功能需求概览
**四象限矩阵**：

```
┌─────────────────┬─────────────────┐
│                 │                 │
│   性能需求      │   安全需求      │
│ · 页面<2s      │ · Session双守卫  │
│ · API<500ms     │ · SQL注入防护    │
│ · 并发≥50人     │ · 删除二次确认   │
│                 │                 │
├─────────────────┼─────────────────┤
│                 │                 │
│   可用性需求    │   兼容性需求    │
│ · Toast反馈     │ · Chrome/Firefox│
│ · 空状态引导    │ · 响应式≤900px  │
│ · 键盘操作支持  │ · 不支持IE11   │
│                 │                 │
└─────────────────┴─────────────────┘
```

---

## 第四部分：系统设计（4~5页）

### P9：技术选型一览表
**表格形式**：

| 层次 | 技术选型 | 版本 | 选择理由 |
|------|---------|------|---------|
| 开发语言 | Java | 1.8 | 企业主流LTS版本 |
| Web框架 | Servlet + JSP | 4.0 / 2.3 | 轻量、零配置注解路由 |
| 数据库 | MySQL | 8.0 | InnoDB事务+外键+utf8mb4 |
| 服务器 | Tomcat 9 (Embedded) | 9.x | Cargo插件一键启动 |
| 前端样式 | CSS3 (Greenly) | — | 森林绿主题,纯CSS动画 |
| 前端交互 | Vanilla JS (AJAX) | ES5+ | 无框架依赖,轻量高效 |
| AI服务 | DeepSeek API | — | 国产大模型,RESTful接口 |
| 构建工具 | Maven | 3.x | 依赖管理+Cargo嵌入部署 |

### P10：系统分层架构图（重点页面）
**五层架构大图**（占满整页）：

```
┌─────────────────────────────────────────────────────────────┐
│                    表示层 Presentation                        │
│         login.jsp / dashboard.jsp / *.manage.jsp (9页)       │
│              CSS(Greenly) + JavaScript(AJAX)                  │
├─────────────────────────────────────────────────────────────┤
│                     控制层 Controller                         │
│        LoginServlet / BookManageServlet / ... (9个Servlet)    │
│              @WebServlet 注解式路由 + Action分发               │
├─────────────────────────────────────────────────────────────┤
│                   业务逻辑层 Service                           │
│      AdminService / BookService / BorrowService / ...         │
│                业务规则校验 + 事务协调                          │
├─────────────────────────────────────────────────────────────┤
│                    数据访问层 DAO                              │
│            AdminDao / BookDao / ReaderDao / BorrowDao          │
│              PreparedStatement 参数化查询                      │
├─────────────────────────────────────────────────────────────┤
│                     工具层 Utility                             │
│             DBUtil / JSONUtil / EncodingFilter                │
└─────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
     ┌──────────────┐               ┌──────────────┐
     │  MySQL 8      │               │  DeepSeek API │
     │ library_      │               │  AI 智能问答   │
     │ jiangshun     │               │               │
     └──────────────┘               └──────────────┘
```

**演讲要点**：强调每层的单一职责和层间依赖方向（上层调用下层，下层不感知上层）。

### P11：数据库E-R关系图
**实体关系图**（4个实体 + 1个关联表）：

```
  admin(独立)          book(独立)           reader(独立)
  ┌────────┐          ┌────────┐          ┌────────┐
  │id(PK)  │          │id(PK)  │          │id(PK)  │
  │username│          │book_name│          │reader_no│
  │password│          │isbn(UQ)│          │name    │
  │name    │          │author  │          │phone   │
  └────────┘          │publisher│         │max_borr│
                      │category │         │current_│
                      │stock   │         └───┬────┘
                      └────┬───┘             │
                          │1                │1
                          │                 │
                          ▼                 ▘
                     ┌───────────────────────────┐
                     │         borrow             │
                     │ id(PK)                     │
                     │ reader_id(FK) ──► reader   │ CASCADE DELETE
                     │ book_id(FK) ───► book      │ CASCADE DELETE
                     │ borrow_time / due_time      │
                     │ return_time (NULL=未归还)   │
                     └───────────────────────────┘
```

### P12：数据库表结构摘要
**四张表的字段卡片**（紧凑排列）：

| admin表 | book表 | reader表 | borrow表 |
|--------|--------|----------|----------|
| id (PK) | id (PK) | id (PK) | id (PK) |
| username (UQ) | book_name | reader_no (UQ) | reader_id (FK) |
| password | isbn (UQ) | name | book_id (FK) |
| name | author | phone | borrow_time |
| **2条初始数据** | publisher | max_borrow=5 | due_time |
| | category | current_borrow=0 | return_time |
| | stock≥0 | **5条初始数据** | **JOIN字段:** |
| | **15条初始数据** | | bookName,readerName |

---

## 第五部分：详细设计与实现（6~8页，**核心重点**）

### P13：用户认证模块 —— 双重安全守卫
**左右分栏**：

**左栏 — 流程图**：
```
POST /login → 提取参数 → AdminService.login()
  → AdminDao.findByUsernameAndPassword(u,p)
  → 匹配成功?
    ├── 是 → setSession("admin") → 302 → dashboard.jsp
    └── 否 → 302 → register.jsp?error=xxx
```

**右栏 — 双重守卫机制**：
```
第一道防线: JSP层 (header.jsp)
  每次渲染前检查 session.getAttribute("admin")
  未登录 → response.sendRedirect("/login.jsp")

第二道防线: Servlet层 (各业务Servlet)
  AJAX请求前检查 getSession(false)
  未登录 → HTTP 401 + {"success":false,"message":"未登录"}
  前端common.js检测401 → window.location = "login.jsp"
```

### P14：图书管理模块 —— Action分发模式
**中心流程图 + 六分支辐射**：

```
        GET/POST /bookManage?action=xxx
                    │
              Session校验(401?)
                    │
            ┌───────┼───────┬───────┬───────┬───────┐
            ▼       ▼       ▼       ▼       ▼       ▼
          list     add    edit   delete   get   categories
            │       │       │       │       │       │
            ▼       ▼       ▼       ▼       ▼       ▼
        分页查询  新增图书  编辑图书  删除图书  单条详情  分类列表
        +搜索    +校验    +回显    +确认框  →JSON   →JSON数组
        +筛选    +唯一性   +唯一性  +CASCADE
        +动态SQL
```

**关键点标注**：
- 动态SQL拼接：`WHERE 1=1 AND keyword LIKE ? AND category = ? LIMIT/OFFSET`
- ISBN全局唯一约束（UNIQUE KEY）
- 删除时外键CASCADE级联删除借阅记录

### P15：借阅管理模块 —— 事务一致性保障（**难点亮点**）
**上半部分 — 校验链**：
```
输入: {readerNo: "R001", bookId: 1}
         │
         ▼
  ① readerNo 为空? ──► "读者编号不能为空"
  │
  ▼
  ② findReaderByNo() == null? ──► "读者不存在"
  │
  ▼
  ③ currentBorrow >= maxBorrow? ──► "已达上限(最多5本)"
  │
  ▼
  ④ findById(bookId) == null? ──► "图书不存在"
  │
  ▼
  ⑤ stock <= 0? ──► "图书库存不足"
  │
  ▼
  全部通过 ✓ → 进入事务
```

**下半部分 — 三步事务**：
```
  conn.setAutoCommit(false);  // 开启手动事务
         │
  STEP 1: INSERT INTO borrow(reader_id, book_id, borrow_time, due_time)
          VALUES(?, ?, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY))
         │
  STEP 2: UPDATE reader SET current_borrow = current_borrow + 1 WHERE id = ?
         │
  STEP 3: UPDATE book SET stock = stock - 1 WHERE id = ?
         │
  ┌──────┴──────┐
  ▼             ▼
COMMIT       ROLLBACK  (任一步失败则全部回滚)
```

**演讲强调**：这是本系统最核心的业务逻辑，展示了数据库事务在保证多表数据一致性方面的关键作用。

### P16：归还管理模块 —— 逾期标识与逆事务
**上 — 归还事务（借阅的逆操作）**：
```
conn.setAutoCommit(false);
  UPDATE borrow SET return_time = NOW() WHERE id = ?          // 标记已还
  UPDATE book SET stock = stock + 1 WHERE id = (SELECT ...)   // 库存恢复
  UPDATE reader SET current_borrow = current_borrow - 1 ...   // 借阅数减少
COMMIT;
```

**下 — 逾期判断（前端JavaScript）**：
```
const now = new Date();
const dueDate = new Date(record.dueTime);

if (dueDate < now) {
    → 行背景: #fff7f7 (淡红)
    → 标签: "已逾期" (#ff4757 红色圆角)
} else {
    → 行背景: 默认白色
    → 标签: "借阅中" (#31cf6a 绿色圆角)
}
```

**右 — 在借列表JOIN查询**：
```sql
SELECT b.*, bk.book_name, r.name AS reader_name, r.reader_no
FROM borrow b
JOIN book bk ON b.book_id = bk.id
JOIN reader r ON b.reader_id = r.id
WHERE b.return_time IS NULL
ORDER BY b.due_time ASC
-- 一次查询获取完整记录，避免N+1问题
```

### P17：AI智能问答模块 —— Prompt工程创新点
**三段式布局**：

**① 整体架构**：
```
用户输入问题
    ↓ AJAX POST /ai/chat
AiChatServlet 接收
    ↓ buildDbContext() 查询数据库
组装 System Prompt (含实时数据)
    ↓ HTTP Client 调用 DeepSeek API
    ↓ 解析 choices[0].message.content
返回 Markdown 回复 → 前端渲染气泡
```

**② System Prompt 结构**（核心创新）：
```
┌─────────────────────────────────────────────┐
│  你是「智能图书助手」                         │
│                                             │
│  === 实时数据库上下文（每次查询动态生成）===    │
│  · 图书总数: 15种/75本                       │
│  · 当前在借: N本                            │
│  · 分类统计: Java 13本 / 前端 16本 / ...     │
│  · 在借详情: 张三《Java编程思想》07-16到期    │
│                                             │
│  === 回答规则 ===                            │
│  1. 基于以上真实数据回答，禁止编造             │
│  2. 操作类问题引导至对应功能页面               │
│  3. 推荐书籍需说明作者/分类/库存               │
└─────────────────────────────────────────────┘
```

**③ 多层容错机制**：
```
问题为空 → 立即返回 "请输入问题"
HTTP非200 → 捕获IOException → "AI服务异常"
解析失败 → 兜底文案 "抱歉，AI返回异常响应"
网络超时 → 15s连接/30s读取超时 → "请稍后重试"
```

### P18：前端设计系统 —— Greenly主题
**色彩体系展示**：

| 角色 | 色值 | 应用场景 |
|------|------|---------|
| 主色调亮绿 | `#31cf6a` | 主按钮、链接、活跃状态 |
| 森林绿深色 | `#062418` | 标题、深色背景 |
| 薄荷绿浅色 | `#ecfbf1` | 强调区块背景 |
| 成功色 | `#31cf6a` | Toast成功提示 |
| 错误色 | `#ff4757` | Toast错误提示、逾期标签 |

**CSS动画清单**（纯@keyframes，无JS库）：

| 动画名 | 时长 | 应用场景 |
|--------|------|---------|
| fadeInUp | 0.65s | 页面内容区入场 |
| cardStagger | 0.58s | 仪表盘卡片交错入场(0.18s~0.46s延迟) |
| rowFadeIn | 0.36s | 表格行动画 |
| modalContentIn | 0.34s | 模态框弹入(弹性缓动) |
| msgSlideIn/Out | 0.28s/0.22s | Toast消息滑入滑出 |
| chatMsgIn | 0.3s | AI聊天气泡入场 |
| typingBounce | 1.2s循环 | 打字指示器跳动 |

**响应式断点**：Desktop(>900px) / Tablet(≤900px单列) / Mobile Small(≤520px压缩)

---

## 第六部分：系统演示（3~4页）

### P19：系统运行环境与启动方式
**简洁展示**：

```
开发环境:
  · JDK 1.8  +  IntelliJ IDEA
  · MySQL 8 (端口3310)  数据库: library_jiangshun
  · Maven 3.x  +  Cargo Plugin (嵌入式 Tomcat 9)

启动命令:
  mvn clean package cargo:run

访问地址:  http://localhost:8080/B_Library/

默认账号:  admin / 123456   或   jiangshun / 123456
```

### P20：功能截图展示（拼图页）
**建议采用2×3网格布局，每张截图配一句话说明**：

| 截图 | 说明 |
|------|------|
| 登录页 | Greenly主题登录界面，渐变背景+居中卡片 |
| 仪表盘 | 5个功能入口卡片 + 右侧AI对话面板 |
| 图书管理 | 表格+搜索栏+分类下拉+分页控件+模态框 |
| 借阅操作 | 借阅弹窗(输入读者编号)+Toast成功提示 |
| 归还管理 | 在借列表+绿色"借阅中"/红色"已逾期"标签 |
| AI问答 | 对话气泡+打字等待动画+Markdown回复渲染 |

### P21：核心业务流程演示（动图/GIF或步骤分解）
**推荐展示借阅完整流程的步骤截图序列**：
```
Step 1: 进入借阅管理 → 浏览图书列表
Step 2: 点击"借阅" → 弹出借阅模态框(显示书名)
Step 3: 输入读者编号 R001 → 点击"确认借阅"
Step 4: 显示"借阅成功" Toast提示
Step 5: 列表刷新 → 该书库存从5变为4
```

---

## 第七部分：总结与展望（2页）

### P22：项目成果总结
**四大成果板块**：

```
┌─────────────────────────────────────────────────────┐
│                                                     │
│  ① 功能完备性                                       │
│     · 6大模块 × 30+功能点 全部实现并测试通过         │
│     · 覆盖图书全生命周期管理                          │
│                                                     │
│  ② 架构合理性                                       │
│     · MVC三层+DAO 五层清晰分离                      │
│     · 9个Servlet统一Action分发模式                   │
│     · Session双重安全守卫                            │
│                                                     │
│  ③ 技术亮点                                         │
│     · 借阅/归还跨表事务一致性保障                    │
│     · PreparedStatement全量防SQL注入                 │
│     · DeepSeek API + 数据库上下文注入Prompt工程       │
│     · 纯CSS @keyframes替代GSAP动画库                 │
│                                                     │
│  ④ 工程规范                                         │
│     · Maven标准化构建 + Cargo嵌入式部署              │
│     · 统一编码过滤(UTF-8) + 统一JSON响应格式         │
│     · Greenly设计系统(变量/动画/组件/响应式)         │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### P23：不足与展望
**左右对照**：

| 当前不足 | 未来改进方向 |
|---------|-------------|
| 密码明文存储 | 升级BCrypt加盐哈希 |
| 仅管理员单一角色 | 扩展读者自助门户(续借/查询) |
| AI历史仅保存在会话中 | 引入数据库持久化+多轮上下文 |
| 缺少自动化测试框架 | 引入JUnit单元测试+Selenium UI测试 |
| 无Redis缓存 | 引入缓存层优化热点数据查询 |
| 单机部署 | 支持Nginx反向代理+MySQL主从 |

---

## 第八部分：致谢（1页）

### P24：致谢页
- **背景**：淡雅渐变或系统Dashboard模糊底图
- **正文**（精简版，口述展开）：
  - 感谢指导教师孙畅畅老师的悉心指导
  - 感谢软件学院各位教师的辛勤授课
  - 感谢同学们的互助讨论
  - 感谢哈尔滨信息工程学院提供的平台
- **结束语**："请各位老师批评指正"

---

## 附录：答辩Q&A预备

### 可能被问到的问题及准备答案

| # | 问题 | 要点关键词 |
|---|------|-----------|
| Q1 | 为什么选择JSP+Servlet而不是Spring Boot？ | 课程要求/轻量级/零配置/深入理解Web原理 |
| Q2 | 借阅事务为什么不用Spring的@Transactional？ | 本项目未引入Spring框架，手动控制setAutoCommit更直观可控 |
| Q3 | AI问答的性能如何？每次都查数据库会不会慢？ | 目前是实时查询（数据量小可接受），生产环境可加Redis缓存 |
| Q4 | 为什么最终移除了GSAP改用纯CSS动画？ | GSAP与CSS冲突导致按钮点击失效；纯CSS性能更好且无外部依赖 |
| Q5 | 并发安全性如何保障？ | MySQL InnoDB行锁+事务隔离级别；Session隔离不同用户 |
| Q6 | 如果要扩展为多用户系统需要改什么？ | 加user_role字段+权限拦截器+读者独立门户 |
| Q7 | 你的项目最大的技术难点是什么？ | 借阅/归还的三表联动事务设计和AI Prompt工程 |
| Q8 | 数据库为什么用3310端口？ | 本地避免与默认3306端口的其他MySQL实例冲突 |

---

## 设计建议

### 视觉规范
- **字体**：标题用微软雅黑 Bold，正文用微软雅黑 Regular，代码用 Consolas/Menlo
- **字号**：标题32-36pt，正文18-22pt，注释14pt（投影仪放映最小不低于16pt）
- **配色**：以Greenly森林绿系为主，每页不超过3种颜色
- **留白**：页面边距保持15%以上，避免信息过密

### 动画建议（PPT本身）
- 页面切换使用"推进"或"淡出"，不要用花哨旋转
- 内容元素使用"出现"（点击逐条显示），配合讲解节奏
- 流程图/架构图可使用"擦除"或"阶梯状"逐步展现
- 总时长控制在 **10~15分钟**（预留5分钟提问）

### 截图质量要求
- 分辨率不低于 1366×768
- 建议对敏感信息（密码等）做脱敏处理
- 重要操作步骤可用红色箭头/圈注标注
- 可适当裁剪浏览器地址栏和书签栏
