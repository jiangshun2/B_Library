<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>经典诵读 - 图书馆管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&display=swap" rel="stylesheet">
</head>
<body>
<%@ include file="reader_header.jsp" %>

<div class="reader-body-padding">
    <div class="container">
        <div class="main-content">
            <h1 class="page-title">经典诵读</h1>
            <p style="color: var(--color-muted); font-size: 15px; margin-bottom: 28px; line-height: 1.6;">
                品读千古名篇，感受文字之美。点击卡片查看完整诗词。
            </p>

            <div id="poemGrid" class="poem-grid"></div>

            <div style="display: flex; justify-content: center; margin-top: 36px;">
                <button class="login-btn" onclick="loadPoems()" id="refreshBtn" style="min-width: 160px;">
                    🔄 换一批
                </button>
            </div>
        </div>
    </div>
</div>

<!-- 模态框 -->
<div class="modal" id="poemModal">
    <div class="modal-content poem-modal-content" style="max-width: 560px;">
        <span class="close-btn" onclick="closeModal()">&times;</span>
        <div id="modalBody"></div>
    </div>
</div>

<style>
.poem-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 20px;
}

.poem-card {
    background: #fff;
    border: 1px solid #e4eae5;
    border-radius: var(--radius-card);
    padding: 28px 24px;
    cursor: pointer;
    transition: transform 0.25s ease, box-shadow 0.25s ease, border-color 0.25s ease;
    display: flex;
    flex-direction: column;
    min-height: 200px;
    animation: fadeInUp 0.5s ease-out both;
    position: relative;
    overflow: hidden;
}

.poem-card::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 3px;
    background: linear-gradient(90deg, var(--color-green), var(--color-green-dark));
    opacity: 0;
    transition: opacity 0.25s ease;
}

.poem-card:hover {
    transform: translateY(-6px);
    box-shadow: 0 20px 48px rgba(6, 36, 24, 0.14);
    border-color: var(--color-green);
}

.poem-card:hover::before {
    opacity: 1;
}

.poem-quote {
    font-family: 'Noto Serif SC', 'SimSun', 'STSong', serif;
    font-size: 18px;
    font-weight: 600;
    line-height: 1.7;
    color: var(--color-ink);
    margin-bottom: 16px;
    flex: 1;
    display: -webkit-box;
    -webkit-line-clamp: 3;
    -webkit-box-orient: vertical;
    overflow: hidden;
}

.poem-meta {
    font-size: 13px;
    color: var(--color-muted);
    line-height: 1.5;
    margin-bottom: 12px;
}

.poem-tag {
    display: inline-block;
    padding: 3px 10px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 800;
    letter-spacing: 0.3px;
}

