<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>药品详情 - 中药仓库管理系统</title>
    <style>
        :root {
            --primary-color: #2e7d32;
            --primary-dark: #1b5e20;
            --primary-light: #4caf50;
            --accent-color: #81c784;
            --background: #e8f5e9;
            --surface: #ffffff;
            --text-primary: #1b5e20;
            --text-secondary: #388e3c;
            --border: #c8e6c9;
            --shadow: 0 8px 32px rgba(46, 125, 50, 0.15);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Microsoft YaHei', 'SimSun', serif;
        }

        body {
            background: linear-gradient(135deg, #e8f5e9 0%, #f1f8e9 100%);
            color: var(--text-primary);
            line-height: 1.6;
            min-height: 100vh;
            padding: 2rem 0;
        }

        /* 雨滴效果 */
        .rain-container {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
        }

        .rain-drop {
            position: absolute;
            width: 2px;
            height: 15px;
            background: linear-gradient(transparent, var(--accent-color));
            animation: rain-fall linear infinite;
            opacity: 0.6;
        }

        @keyframes rain-fall {
            0% { transform: translateY(-100px) rotate(15deg); opacity: 0; }
            10% { opacity: 0.6; }
            90% { opacity: 0.6; }
            100% { transform: translateY(100vh) rotate(15deg); opacity: 0; }
        }

        /* 生长的小草容器 */
        .grass-container {
            position: fixed;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 150px;
            pointer-events: none;
            z-index: 2;
        }

        .grass {
            position: absolute;
            bottom: 0;
            font-size: 2rem;
            animation: grass-grow 4s ease-out forwards;
            opacity: 0;
            transform-origin: bottom;
        }

        @keyframes grass-grow {
            0% { transform: scaleY(0) rotate(0deg); opacity: 0; }
            50% { opacity: 0.8; }
            100% { transform: scaleY(1) rotate(var(--rotate, 0deg)); opacity: 0.7; }
        }

        /* 右上角按钮组 */
        .top-right-buttons {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1000;
            display: flex;
            gap: 10px;
        }

        .unified-btn {
            background: linear-gradient(135deg, #81c784 0%, #4caf50 100%);
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 10px;
            border: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.15);
            display: inline-flex;
            align-items: center;
            gap: 5px;
            cursor: pointer;
        }
        .unified-btn:hover {
            background: linear-gradient(135deg, #75c278 0%, #43a047 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(76, 175, 80, 0.25);
            color: white;
            text-decoration: none;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            position: relative;
            z-index: 10;
        }

        /* 页面标题 */
        .page-title {
            display: flex;
            align-items: center;
            gap: 0.8rem;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--border);
        }
        .page-title h1 {
            font-size: 2rem;
            color: var(--primary-color);
            text-shadow: 0 2px 4px rgba(46, 125, 50, 0.1);
        }

        /* 药品详情卡片 */
        .detail-card {
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
            border: 1px solid var(--border);
            border-top: 4px solid var(--accent-color);
            margin-bottom: 2rem;
        }

        .detail-card h2 {
            color: var(--primary-color);
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 1.4rem;
        }

        /* 信息网格布局 */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 2rem;
            margin-top: 1rem;
        }

        .info-section {
            background: #f9f9f9;
            padding: 1.5rem;
            border-radius: 15px;
            border-left: 4px solid var(--primary-color);
        }

        .info-section h3 {
            color: var(--primary-color);
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 1.2rem;
        }

        .info-row {
            display: flex;
            margin-bottom: 1rem;
            padding-bottom: 0.8rem;
            border-bottom: 1px dashed var(--border);
        }

        .info-label {
            width: 120px;
            font-weight: 600;
            color: var(--text-secondary);
            flex-shrink: 0;
            font-size: 14px;
        }

        .info-value {
            flex: 1;
            color: var(--text-primary);
            font-size: 14px;
        }

        .info-value.warning {
            color: #f44336;
            font-weight: 600;
        }

        .info-value.normal {
            color: var(--primary-color);
            font-weight: 500;
        }

        .info-value .expired-warning {
            color: #f44336;
            margin-left: 10px;
            font-weight: 500;
        }

        .info-value .low-stock-warning {
            color: #ff9800;
            margin-left: 10px;
            font-weight: 500;
        }

        /* 标签容器 */
        .tags-container {
            display: flex;
            flex-wrap: wrap;
            gap: 5px;
            margin-top: 5px;
        }

        .tag {
            background: linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%);
            color: var(--primary-dark);
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            border: 1px solid var(--border);
            font-weight: 500;
        }

        /* 按钮组 */
        .btn-group {
            margin-top: 2rem;
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
            padding: 1.5rem;
            background: var(--surface);
            border-radius: 15px;
            box-shadow: 0 4px 16px rgba(46, 125, 50, 0.1);
        }

        .action-btn {
            background: linear-gradient(135deg, var(--primary-light) 0%, var(--primary-color) 100%);
            color: white;
            padding: 12px 24px;
            text-decoration: none;
            border-radius: 10px;
            border: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.15);
            display: inline-flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
        }

        .action-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(76, 175, 80, 0.25);
            color: white;
            text-decoration: none;
        }

        .action-btn.secondary {
            background: linear-gradient(135deg, #2196F3 0%, #1976D2 100%);
            box-shadow: 0 4px 12px rgba(33, 150, 243, 0.15);
        }

        .action-btn.secondary:hover {
            box-shadow: 0 6px 16px rgba(33, 150, 243, 0.25);
        }

        .action-btn.back {
            background: linear-gradient(135deg, #9e9e9e 0%, #757575 100%);
            box-shadow: 0 4px 12px rgba(158, 158, 158, 0.15);
        }

        .action-btn.back:hover {
            box-shadow: 0 6px 16px rgba(158, 158, 158, 0.25);
        }

        /* 空状态 */
        .empty-state {
            text-align: center;
            padding: 3rem;
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
        }

        .empty-state h3 {
            color: #f44336;
            margin-bottom: 1rem;
            font-size: 1.3rem;
        }

        .empty-state p {
            color: var(--text-secondary);
            margin-bottom: 1.5rem;
        }

        /* 日期值样式 */
        .date-value {
            font-family: 'Consolas', 'Courier New', monospace;
            font-size: 13px;
        }

        /* 图标样式 */
        .icon {
            font-size: 1.2em;
        }

        /* 新增：药品图片样式 */
        .medicine-image-section {
            margin: 20px 0;
            padding: 20px;
            background: #f9f9f9;
            border-radius: 12px;
            border: 1px solid #c8e6c9;
        }

        .medicine-image-container {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
        }

        .main-image {
            width: 300px;
            height: 300px;
            border-radius: 12px;
            overflow: hidden;
            border: 3px solid #81c784;
            background: white;
            margin-bottom: 15px;
        }

        .main-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .default-image {
            width: 300px;
            height: 300px;
            border-radius: 12px;
            background: linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            border: 3px dashed #81c784;
            color: #666;
            font-size: 14px;
            margin-bottom: 15px;
        }

        .default-image .icon {
            font-size: 48px;
            margin-bottom: 10px;
            color: #81c784;
        }

        .image-actions {
            display: flex;
            gap: 10px;
            margin-top: 10px;
        }

        .image-action-btn {
            padding: 8px 16px;
            background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);
            color: white;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.3s ease;
        }

        .image-action-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.3);
        }

        /* 响应式调整 */
        @media (max-width: 768px) {
            .main-image, .default-image {
                width: 250px;
                height: 250px;
            }
        }
    </style>
