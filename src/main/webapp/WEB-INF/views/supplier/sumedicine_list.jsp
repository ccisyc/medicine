<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <title>供应商药品列表 - 中药仓库管理系统</title>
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

        /* 漂浮的叶子 */
        .floating-leaves {
            position: fixed;
            font-size: 2rem;
            opacity: 0.4;
            animation: float 20s infinite ease-in-out;
            pointer-events: none;
            z-index: 3;
        }

        @keyframes float {
            0%, 100% { transform: translateY(0) rotate(0deg); }
            50% { transform: translateY(-20px) rotate(180deg); }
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

        .supplier-info {
            background: linear-gradient(135deg, #f1f8e9 0%, #e8f5e9 100%);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            border-left: 6px solid var(--primary-color);
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.08);
        }

        .supplier-info h3 {
            margin-top: 0;
            color: var(--primary-color);
            font-size: 1.4rem;
            margin-bottom: 15px;
        }

        .info-row {
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
        }

        .info-item {
            background: white;
            padding: 8px 15px;
            border-radius: 8px;
            box-shadow: 0 2px 6px rgba(0,0,0,0.05);
        }

        .info-item span:first-child {
            font-weight: bold;
            color: #555;
            margin-right: 8px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            font-size: 14px;
            background: var(--surface);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.08);
        }

        th, td {
            padding: 12px 15px;
            text-align: left;
            border-bottom: 1px solid #e8f5e9;
        }

        th {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            color: white;
            font-weight: 600;
            font-size: 15px;
        }

        tr:hover {
            background-color: #f9f9f9;
            transition: background-color 0.3s ease;
        }

        .empty-tip {
            text-align: center;
            color: #777;
            padding: 40px;
            background: white;
            border-radius: 12px;
            margin: 20px 0;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.08);
        }

        .medicine-link {
            color: var(--primary-color);
            text-decoration: none;
            font-weight: 500;
            padding: 5px 10px;
            border-radius: 4px;
            background: rgba(129, 199, 132, 0.1);
            transition: all 0.3s ease;
        }

        .medicine-link:hover {
            text-decoration: none;
            background: rgba(129, 199, 132, 0.2);
            transform: translateY(-2px);
        }

        .btn-group {
            margin-top: 30px;
            display: flex;
            gap: 15px;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .btn-back {
            background: linear-gradient(135deg, #2196F3 0%, #1976D2 100%);
            color: white;
        }

        .btn-back-detail {
            background: linear-gradient(135deg, var(--primary-light) 0%, var(--primary-color) 100%);
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(0,0,0,0.15);
            opacity: 0.95;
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

<!-- 右上角按钮组 -->
<div class="top-right-buttons">
    <a href="${pageContext.request.contextPath}/" class="unified-btn">返回主页</a>
    <a href="${pageContext.request.contextPath}/medicines" class="unified-btn">药品管理</a>
    <a href="${pageContext.request.contextPath}/inventory/stock-in" class="unified-btn">入库管理</a>
    <a href="${pageContext.request.contextPath}/inventory/stock-out" class="unified-btn">出库管理</a>
    <a href="${pageContext.request.contextPath}/records" class="unified-btn">操作记录</a>
</div>

<div class="container">
    <div class="page-title">
        <h1>供应商药品列表</h1>
    </div>

    <div class="supplier-info">
        <h3>${supplier.supplierName} - 供应的药品</h3>
        <div class="info-row">
            <div class="info-item">
                <span>供应商ID：</span>
                <span style="color: var(--primary-color); font-weight: bold;">${supplier.id}</span>
            </div>
            <div class="info-item">
                <span>药品数量：</span>
                <span style="color: var(--primary-color); font-weight: bold;">
                    <c:choose>
                        <c:when test="${not empty medicines}">${medicines.size()} 种药品</c:when>
                        <c:otherwise>0 种药品</c:otherwise>
                    </c:choose>
                </span>
            </div>
            <div class="info-item">
                <span>供应商编码：</span>
                <span>${supplier.supplierCode}</span>
            </div>
        </div>
    </div>

    <c:if test="${empty medicines}">
        <div class="empty-tip">
            <p>该供应商暂无供应的药品</p>
        </div>
    </c:if>

    <c:if test="${not empty medicines}">
        <table>
            <thead>
            <tr>
                <th>药品名称</th>
                <th>类别</th>
                <th>规格</th>
                <th>单位</th>
                <th>当前库存</th>
                <th>价格</th>
                <th>供应商</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="medicine" items="${medicines}">
                <tr>
                    <td><strong>${medicine.name}</strong></td>
                    <td>${medicine.category}</td>
                    <td>${medicine.specification}</td>
                    <td>${medicine.unit}</td>
                    <td>
                        <span style="color: ${medicine.inventoryQuantity > 0 ? '#2e7d32' : '#f44336'}; font-weight: bold;">
                                ${medicine.inventoryQuantity}
                        </span>
                    </td>
                    <td><strong style="color: #ff9800;">${medicine.price}元</strong></td>
                    <td>${medicine.supplier}</td>
                    <td>
                        <a href="${pageContext.request.contextPath}/purchase/orders?medicineId=${medicine.id}"
                           class="medicine-link" title="查看该药品的采购记录">
                            查看采购记录
                        </a>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </c:if>

    <div class="btn-group">
        <a href="${pageContext.request.contextPath}/suppliers?action=view&id=${supplier.id}"
           class="btn btn-back-detail">返回供应商详情</a>
        <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-back">返回供应商列表</a>
    </div>
</div>

<script>
    // 创建雨滴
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

    // 创建生长的小草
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

    // 初始化效果
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();
        // 每10秒重新生成小草
        setInterval(() => {
            document.getElementById('grassContainer').innerHTML = '';
            createGrass();
        }, 10000);
    });
</script>
</body>
</html>