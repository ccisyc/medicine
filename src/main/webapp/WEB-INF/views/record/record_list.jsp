<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>操作记录 - 中药仓库管理系统</title>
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

        /* 表格样式优化 */
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            background: #ffffff;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(76, 175, 80, 0.05);
        }
        th, td {
            padding: 14px 18px;
            text-align: left;
            border-bottom: 1px solid #e8f5e9;
        }
        th {
            background: linear-gradient(135deg, #e8f5e9 0%, #f1f8e9 100%);
            color: #2e7d32;
            font-weight: 500;
            font-size: 15px;
            position: sticky;
            top: 0;
            z-index: 5;
        }
        tr:hover { background-color: #fafbf7; transition: background-color 0.3s ease; }
        .empty-row td {
            text-align: center;
            color: #757575;
            padding: 40px 0;
            font-size: 15px;
        }

        /* 操作类型标签优化 */
        .label {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 500;
            color: white;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }
        .label-in {
            background: linear-gradient(135deg, #81c784 0%, #4caf50 100%);
        }
        .label-out {
            background: linear-gradient(135deg, #ef5350 0%, #c62828 100%);
        }

        @media (max-width: 768px) {
            .container { padding: 20px; margin: 0 15px; }
            .table-wrapper { overflow-x: auto; margin-top: 10px; border-radius: 12px; }
            table { min-width: 600px; }
            .top-right-buttons { top: 15px; right: 15px; }
            .unified-btn { padding: 8px 16px; font-size: 13px; }
            h2 { font-size: 20px; }
            th, td { padding: 12px 10px; font-size: 14px; }
            .label { padding: 4px 8px; font-size: 12px; }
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
    <a href="${pageContext.request.contextPath}/suppliers" class="unified-btn">供应商管理</a>
</div>

<div class="container">
    <div class="page-title">
        <h1>操作记录</h1>
    </div>

    <!-- 表格 -->
    <div class="table-wrapper">
        <table>
            <thead>
            <tr>
                <th>ID</th><th>药品名称</th><th>操作员</th><th>操作类型</th><th>数量</th><th>操作时间</th><th>备注</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="record" items="${records}">
                <tr>
                    <td>${record.id}</td><td>${record.medicineName}</td><td>${record.username}</td>
                    <td>
                        <span class="label label-${record.operationType eq 'IN' ? 'in' : 'out'}">
                                ${record.operationType eq 'IN' ? '入库' : '出库'}
                        </span>
                    </td>
                    <td>${record.quantity}</td>
                    <td><fmt:formatDate value="${record.operationTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                    <td>${record.notes}</td>
                </tr>
            </c:forEach>
            <c:if test="${empty records}">
                <tr class="empty-row"><td colspan="7">暂无操作记录</td></tr>
            </c:if>
            </tbody>
        </table>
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
        setInterval(() => {
            document.getElementById('grassContainer').innerHTML = '';
            createGrass();
        }, 10000);
    });
</script>
</body>
</html>