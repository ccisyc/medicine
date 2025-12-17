<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html>
<head>
    <meta charset="UTF-8">
    <title>库存预警详情</title>
    <style>
        /* 复用统一的颜色变量 */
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

        /* 统一按钮容器样式 - 右上角固定位置 */
        .button-container {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1000;
            display: flex;
            gap: 10px;
        }

        /* 统一返回主页按钮样式 */
        .unified-back-home-btn {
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

        /* 返回上一页按钮样式 */
        .back-btn {
            background: linear-gradient(135deg, #a5d6a7 0%, #66bb6a 100%);
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 10px;
            border: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(165, 214, 167, 0.15);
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

        .back-btn:hover {
            background: linear-gradient(135deg, #95c697 0%, #56a356 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(165, 214, 167, 0.25);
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

        /* 预警卡片样式 */
        .warning-box {
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
            border: 1px solid var(--border);
            border-left: 4px solid var(--warning-stock);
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
    </style>
</head>
<body>
<!-- 统一按钮容器 -->
<div class="button-container">
    <!-- 返回上一页按钮 -->
    <a href="javascript:history.back()" class="back-btn">返回上一页</a>
    <!-- 返回主页按钮 -->
    <a href="${pageContext.request.contextPath}/" class="unified-back-home-btn">返回主页</a>
</div>

<div class="container">
    <!-- 页面标题 -->
    <div class="page-title">
        <span class="icon">📉</span>
        <h1>库存预警详情</h1>
    </div>

    <div class="warning-box">
        <p>以下药品库存数量低于${stockThreshold}，请及时补充：</p>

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
    </div>
</div>
</body>
</html>