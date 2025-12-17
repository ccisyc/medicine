<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.medicine.dao.MedicineDAO" %>
<%@ page import="com.medicine.dao.SupplierDAO" %>
<%@ page import="com.medicine.model.Medicine" %>
<%@ page import="java.util.List" %>
<%
    HttpSession s = request.getSession(false);
    String username = s == null ? null : (String) s.getAttribute("username");
    String role = s == null ? null : (String) s.getAttribute("role");

    // 直接在JSP中计算预警数
    MedicineDAO dao = new MedicineDAO();
    int stockWarning = 0;
    List<Medicine> lowStock = dao.getMedicinesWithLowStock(10);
    if (lowStock != null) stockWarning = lowStock.size();

    int expiryWarning = 0;
    List<Medicine> expiryList = dao.getMedicinesNearExpiry(30);
    if (expiryList != null) expiryWarning = expiryList.size();

    int totalWarning = stockWarning + expiryWarning;

    // 查询供应商数量
    int supplierCount = 0;
    try {
        SupplierDAO supplierDAO = new SupplierDAO();
        supplierCount = getActiveSupplierCount(supplierDAO);
    } catch (Exception e) {
        e.printStackTrace();
    }

    // 查询药品总数
    int medicineCount = 0;
    try {
        medicineCount = dao.getTotalMedicineCount();
    } catch (Exception e) {
        e.printStackTrace();
    }

    // 设置请求属性
    request.setAttribute("warningCount", totalWarning);
    request.setAttribute("supplierCount", supplierCount);
    request.setAttribute("medicineCount", medicineCount);
%>

