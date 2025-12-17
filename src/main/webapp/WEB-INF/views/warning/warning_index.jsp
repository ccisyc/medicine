<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html>
<head>
    <meta charset="UTF-8">
    <title>药品预警系统</title>
    <style>
        /* 复用主页面的颜色变量，保持风格统一 */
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
            --warning-stock: #f0ad4e;
            --warning-expiry: #d9534f;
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

        /* 统一返回主页按钮样式 - 右上角固定位置 */
        .unified-back-home-btn {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1000;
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
        }

        .unified-back-home-btn:hover {
            background: linear-gradient(135deg, #75c278 0%, #43a047 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(76, 175, 80, 0.25);
            color: white;
            text-decoration: none;
        }

        /* 容器样式 */
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            position: relative;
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
            font-size: 1.8rem;
            color: var(--primary-color);
        }
        .page-title .icon {
            font-size: 1.5rem;
        }

        /* 搜索区域样式 - 复用主页面卡片风格 */
        .search-form {
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 1.5rem 2rem;
            border: 1px solid var(--border);
            border-top: 4px solid var(--accent-color);
            margin-bottom: 2rem;
        }
        .search-form h3 {
            color: var(--primary-color);
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .search-form .form-row {
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
            margin-bottom: 1rem;
        }
        .search-form label {
            color: var(--text-secondary);
            font-weight: 500;
            min-width: 80px;
            align-self: center;
        }
        .search-form input, .search-form select {
            padding: 0.6rem 1rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            flex: 1;
            min-width: 200px;
            max-width: 300px;
            background: var(--highlight);
        }
        .search-form button {
            background: var(--primary-color);
            color: white;
            border: none;
            padding: 0.6rem 1.5rem;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .search-form button:hover {
            background: var(--primary-dark);
        }

        /* 预警卡片样式 - 与主页面统一 */
        .warning-box {
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
            border: 1px solid var(--border);
            margin: 1.5rem 0;
        }
        .stock-warning {
            border-left: 4px solid var(--warning-stock);
        }
        .expiry-warning {
            border-left: 4px solid var(--warning-expiry);
        }
        .warning-box h2 {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--primary-color);
            margin-bottom: 1.5rem;
        }
        .warning-box h2 .icon {
            font-size: 1.2rem;
        }
        .warning-box .empty-tip {
            color: var(--text-secondary);
            padding: 1rem;
            background: var(--highlight);
            border-radius: 10px;
            text-align: center;
        }

        /* 表格美化 */
        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin: 1rem 0;
        }
        .data-table th {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            color: white;
            padding: 0.8rem 1rem;
            text-align: left;
            font-weight: 500;
        }
        .data-table td {
            padding: 0.8rem 1rem;
            border-bottom: 1px solid var(--border);
        }
        .data-table tr:hover {
            background: var(--highlight);
        }
        .data-table .low-stock {
            color: var(--warning-stock);
            font-weight: bold;
        }
        .data-table .expiry-soon {
            color: var(--warning-expiry);
            font-weight: bold;
        }

        /* 操作按钮样式 */
        .action-links {
            display: flex;
            gap: 0.5rem;
        }
        .action-btn {
            background: var(--accent-color);
            color: white;
            text-decoration: none;
            padding: 0.4rem 0.8rem;
            border-radius: 6px;
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }
        .action-btn:hover {
            background: var(--primary-color);
        }
        .action-btn.secondary {
            background: var(--primary-light);
        }

        /* 链接样式 */
        .view-all-link {
            color: var(--primary-color);
            text-decoration: none;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 0.3rem;
            margin-top: 1rem;
        }
        .view-all-link:hover {
            color: var(--primary-dark);
            text-decoration: underline;
        }
    </style>
</head>
<body>
<!-- 统一返回主页按钮 -->
<a href="${pageContext.request.contextPath}/" class="unified-back-home-btn">返回主页</a>