</head>
<body>
<!-- 雨滴效果 -->
<div class="rain-container" id="rainContainer"></div>

<!-- 生长的小草 -->
<div class="grass-container" id="grassContainer"></div>

<!-- 漂浮的叶子 -->
<div class="floating-leaves" style="top: 20%; left: 10%; animation-delay: 0s;">🍃</div>
<div class="floating-leaves" style="top: 30%; right: 15%; animation-delay: 2s;">🌿</div>
<div class="floating-leaves" style="bottom: 40%; left: 20%; animation-delay: 4s;">🍂</div>

<!-- 右上角按钮组（与medicine_list一致） -->
<div class="top-right-buttons">
    <a href="${pageContext.request.contextPath}/" class="unified-btn">返回主页</a>
    <a href="${pageContext.request.contextPath}/inventory/stock-in" class="unified-btn">入库管理</a>
    <a href="${pageContext.request.contextPath}/inventory/stock-out" class="unified-btn">出库管理</a>
    <a href="${pageContext.request.contextPath}/records" class="unified-btn">操作记录</a>
    <a href="${pageContext.request.contextPath}/suppliers" class="unified-btn">供应商管理</a>
</div>

<div class="container">
    <div class="page-title">
        <span class="icon">🌿</span>
        <h1>药品详情</h1>
    </div>

    <c:if test="${empty medicine}">
        <div class="empty-state">
            <h3>⚠️ 药品信息不存在</h3>
            <p>该药品可能已被删除或ID不存在，请返回药品列表页面。</p>
            <a href="${pageContext.request.contextPath}/medicines" class="action-btn back">返回药品列表</a>
        </div>
    </c:if>

    <c:if test="${not empty medicine}">
        <!-- 新增：药品图片区域 -->
        <div class="medicine-image-section">
            <h3 style="margin-bottom: 15px; color: var(--primary-color); display: flex; align-items: center; gap: 8px;">
                <span class="icon">📷</span> 药品图片
            </h3>

            <!-- 修改图片显示部分 -->
            <div class="medicine-image-container">
                <c:choose>
                    <c:when test="${not empty medicine.imageFileName}">
                        <div class="main-image">
                            <img src="${pageContext.request.contextPath}/medicine_images/${medicine.imageFileName}"
                                 alt="${medicine.name} 图片"
                                 onerror="this.onerror=null;
                                         this.src='${pageContext.request.contextPath}/images/default-medicine.png';
                                         this.alt='默认药品图片'">
                        </div>
                        <div class="image-actions">
                            <a href="${pageContext.request.contextPath}/medicine_images/${medicine.imageFileName}"
                               target="_blank"
                               class="image-action-btn">
                                <span>👁️</span> 查看大图
                            </a>
                            <a href="${pageContext.request.contextPath}/inventory/stock-in?medicineId=${medicine.id}"
                               class="image-action-btn">
                                <span>🔄</span> 更换图片
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="default-image">
                            <div class="icon">📷</div>
                            <div>暂无药品图片</div>
                            <div style="font-size: 12px; margin-top: 5px;">可在入库时上传图片</div>
                        </div>
                        <div class="image-actions">
                            <a href="${pageContext.request.contextPath}/inventory/stock-in?medicineId=${medicine.id}"
                               class="image-action-btn">
                                <span>📤</span> 上传图片
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- 药品详情主卡片 -->
        <div class="detail-card">
            <h2><span class="icon">📋</span> ${medicine.name} - 详细信息</h2>

            <div class="info-grid">
                <!-- 基本信息区域 -->
                <div class="info-section">
                    <h3><span class="icon">📋</span> 基本信息</h3>
                    <div class="info-row">
                        <div class="info-label">药品ID：</div>
                        <div class="info-value">${medicine.id}</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">药品名称：</div>
                        <div class="info-value">${medicine.name}</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">药品类别：</div>
                        <div class="info-value">${medicine.category}</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">规格：</div>
                        <div class="info-value">${medicine.specification}</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">单位：</div>
                        <div class="info-value">${medicine.unit}</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">单价：</div>
                        <div class="info-value"><fmt:formatNumber value="${medicine.price}" pattern="#,##0.00"/> 元</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">供应商：</div>
                        <div class="info-value">${medicine.supplier}</div>
                    </div>
                </div>

                <!-- 库存与效期信息区域 -->
                <div class="info-section">
                    <h3><span class="icon">📦</span> 库存与效期</h3>
                    <div class="info-row">
                        <div class="info-label">当前库存：</div>
                        <div class="info-value ${medicine.inventoryQuantity <= 10 ? 'warning' : 'normal'}">
                                ${medicine.inventoryQuantity} ${medicine.unit}
                            <c:if test="${medicine.inventoryQuantity <= 10}">
                                <span class="low-stock-warning">(库存不足)</span>
                            </c:if>
                        </div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">生产日期：</div>
                        <div class="info-value date-value">
                            <c:choose>
                                <c:when test="${not empty medicine.productionDate}">
                                    <fmt:formatDate value="${medicine.productionDate}" pattern="yyyy-MM-dd"/>
                                </c:when>
                                <c:otherwise>
                                    <span style="color: #9e9e9e;">未设置</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">有效期至：</div>
                        <div class="info-value date-value">
                            <c:choose>
                                <c:when test="${not empty medicine.expiryDate}">
                                    <fmt:formatDate value="${medicine.expiryDate}" pattern="yyyy-MM-dd"/>
                                    <!-- 安全地检查是否即将过期 -->
                                    <c:if test="${not empty medicine.expiryDate and not empty thirtyDaysLater}">
                                        <c:if test="${medicine.expiryDate.time lt thirtyDaysLater.time}">
                                            <span class="expired-warning">(即将过期)</span>
                                        </c:if>
                                    </c:if>
                                </c:when>
                                <c:otherwise>
                                    <span style="color: #9e9e9e;">未设置</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">特性标签：</div>
                        <div class="info-value">
                            <div class="tags-container">
                                <c:if test="${not empty medicine.tags}">
                                    <c:forEach items="${medicine.tags.split(',')}" var="tag">
                                        <span class="tag">${tag.trim()}</span>
                                    </c:forEach>
                                </c:if>
                                <c:if test="${empty medicine.tags}">
                                    <span style="color: #9e9e9e;">暂无标签</span>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">图片文件：</div>
                        <div class="info-value">
                            <c:choose>
                                <c:when test="${not empty medicine.imageFileName}">
                                    ${medicine.imageFileName}
                                </c:when>
                                <c:otherwise>
                                    <span style="color: #9e9e9e;">未上传图片</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 操作按钮组 -->
        <div class="btn-group">
            <a href="${pageContext.request.contextPath}/inventory/stock-in?medicineId=${medicine.id}"
               class="action-btn">
                <span>📥</span> 入库操作
            </a>
            <a href="${pageContext.request.contextPath}/inventory/stock-out?medicineId=${medicine.id}"
               class="action-btn secondary">
                <span>📤</span> 出库操作
            </a>
            <a href="${pageContext.request.contextPath}/inventory/stock-in?medicineId=${medicine.id}"
               class="action-btn secondary">
                <span>📷</span> 管理图片
            </a>
            <a href="${pageContext.request.contextPath}/medicines" class="action-btn back">
                <span>↩️</span> 返回药品列表
            </a>
        </div>
    </c:if>