.tag-poem { color: #126737; background: #ddfbe6; }
.tag-ci { color: #6b3fa0; background: #f3ebfb; }
.tag-modern { color: #a0522d; background: #fdf0e6; }

/* 模态框内诗歌样式 */
.poem-modal-content h2 {
    font-family: 'Noto Serif SC', 'SimSun', 'STSong', serif;
    font-size: 26px;
    font-weight: 700;
    color: var(--color-ink);
    margin-bottom: 8px;
    line-height: 1.3;
}

.poem-modal-content .modal-meta {
    font-size: 14px;
    color: var(--color-muted);
    margin-bottom: 20px;
    padding-bottom: 16px;
    border-bottom: 1px solid var(--color-line);
}

.poem-modal-content .modal-quote {
    font-family: 'Noto Serif SC', 'SimSun', 'STSong', serif;
    font-size: 20px;
    font-weight: 600;
    line-height: 1.8;
    color: var(--color-green-dark);
    background: var(--color-mint);
    padding: 20px;
    border-radius: var(--radius-control);
    margin-bottom: 20px;
    text-align: center;
    border-left: 4px solid var(--color-green);
}

.poem-modal-content .modal-content-text {
    font-family: 'Noto Serif SC', 'SimSun', 'STSong', serif;
    font-size: 17px;
    line-height: 2;
    color: var(--color-text);
    white-space: pre-line;
}

.loading-skeleton {
    background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
    background-size: 200% 100%;
    animation: shimmer 1.5s infinite;
    border-radius: var(--radius-card);
    min-height: 200px;
}

@keyframes shimmer {
    0% { background-position: 200% 0; }
    100% { background-position: -200% 0; }
}

/* 卡片交错动画 */
.poem-card:nth-child(1) { animation-delay: 0.05s; }
.poem-card:nth-child(2) { animation-delay: 0.10s; }
.poem-card:nth-child(3) { animation-delay: 0.15s; }
.poem-card:nth-child(4) { animation-delay: 0.20s; }
.poem-card:nth-child(5) { animation-delay: 0.25s; }
.poem-card:nth-child(6) { animation-delay: 0.30s; }
.poem-card:nth-child(7) { animation-delay: 0.35s; }
.poem-card:nth-child(8) { animation-delay: 0.40s; }

@media (max-width: 1100px) {
    .poem-grid { grid-template-columns: repeat(2, 1fr); }
}

@media (max-width: 600px) {
    .poem-grid { grid-template-columns: 1fr; }

    .poem-quote { font-size: 16px; }

    .poem-modal-content .modal-quote { font-size: 17px; padding: 16px; }

    .poem-modal-content .modal-content-text { font-size: 15px; }
}
</style>

<script>
const ctx = '${pageContext.request.contextPath}';

function loadPoems() {
    const grid = document.getElementById('poemGrid');
    const btn = document.getElementById('refreshBtn');

    // 显示加载骨架屏
    grid.innerHTML = '';
    for (let i = 0; i < 8; i++) {
        const skeleton = document.createElement('div');
        skeleton.className = 'loading-skeleton';
        grid.appendChild(skeleton);
    }

    btn.disabled = true;
    btn.textContent = '加载中...';

    fetch(ctx + '/poem?action=random')
        .then(res => res.json())
        .then(data => {
            grid.innerHTML = '';
            var poems = data && data.data ? data.data : null;
            if (poems && poems.length > 0) {
                poems.forEach(function(poem) {
                    const card = createPoemCard(poem);
                    grid.appendChild(card);
                });
            } else {
                grid.innerHTML = '<div class="no-data" style="grid-column: 1/-1;">暂无诗词数据</div>';
            }
        })
        .catch(err => {
            console.error('加载诗词失败:', err);
            grid.innerHTML = '<div class="no-data" style="grid-column: 1/-1;">加载失败，请稍后重试</div>';
        })
        .finally(() => {
            btn.disabled = false;
            btn.textContent = '🔄 换一批';
        });
}

function createPoemCard(poem) {
    const card = document.createElement('div');
    card.className = 'poem-card';
    card.onclick = () => openModal(poem);

    const tagClass = getTagClass(poem.category);

    card.innerHTML = `
        <div class="poem-quote">\${escapeHtml(poem.quote)}</div>
        <div class="poem-meta">\${escapeHtml(poem.title)} · \${escapeHtml(poem.author)} · \${escapeHtml(poem.dynasty)}</div>
        <span class="poem-tag \${tagClass}">\${escapeHtml(poem.category)}</span>
    `;

    return card;
}

function getTagClass(category) {
    if (category.includes('词')) return 'tag-ci';
    if (category.includes('现代')) return 'tag-modern';
    return 'tag-poem';
}

function openModal(poem) {
    const modal = document.getElementById('poemModal');
    const body = document.getElementById('modalBody');
    const tagClass = getTagClass(poem.category);

    body.innerHTML = `
        <h2>\${escapeHtml(poem.title)}</h2>
        <div class="modal-meta">
            <span class="poem-tag \${tagClass}">\${escapeHtml(poem.category)}</span> &nbsp;
            \${escapeHtml(poem.author)} · \${escapeHtml(poem.dynasty)}
        </div>
        <div class="modal-quote">"\${escapeHtml(poem.quote)}"</div>
        <div class="modal-content-text">\${escapeHtml(poem.content)}</div>
    `;

    modal.style.display = 'flex';
    document.body.style.overflow = 'hidden';
}

function closeModal() {
    const modal = document.getElementById('poemModal');
    modal.style.display = 'none';
    document.body.style.overflow = '';
}

// 点击遮罩层关闭
document.getElementById('poemModal').addEventListener('click', function(e) {
    if (e.target === this) closeModal();
});

// ESC 关闭
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') closeModal();
});

function escapeHtml(str) {
    if (!str) return '';
    const div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
}

// 页面加载时获取诗词
loadPoems();
</script>
</body>
</html>
