<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <title>供应商详情 - 中药仓库管理系统</title>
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

        .info-card {
            background: linear-gradient(135deg, #ffffff 0%, #f9fdf9 100%);
            padding: 30px;
            border-radius: 16px;
            margin-bottom: 25px;
            box-shadow: 0 8px 32px rgba(46, 125, 50, 0.1);
            border: 1px solid rgba(129, 199, 132, 0.2);
        }

        .info-row {
            display: flex;
            margin-bottom: 18px;
            padding-bottom: 18px;
            border-bottom: 1px solid rgba(129, 199, 132, 0.2);
            transition: all 0.3s ease;
        }

        .info-row:hover {
            background: rgba(129, 199, 132, 0.05);
            padding-left: 10px;
            border-radius: 8px;
        }

        .info-label {
            width: 140px;
            font-weight: 600;
            color: #555;
            font-size: 15px;
        }

        .info-value {
            flex: 1;
            color: #333;
            font-size: 15px;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 600;
            color: white;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
        }

        .status-active {
            background: linear-gradient(135deg, #2196F3 0%, #1976D2 100%);
        }

        .status-inactive {
            background: linear-gradient(135deg, #f44336 0%, #d32f2f 100%);
        }

        .btn-group {
            margin-top: 30px;
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 24px;
            text-decoration: none;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-size: 15px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .btn-back {
            background: linear-gradient(135deg, #2196F3 0%, #1976D2 100%);
            color: white;
        }

        .btn-edit {
            background: linear-gradient(135deg, #FF9800 0%, #F57C00 100%);
            color: white;
        }

        .btn-view-medicines {
            background: linear-gradient(135deg, var(--primary-light) 0%, var(--primary-color) 100%);
            color: white;
        }

        .btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(0,0,0,0.15);
            opacity: 0.95;
        }

        /* 供应商标题样式 */
        .supplier-header {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid rgba(129, 199, 132, 0.3);
        }

        .supplier-icon {
            font-size: 3rem;
            color: var(--primary-color);
        }

        .supplier-title {
            font-size: 1.8rem;
            color: var(--primary-color);
            font-weight: 600;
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
    <a href="${pageContext.request.contextPath}/inventory/stock-in" class="unified-btn">⬆入库管理</a>
    <a href="${pageContext.request.contextPath}/inventory/stock-out" class="unified-btn">⬇出库管理</a>
    <a href="${pageContext.request.contextPath}/records" class="unified-btn">操作记录</a>
</div>

<div class="container">
    <div class="supplier-header">
        <div class="supplier-icon">🏢</div>
        <div>
            <h1 class="supplier-title">供应商详情</h1>
            <p style="color: #666; font-size: 1rem; margin-top: 5px;">${supplier.supplierName} 的详细信息</p>
        </div>
    </div>

    <div class="info-card">
        <div class="info-row">
            <div class="info-label">供应商名称：</div>
            <div class="info-value">
                <strong style="color: var(--primary-color); font-size: 1.2rem;">${supplier.supplierName}</strong>
            </div>
        </div>
        <div class="info-row">
            <div class="info-label">供应商编码：</div>
            <div class="info-value">
                <span style="background: rgba(129, 199, 132, 0.1); padding: 4px 12px; border-radius: 4px;">
                    ${supplier.supplierCode}
                </span>
            </div>
        </div>
        <div class="info-row">
            <div class="info-label">状态：</div>
            <div class="info-value">
                <span class="status-badge ${supplier.status == 1 ? 'status-active' : 'status-inactive'}">
                    ${supplier.status == 1 ? '✅' : '❌'} ${supplier.statusText}
                </span>
            </div>
        </div>
        <div class="info-row">
            <div class="info-label">类型：</div>
            <div class="info-value">
                <span style="color: #ff9800; font-weight: 500;">${supplier.type}</span>
            </div>
        </div>
        <div class="info-row">
            <div class="info-label">联系人：</div>
            <div class="info-value">👤 ${supplier.contactPerson}</div>
        </div>
        <div class="info-row">
            <div class="info-label">联系电话：</div>
            <div class="info-value">📞 ${supplier.phone}</div>
        </div>
        <div class="info-row">
            <div class="info-label">邮箱：</div>
            <div class="info-value">📧 ${supplier.email}</div>
        </div>
        <div class="info-row">
            <div class="info-label">地址：</div>
            <div class="info-value">📍 ${supplier.address}</div>
        </div>
        <div class="info-row">
            <div class="info-label">营业执照：</div>
            <div class="info-value">📄 ${supplier.businessLicense}</div>
        </div>
        <div class="info-row">
            <div class="info-label">税务登记号：</div>
            <div class="info-value">🏛️ ${supplier.taxNumber}</div>
        </div>
        <div class="info-row">
            <div class="info-label">银行账户：</div>
            <div class="info-value">🏦 ${supplier.bankAccount}</div>
        </div>
        <div class="info-row" style="border-bottom: none; margin-bottom: 0; padding-bottom: 0;">
            <div class="info-label">付款条件：</div>
            <div class="info-value">
                <div style="background: rgba(129, 199, 132, 0.1); padding: 12px; border-radius: 8px;">
                    💳 ${supplier.paymentTerms}
                </div>
            </div>
        </div>
    </div>

    <div class="btn-group">
        <a href="javascript:void(0);"
           onclick="window.location='${pageContext.request.contextPath}/suppliers?action=medicines&id=${supplier.id}'"
           class="btn btn-view-medicines">💊 查看供应的药品</a>
        <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-back">⬅️ 返回供应商列表</a>
        <a href="${pageContext.request.contextPath}/suppliers?action=edit&id=${supplier.id}"
           class="btn btn-edit">✏️ 编辑供应商</a>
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