<div class="container">
    <!-- 页面标题 -->
    <div class="page-title">
        <span class="icon">⚠️</span>
        <h1>药品预警系统</h1>
    </div>

    <!-- 药品查询区域 -->
    <div class="search-form">
        <h3>🔍 药品信息查询</h3>
        <form action="${pageContext.request.contextPath}/warnings" method="get">
            <div class="form-row">
                <label for="keyword">关键词：</label>
                <input type="text" id="keyword" name="keyword" value="${keyword}" placeholder="药品名称或标签">
            </div>
            <div class="form-row">
                <label for="category">类别：</label>
                <select id="category" name="category">
                    <option value="all" ${selectedCategory == 'all' ? 'selected' : ''}>所有类别</option>
                    <c:forEach var="cat" items="${categories}">
                        <option value="${cat}" ${selectedCategory == cat ? 'selected' : ''}>${cat}</option>
                    </c:forEach>
                </select>
                <button type="submit">查询</button>
            </div>
        </form>
    </div>

    <!-- 库存预警卡片 -->
    <div class="warning-box stock-warning">
        <h2><span class="icon">📉</span> 库存预警（数量低于${stockThreshold}）</h2>
        <c:if test="${empty lowStockMedicines}">
            <div class="empty-tip">没有库存不足的药品</div>
        </c:if>
        <c:if test="${not empty lowStockMedicines}">
            <table class="data-table">
                <tr>
                    <th>ID</th>
                    <th>名称</th>
                    <th>类别</th>
                    <th>规格</th>
                    <th>单位</th>
                    <th>单价</th>
                    <th>当前库存</th>
                    <th>供应商</th>
                    <th>操作</th>
                </tr>
                <c:forEach var="med" items="${lowStockMedicines}">
                    <tr>
                        <td>${med.id}</td>
                        <td>${med.name}</td>
                        <td>${med.category}</td>
                        <td>${med.specification}</td>
                        <td>${med.unit}</td>
                        <td>${med.price}</td>
                        <td class="low-stock">${med.inventoryQuantity}</td>
                        <td>${med.supplier}</td>
                        <td class="action-links">
                            <a href="${pageContext.request.contextPath}/inventory/stock-in?medicineId=${med.id}" class="action-btn">入库</a>
                        </td>
                    </tr>
                </c:forEach>
            </table>
        </c:if>
        <a href="${pageContext.request.contextPath}/warnings?action=stock" class="view-all-link">查看全部库存预警 →</a>
    </div>

    <!-- 保质期预警卡片 -->
    <div class="warning-box expiry-warning">
        <h2><span class="icon">⏳</span> 保质期预警（${expiryWarningDays}天内过期）</h2>
        <c:if test="${empty expiryMedicines}">
            <div class="empty-tip">没有即将过期的药品</div>
        </c:if>
        <c:if test="${not empty expiryMedicines}">
            <table class="data-table">
                <tr>
                    <th>ID</th>
                    <th>名称</th>
                    <th>类别</th>
                    <th>规格</th>
                    <th>生产日期</th>
                    <th>有效期至</th>
                    <th>当前库存</th>
                    <th>供应商</th>
                    <th>操作</th>
                </tr>
                <c:forEach var="med" items="${expiryMedicines}">
                    <tr>
                        <td>${med.id}</td>
                        <td>${med.name}</td>
                        <td>${med.category}</td>
                        <td>${med.specification}</td>
                        <td>${med.productionDate}</td>
                        <td class="expiry-soon">${med.expiryDate}</td>
                        <td>${med.inventoryQuantity}</td>
                        <td>${med.supplier}</td>
                        <td class="action-links">
                            <a href="${pageContext.request.contextPath}/inventory/stock-out?medicineId=${med.id}" class="action-btn secondary">出库</a>
                        </td>
                    </tr>
                </c:forEach>
            </table>
        </c:if>
        <a href="${pageContext.request.contextPath}/warnings?action=expiry" class="view-all-link">查看全部保质期预警 →</a>
    </div>
</div>
</body>
</html>