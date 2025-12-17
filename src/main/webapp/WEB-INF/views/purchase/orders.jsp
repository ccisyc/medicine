<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 获取请求属性 - 安全地处理null值和类型转换
    java.util.List<com.medicine.model.PurchaseOrder> orders =
            (java.util.List<com.medicine.model.PurchaseOrder>) request.getAttribute("orders");
    String filterType = request.getAttribute("filterType") != null ?
            request.getAttribute("filterType").toString() : "";
    String filterName = request.getAttribute("filterName") != null ?
            request.getAttribute("filterName").toString() : "";

    // 安全地获取ID参数
    String supplierId = "";
    String medicineId = "";
    String medicineName = "";

    Object supplierIdObj = request.getAttribute("supplierId");
    if (supplierIdObj != null) {
        supplierId = supplierIdObj.toString();
    }

    Object medicineIdObj = request.getAttribute("medicineId");
    if (medicineIdObj != null) {
        medicineId = medicineIdObj.toString();
    }

    Object medicineNameObj = request.getAttribute("medicineName");
    if (medicineNameObj != null) {
        medicineName = medicineNameObj.toString();
    }

    // 从请求参数中获取ID（备用）
    if (supplierId.isEmpty() && request.getParameter("supplierId") != null) {
        supplierId = request.getParameter("supplierId");
    }
    if (medicineId.isEmpty() && request.getParameter("medicineId") != null) {
        medicineId = request.getParameter("medicineId");
    }

    // 计算统计信息
    double totalAmount = 0;
    int totalQuantity = 0;
    int orderCount = 0;

    if (orders != null) {
        orderCount = orders.size();
        for (com.medicine.model.PurchaseOrder order : orders) {
            if (order.getTotalPrice() != null) {
                totalAmount += order.getTotalPrice().doubleValue();
            }
            if (order.getQuantity() != null) {
                totalQuantity += order.getQuantity();
            }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>采购记录 - 中药仓库管理系统</title>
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
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 2rem;
            position: relative;
            z-index: 10;
        }

        .page-title {
            display: flex;
            align-items: center;
            gap: 0.8rem;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--border);
        }

        .page-title h1 {
            font-size: 2rem;
            color: var(--primary-color);
            text-shadow: 0 2px 4px rgba(46, 125, 50, 0.1);
        }

        /* 信息卡片样式 */
        .info-card {
            background: linear-gradient(135deg, #f1f8e9 0%, #e8f5e9 100%);
            padding: 25px;
            border-radius: 16px;
            margin-bottom: 25px;
            border-left: 6px solid var(--primary-color);
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.08);
        }

        .info-card h3 {
            margin-top: 0;
            color: var(--primary-color);
            font-size: 1.4rem;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .info-row {
            display: flex;
            gap: 30px;
            flex-wrap: wrap;
        }

        .info-item {
            background: white;
            padding: 10px 20px;
            border-radius: 10px;
            box-shadow: 0 2px 6px rgba(0,0,0,0.05);
            min-width: 200px;
        }

        .info-label {
            font-weight: 600;
            color: #555;
            margin-right: 8px;
        }

        .info-value {
            color: var(--primary-color);
            font-weight: 600;
        }

        /* 表格样式 */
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
            padding: 14px 16px;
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

        /* 状态标签 */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
            color: white;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
        }

        .status-pending {
            background: linear-gradient(135deg, #ff9800 0%, #f57c00 100%);
        }

        .status-completed {
            background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);
        }

        .status-cancelled {
            background: linear-gradient(135deg, #f44336 0%, #d32f2f 100%);
        }

        /* 金额样式 */
        .amount {
            font-weight: bold;
            color: var(--primary-color) !important;
            font-size: 15px;
        }

        /* 统计信息样式 */
        .stats-container {
            margin-top: 35px;
            padding: 25px;
            background: linear-gradient(135deg, #ffffff 0%, #f9fdf9 100%);
            border-radius: 16px;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.08);
            border: 1px solid rgba(129, 199, 132, 0.2);
        }

        .stats-container h3 {
            margin-top: 0;
            color: var(--primary-color);
            font-size: 1.3rem;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }

        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
            border-left: 5px solid;
            transition: transform 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
        }

        .stat-card:nth-child(1) {
            border-color: var(--primary-color);
        }

        .stat-card:nth-child(2) {
            border-color: #2196F3;
        }

        .stat-card:nth-child(3) {
            border-color: #FF9800;
        }

        .stat-label {
            font-weight: 600;
            color: #555;
            font-size: 14px;
            margin-bottom: 8px;
        }

        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text-primary);
        }

        .stat-value.total-amount {
            color: var(--primary-color);
        }

        .stat-value.total-quantity {
            color: #2196F3;
        }

        .stat-value.order-count {
            color: #FF9800;
        }

        /* 空状态提示 */
        .empty-tip {
            text-align: center;
            padding: 50px;
            background: white;
            border-radius: 12px;
            margin: 25px 0;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.08);
        }

        .empty-tip p {
            color: #777;
            font-size: 16px;
            margin: 10px 0;
        }

        .empty-icon {
            font-size: 3rem;
            color: #ddd;
            margin-bottom: 15px;
        }

        /* 按钮组 */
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

        .btn-back-detail {
            background: linear-gradient(135deg, var(--primary-light) 0%, var(--primary-color) 100%);
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(0,0,0,0.15);
            opacity: 0.95;
        }

        /* 备注样式 */
        .notes-cell {
            max-width: 200px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            cursor: help;
        }

        /* 数字格式 */
        .number-cell {
            text-align: right;
            font-family: 'Consolas', 'Microsoft YaHei', sans-serif;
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
        <h1>采购记录管理</h1>
    </div>

    <%-- 如果是药品采购记录，显示药品信息 --%>
    <% if ("medicine".equals(filterType) && !medicineName.isEmpty()) { %>
    <div class="info-card">
        <h3><%= medicineName %> - 采购记录</h3>
        <div class="info-row">
            <div class="info-item">
                <span class="info-label">药品ID：</span>
                <span class="info-value"><%= medicineId %></span>
            </div>
            <div class="info-item">
                <span class="info-label">记录数量：</span>
                <span class="info-value"><%= orderCount %> 条采购记录</span>
            </div>
            <% if (totalQuantity > 0) { %>
            <div class="info-item">
                <span class="info-label">采购总量：</span>
                <span class="info-value"><%= totalQuantity %> 件</span>
            </div>
            <% } %>
        </div>
    </div>
    <% } else if (!filterName.isEmpty()) { %>
    <div class="info-card">
        <h3><%= filterName %></h3>
        <div class="info-row">
            <div class="info-item">
                <span class="info-label">记录数量：</span>
                <span class="info-value"><%= orderCount %> 条采购记录</span>
            </div>
            <% if (totalAmount > 0) { %>
            <div class="info-item">
                <span class="info-label">采购总额：</span>
                <span class="info-value"><fmt:formatNumber value="<%= totalAmount %>" pattern="#,##0.00"/>元</span>
            </div>
            <% } %>
        </div>
    </div>
    <% } %>

    <% if (orders == null || orders.isEmpty()) { %>
    <div class="empty-tip">
        <div class="empty-icon"></div>
        <p>暂无采购记录</p>
        <p style="margin-top: 10px; color: #999; font-size: 14px;">
            <% if ("medicine".equals(filterType)) { %>
            该药品暂无采购记录
            <% } else { %>
            当前筛选条件下暂无相关采购记录
            <% } %>
        </p>
    </div>
    <% } else { %>
    <div style="overflow-x: auto;">
        <table>
            <thead>
            <tr>
                <th>订单编号</th>
                <% if (!"medicine".equals(filterType)) { %>
                <th>药品名称</th>
                <% } %>
                <th>供应商</th>
                <th>采购数量</th>
                <th>单价</th>
                <th>总价</th>
                <th>订单日期</th>
                <th>订单状态</th>
                <th>备注</th>
            </tr>
            </thead>
            <tbody>
            <% for (com.medicine.model.PurchaseOrder order : orders) { %>
            <tr>
                <td>
                    <span style="font-family: 'Consolas', monospace; font-weight: 600;">
                        <%= order.getOrderNo() != null ? order.getOrderNo() : "" %>
                    </span>
                </td>
                <% if (!"medicine".equals(filterType)) { %>
                <td>
                    <% if (order.getMedicineName() != null) { %>
                    <span style="color: var(--primary-color); font-weight: 500;"><%= order.getMedicineName() %></span>
                    <% } else { %>
                    <span style="color: #999;">-</span>
                    <% } %>
                </td>
                <% } %>
                <td>
                    <% if (order.getSupplierName() != null) { %>
                    <span style="color: #2196F3; font-weight: 500;"><%= order.getSupplierName() %></span>
                    <% } else { %>
                    <span style="color: #999;">-</span>
                    <% } %>
                </td>
                <td class="number-cell">
                    <span style="font-weight: 600;"><%= order.getQuantity() != null ? order.getQuantity() : 0 %></span> 件
                </td>
                <td class="number-cell">
                    <% if (order.getUnitPrice() != null) { %>
                    <span style="color: #666;"><fmt:formatNumber value="<%= order.getUnitPrice() %>" pattern="#,##0.00"/>元</span>
                    <% } else { %>
                    <span style="color: #999;">0.00元</span>
                    <% } %>
                </td>
                <td class="number-cell amount">
                    <% if (order.getTotalPrice() != null) { %>
                    <fmt:formatNumber value="<%= order.getTotalPrice() %>" pattern="#,##0.00"/>元
                    <% } else { %>
                    <span style="color: #999;">0.00元</span>
                    <% } %>
                </td>
                <td>
                    <% if (order.getOrderDate() != null) { %>
                    <span style="color: #666;">
                        <fmt:formatDate value="<%= order.getOrderDate() %>" pattern="yyyy-MM-dd"/>
                    </span>
                    <% } else { %>
                    <span style="color: #999;">-</span>
                    <% } %>
                </td>
                <td>
                    <%
                        String status = order.getStatus();
                        String statusClass = "";
                        String statusText = "";
                        String statusIcon = "";

                        if ("COMPLETED".equals(status)) {
                            statusClass = "status-completed";
                            statusText = "已完成";
                        } else if ("CANCELLED".equals(status)) {
                            statusClass = "status-cancelled";
                            statusText = "已取消";
                        } else {
                            statusClass = "status-pending";
                            statusText = "进行中";
                        }
                    %>
                    <span class="status-badge <%= statusClass %>">
                        <%= statusIcon %> <%= statusText %>
                    </span>
                </td>
                <td class="notes-cell" title="<%= order.getNotes() != null ? order.getNotes() : "无备注" %>">
                    <%
                        String notes = order.getNotes();
                        if (notes != null && !notes.isEmpty()) {
                            if (notes.length() > 15) {
                                notes = notes.substring(0, 15) + "...";
                            }
                    %>
                    <span style="color: #666;"><%= notes %></span>
                    <% } else { %>
                    <span style="color: #999;">-</span>
                    <% } %>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

    <!-- 统计信息 -->
    <div class="stats-container">
        <h3>采购统计总览</h3>
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-label">采购总额</div>
                <div class="stat-value total-amount">
                    <fmt:formatNumber value="<%= totalAmount %>" pattern="#,##0.00"/>元
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-label">总采购量</div>
                <div class="stat-value total-quantity">
                    <%= totalQuantity %>件
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-label">订单数量</div>
                <div class="stat-value order-count">
                    <%= orderCount %>笔
                </div>
            </div>
        </div>
    </div>
    <% } %>

    <!-- 操作按钮 -->
    <div class="btn-group">
        <a href="${pageContext.request.contextPath}/suppliers?action=view&id=1"
           class="btn btn-back-detail">
            返回供应商详情
        </a>
        <a href="${pageContext.request.contextPath}/suppliers?action=medicines&id=1"
           class="btn btn-back">
            返回供应商药品列表
        </a>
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

    // 表格行点击效果
    function addTableRowEffects() {
        const tableRows = document.querySelectorAll('table tbody tr');
        tableRows.forEach(row => {
            row.addEventListener('click', function() {
                this.style.backgroundColor = 'rgba(129, 199, 132, 0.1)';
                setTimeout(() => {
                    this.style.backgroundColor = '';
                }, 300);
            });
        });
    }

    // 初始化效果
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();
        addTableRowEffects();

        // 每10秒重新生成小草
        setInterval(() => {
            document.getElementById('grassContainer').innerHTML = '';
            createGrass();
        }, 10000);
    });
</script>
</body>
</html>