<%!
    // 获取正在合作的供应商数量
    private int getActiveSupplierCount(SupplierDAO supplierDAO) {
        try {
            List<com.medicine.model.Supplier> suppliers = supplierDAO.getAllSuppliers();
            if (suppliers != null) {
                int activeCount = 0;
                for (com.medicine.model.Supplier supplier : suppliers) {
                    if (supplier.getStatus() != null && supplier.getStatus() == 1) {
                        activeCount++;
                    }
                }
                return activeCount;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
%>

<!doctype html>
<html>
<head>
    <meta charset="UTF-8">
    <title>中药仓库管理系统 - 首页</title>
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
            --highlight: #f1f8e9;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Microsoft YaHei', 'SimSun', serif;
            background: linear-gradient(135deg, #e8f5e9 0%, #f1f8e9 100%);
            color: var(--text-primary);
            line-height: 1.6;
            min-height: 100vh;
            position: relative;
        }

        /* 雨滴和小草背景效果 */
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
            opacity: 0.3;
        }

        @keyframes rain-fall {
            0% {
                transform: translateY(-100px) rotate(15deg);
                opacity: 0;
            }
            10% {
                opacity: 0.3;
            }
            90% {
                opacity: 0.3;
            }
            100% {
                transform: translateY(100vh) rotate(15deg);
                opacity: 0;
            }
        }

        .grass-container {
            position: fixed;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 100px;
            pointer-events: none;
            z-index: 2;
        }

        .grass {
            position: absolute;
            bottom: 0;
            font-size: 1.5rem;
            animation: grass-grow 4s ease-out forwards;
            opacity: 0;
            transform-origin: bottom;
        }

        @keyframes grass-grow {
            0% {
                transform: scaleY(0) rotate(0deg);
                opacity: 0;
            }
            50% {
                opacity: 0.6;
            }
            100% {
                transform: scaleY(1) rotate(var(--rotate, 0deg));
                opacity: 0.6;
            }
        }

        .floating-leaves {
            position: absolute;
            font-size: 1.2rem;
            opacity: 0.2;
            animation: float 6s ease-in-out infinite;
            z-index: 1;
        }

        @keyframes float {
            0%, 100% {
                transform: translateY(0px) rotate(0deg);
            }
            50% {
                transform: translateY(-20px) rotate(180deg);
            }
        }

        /* 导航栏样式 - 关键修改：确保按钮等宽 */
        .navbar {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-color));
            color: white;
            padding: 0;
            box-shadow: var(--shadow);
            position: sticky;
            top: 0;
            z-index: 1000;
            border-bottom: 3px solid var(--primary-dark);
        }

        .navbar-container {
            max-width: 100%;
            margin: 0 auto;
            display: flex;
            justify-content: space-between;
            align-items: stretch;
            padding: 0;
        }

        .logo {
            display: flex;
            align-items: center;
            font-size: 1.3rem;
            font-weight: 600;
            letter-spacing: 2px;
            padding: 0 2rem;
            background: rgba(0, 0, 0, 0.1);
            min-width: 250px;
        }

        .logo-icon {
            font-size: 1.8rem;
            margin-right: 0.5rem;
            filter: brightness(1.1);
            animation: gentle-sway 3s ease-in-out infinite;
        }

        @keyframes gentle-sway {
            0%, 100% { transform: rotate(-2deg); }
            50% { transform: rotate(2deg); }
        }

        .nav-menu {
            display: flex;
            list-style: none;
            flex: 1;
            margin: 0;
            padding: 0;
            justify-content: center;
        }

        .nav-menu a {
            color: white;
            text-decoration: none;
            padding: 1.2rem 1.5rem;
            display: block;
            transition: all 0.3s ease;
            border-bottom: 3px solid transparent;
            font-weight: 500;
            position: relative;
            text-align: center;
            flex: 1;
            min-width: 120px;
            white-space: nowrap;
        }

        .nav-menu a::before {
            content: '';
            position: absolute;
            bottom: -3px;
            left: 50%;
            width: 0;
            height: 2px;
            background: white;
            transition: all 0.3s ease;
            transform: translateX(-50%);
        }

        .nav-menu a:hover::before {
            width: 80%;
        }

        .nav-menu a.active {
            background: rgba(255,255,255,0.15);
        }

        .nav-menu a.active::before {
            width: 80%;
            background: white;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 1rem;
            padding: 0 2rem;
            background: rgba(0, 0, 0, 0.1);
            min-width: 300px;
            justify-content: flex-end;
        }

        .user-welcome {
            background: rgba(255,255,255,0.2);
            padding: 0.5rem 1rem;
            border-radius: 20px;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255,255,255,0.3);
            white-space: nowrap;
        }

        .logout-btn {
            background: rgba(255,255,255,0.25);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 10px;
            text-decoration: none;
            transition: all 0.3s ease;
            border: 1px solid rgba(255,255,255,0.4);
            font-size: 0.9rem;
            white-space: nowrap;
        }

        .logout-btn:hover {
            background: rgba(255,255,255,0.35);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }

        /* 主要内容区域 */
        .container {
            max-width: 1200px;
            margin: 2rem auto;
            padding: 0 2rem;
            position: relative;
            z-index: 10;
        }

        .dashboard-header {
            margin-bottom: 2.5rem;
            text-align: center;
            position: relative;
            padding-bottom: 1.5rem;
        }

        .dashboard-header::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 25%;
            right: 25%;
            height: 2px;
            background: linear-gradient(90deg, transparent, var(--accent-color), transparent);
        }

        .grass-decoration {
            display: flex;
            justify-content: center;
            gap: 1rem;
            margin-bottom: 1rem;
        }

        .grass-decoration span {
            font-size: 1.5rem;
            animation: grass-sway 3s ease-in-out infinite alternate;
        }

        .grass-decoration span:nth-child(1) { animation-delay: 0s; }
        .grass-decoration span:nth-child(2) { animation-delay: 0.5s; }
        .grass-decoration span:nth-child(3) { animation-delay: 1s; }
        .grass-decoration span:nth-child(4) { animation-delay: 1.5s; }

        @keyframes grass-sway {
            0% { transform: rotate(-5deg); }
            100% { transform: rotate(5deg); }
        }

        .dashboard-header h1 {
            color: var(--text-primary);
            margin-bottom: 0.5rem;
            font-size: 2.2rem;
            font-weight: 600;
            letter-spacing: 2px;
        }

        .dashboard-header p {
            color: var(--text-secondary);
            font-size: 1.1rem;
            font-style: italic;
        }

        /* 卡片样式 */
        .card-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .card {
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
            border: 1px solid var(--border);
            border-top: 4px solid var(--accent-color);
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
        }

        .card::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(129, 199, 132, 0.1), transparent);
            transition: left 0.5s;
        }

        .card:hover::before {
            left: 100%;
        }

        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 30px rgba(46, 125, 50, 0.2);
        }

        .card h3 {
            color: var(--primary-color);
            margin-bottom: 1rem;
            font-size: 1.2rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: 600;
        }

        .card-icon {
            font-size: 1.3rem;
        }

        .card p {
            color: var(--text-secondary);
            margin-bottom: 1rem;
            line-height: 1.5;
        }

        .card-stats {
            font-size: 2.2rem;
            font-weight: bold;
            color: var(--accent-color);
            text-align: center;
            margin: 1rem 0;
            font-family: 'SimSun', serif;
        }

        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 1rem;
            margin-top: 2rem;
        }

        .action-btn {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-color));
            color: white;
            padding: 1rem;
            border-radius: 10px;
            text-decoration: none;
            text-align: center;
            transition: all 0.3s ease;
            font-weight: 500;
            border: none;
            position: relative;
            overflow: hidden;
        }

        .action-btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            transition: left 0.5s;
        }

        .action-btn:hover::before {
            left: 100%;
        }

        .action-btn:hover {
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(129, 199, 132, 0.4);
        }

        .action-btn.secondary {
            background: linear-gradient(135deg, var(--primary-light), var(--primary-color));
        }

        .action-btn.secondary:hover {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-light));
        }

        .user-card {
            background: rgba(255, 255, 255, 0.95);
            border: 1px solid var(--border);
        }

        .system-info {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-top: 1rem;
        }

        .info-item {
            display: flex;
            justify-content: space-between;
            padding: 0.75rem 0;
            border-bottom: 1px solid var(--border);
        }

        .info-label {
            color: var(--text-secondary);
            font-weight: 500;
        }

        .info-value {
            color: var(--text-primary);
            font-weight: 600;
        }

        .welcome-message {
            text-align: center;
            margin: 1rem 0;
            padding: 1rem;
            background: rgba(129, 199, 132, 0.1);
            border-radius: 10px;
            border-left: 4px solid var(--accent-color);
        }

        /* 响应式设计 */
        @media (max-width: 1200px) {
            .navbar-container {
                flex-wrap: wrap;
            }

            .logo {
                flex: 1 0 100%;
                justify-content: center;
                padding: 1rem;
                min-width: auto;
            }

            .nav-menu {
                flex: 1 0 100%;
                order: 3;
                background: rgba(0, 0, 0, 0.05);
            }

            .nav-menu a {
                min-width: 0;
                padding: 1rem;
                font-size: 0.9rem;
            }

            .user-info {
                flex: 1;
                min-width: auto;
                justify-content: center;
                padding: 1rem;
            }
        }

        @media (max-width: 768px) {
            .navbar-container {
                flex-direction: column;
            }

            .nav-menu {
                flex-direction: column;
                width: 100%;
                margin: 0;
                order: 2;
            }

            .nav-menu a {
                padding: 1rem;
                text-align: center;
                border-bottom: 1px solid rgba(255,255,255,0.1);
                min-width: auto;
            }

            .user-info {
                flex-direction: column;
                gap: 0.5rem;
                width: 100%;
                order: 1;
                padding: 1rem;
            }

            .container {
                padding: 0 1rem;
            }

            .card-grid {
                grid-template-columns: 1fr;
            }

            .quick-actions {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
<!-- 背景效果 -->
<div class="rain-container" id="rainContainer"></div>
<div class="grass-container" id="grassContainer"></div>

<!-- 漂浮的叶子 -->
<div class="floating-leaves" style="top: 20%; left: 10%; animation-delay: 0s;">🍃</div>
<div class="floating-leaves" style="top: 30%; right: 15%; animation-delay: 2s;">🌿</div>
<div class="floating-leaves" style="bottom: 40%; left: 20%; animation-delay: 4s;">🍂</div>

<!-- 导航栏 - 关键修改：确保导航按钮等宽且正确跳转 -->
<nav class="navbar">
    <div class="navbar-container">
        <div class="logo">
            <span class="logo-icon">🌿</span>
            <span>中药仓库管理系统</span>
        </div>

        <ul class="nav-menu">
            <li><a href="<%=request.getContextPath()%>/" class="active">首页</a></li>
            <li><a href="<%=request.getContextPath()%>/medicines">中药管理</a></li>
            <li><a href="<%=request.getContextPath()%>/inventory/stock-in">入库管理</a></li>
            <li><a href="<%=request.getContextPath()%>/inventory/stock-out">出库管理</a></li>
            <li><a href="<%=request.getContextPath()%>/records">操作记录</a></li>
            <!-- 关键修改：修正供应商管理链接 -->
            <li><a href="<%=request.getContextPath()%>/suppliers">供应商管理</a></li>
            <li><a href="<%=request.getContextPath()%>/warnings">预警管理</a></li>
            <% if ("admin".equals(role)) { %>
            <li><a href="<%=request.getContextPath()%>/admin">系统管理</a></li>
            <% } %>
        </ul>

        <div class="user-info">
            <div class="user-welcome">
                欢迎, <strong><%= username != null ? username : "访客" %></strong>
                <span style="margin-left: 10px; opacity: 0.9;">(<%= role != null ? role : "未登录" %>)</span>
            </div>
            <a href="<%=request.getContextPath()%>/logout" class="logout-btn">退出登录</a>
        </div>
    </div>
</nav>

<!-- 主要内容 -->
<div class="container">
    <div class="dashboard-header">
        <div class="grass-decoration">
            <span>🌱</span>
            <span>🌿</span>
            <span>🍃</span>
            <span>🌱</span>
        </div>

        <h1>系统仪表盘</h1>
        <p>草木生长 · 药材管理 · 古法今用</p>
    </div>

    <div class="welcome-message">
        <p>欢迎使用中药仓库管理系统，让传统药材管理焕发新生机</p>
    </div>

    <!-- 统计卡片 -->
    <div class="card-grid">
        <div class="card">
            <h3><span class="card-icon">📦</span> 库存概况</h3>
            <p>当前系统内各类中药材的库存总量与分布情况</p>
            <div class="card-stats">${medicineCount}</div>
            <p>种中药材库存</p>
        </div>

        <div class="card">
            <h3><span class="card-icon">🏪</span> 供应商</h3>
            <p>正在合作的优质药材供应商数量统计</p>
            <div class="card-stats">${supplierCount}</div>
            <p>家合作供应商</p>
        </div>

        <div class="card">
            <h3><span class="card-icon">⚠️</span> 预警提醒</h3>
            <p>需要及时处理的库存预警和效期提醒</p>
            <div class="card-stats">${warningCount}</div>
            <p>个待处理预警</p>
        </div>
    </div>

    <!-- 快速操作 -->
    <div class="card">
        <h3><span class="card-icon">⚡</span> 快速操作</h3>
        <div class="quick-actions">
            <a href="<%=request.getContextPath()%>/medicines" class="action-btn">
                药品管理
            </a>
            <a href="<%=request.getContextPath()%>/inventory/stock-in" class="action-btn">
                药品入库
            </a>
            <a href="<%=request.getContextPath()%>/inventory/stock-out" class="action-btn secondary">
                药品出库
            </a>
            <!-- 添加供应商管理快速操作按钮 -->
            <a href="<%=request.getContextPath()%>/suppliers" class="action-btn secondary">
                供应商管理
            </a>
            <a href="<%=request.getContextPath()%>/records" class="action-btn secondary">
                操作记录
            </a>
            <% if ("admin".equals(role)) { %>
            <a href="<%=request.getContextPath()%>/admin" class="action-btn secondary">
                系统设置
            </a>
            <% } %>
        </div>
    </div>

    <!-- 用户信息 -->
    <div class="card user-card">
        <h3><span class="card-icon">👤</span> 用户信息</h3>
        <div class="system-info">
            <div class="info-item">
                <span class="info-label">用户名</span>
                <span class="info-value"><%= username %></span>
            </div>
            <div class="info-item">
                <span class="info-label">角色权限</span>
                <span class="info-value"><%= role %></span>
            </div>
            <div class="info-item">
                <span class="info-label">登录时间</span>
                <span class="info-value"><%= new java.util.Date() %></span>
            </div>
            <div class="info-item">
                <span class="info-label">系统状态</span>
                <span class="info-value" style="color: var(--accent-color);">运行正常</span>
            </div>
        </div>
        <div style="margin-top: 1rem; padding: 1rem; background: rgba(129, 199, 132, 0.1); border-radius: 10px;">
            <p style="color: var(--text-secondary); font-style: italic; text-align: center; margin: 0;">
                「药材管理，贵在精细；草木生长，生生不息」
            </p>
        </div>
    </div>
</div>

<script>
    // 创建雨滴效果
    function createRain() {
        const rainContainer = document.getElementById('rainContainer');
        const rainCount = 30;

        for (let i = 0; i < rainCount; i++) {
            const rainDrop = document.createElement('div');
            rainDrop.className = 'rain-drop';
            rainDrop.style.left = Math.random() * 100 + '%';
            rainDrop.style.animationDelay = Math.random() * 5 + 's';
            rainDrop.style.animationDuration = (2 + Math.random() * 3) + 's';
            rainContainer.appendChild(rainDrop);
        }
    }

    // 创建小草效果
    function createGrass() {
        const grassContainer = document.getElementById('grassContainer');
        const grassCount = 15;
        const grassTypes = ['🌱', '🌿', '🍃'];

        for (let i = 0; i < grassCount; i++) {
            const grass = document.createElement('div');
            grass.className = 'grass';
            grass.textContent = grassTypes[Math.floor(Math.random() * grassTypes.length)];
            grass.style.left = Math.random() * 100 + '%';
            grass.style.animationDelay = (Math.random() * 3) + 's';
            grass.style.setProperty('--rotate', (Math.random() * 20 - 10) + 'deg');
            grassContainer.appendChild(grass);
        }
    }

    // 初始化效果
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();

        // 定期更新小草效果
        setInterval(() => {
            const grassContainer = document.getElementById('grassContainer');
            grassContainer.innerHTML = '';
            createGrass();
        }, 10000);

        // 导航栏按钮等宽调整
        const navMenu = document.querySelector('.nav-menu');
        const navLinks = navMenu.querySelectorAll('a');
        const containerWidth = navMenu.clientWidth;
        const linkCount = navLinks.length;

        if (linkCount > 0) {
            const linkWidth = containerWidth / linkCount;
            navLinks.forEach(link => {
                link.style.flex = `0 0 ${linkWidth}px`;
            });
        }
    });

    // 窗口大小改变时重新调整导航栏
    window.addEventListener('resize', function() {
        const navMenu = document.querySelector('.nav-menu');
        const navLinks = navMenu.querySelectorAll('a');
        const containerWidth = navMenu.clientWidth;
        const linkCount = navLinks.length;

        if (linkCount > 0 && window.innerWidth > 768) {
            const linkWidth = containerWidth / linkCount;
            navLinks.forEach(link => {
                link.style.flex = `0 0 ${linkWidth}px`;
            });
        } else {
            navLinks.forEach(link => {
                link.style.flex = '1';
            });
        }
    });
</script>
</body>
</html>