</div>

<script>
    // 创建雨滴效果（与medicine_list一致）
    function createRain() {
        const rainContainer = document.getElementById('rainContainer');
        const rainCount = 50;
        for (let i = 0; i < rainCount; i++) {
            const rainDrop = document.createElement('div');
            rainDrop.className = 'rain-drop';
            rainDrop.style.left = Math.random() * 100 + '%';
            rainDrop.style.animationDelay = Math.random() * 5 + 's';
            rainDrop.style.animationDuration = (1 + Math.random() * 2) + 's';
            rainContainer.appendChild(rainDrop);
        }
    }

    // 创建生长的小草（与medicine_list一致）
    function createGrass() {
        const grassContainer = document.getElementById('grassContainer');
        const grassCount = 20;
        const grassTypes = ['🌱', '🌿', '🍃'];
        for (let i = 0; i < grassCount; i++) {
            const grass = document.createElement('div');
            grass.className = 'grass';
            grass.textContent = grassTypes[Math.floor(Math.random() * grassTypes.length)];
            grass.style.left = Math.random() * 100 + '%';
            grass.style.animationDelay = (Math.random() * 3) + 's';
            grass.style.setProperty('--rotate', (Math.random() * 30 - 15) + 'deg');
            grass.style.fontSize = (1 + Math.random() * 1.5) + 'rem';
            grassContainer.appendChild(grass);
        }
    }

    // 页面加载时初始化动画效果
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();
    });
</script>
</body>
</html>