<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>供应商管理 - 中药仓库管理系统</title>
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

        /* 表格样式 */
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            font-size: 14px;
            background: var(--surface);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(76, 175, 80, 0.05);
        }
        th, td {
            padding: 10px 12px;
            text-align: left;
            border-bottom: 1px solid #e8f5e9;
        }
        th {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            color: white;
            font-weight: 600;
        }
        tr:hover { background-color: #f9f9f9; }
        .empty-row td {
            text-align: center;
            color: #777;
            padding: 20px;
        }

        /* 按钮样式 */
        .btn {
            display: inline-block;
            padding: 6px 12px;
            text-decoration: none;
            border-radius: 4px;
            border: none;
            cursor: pointer;
            font-size: 13px;
            margin: 0 2px;
        }
        .btn-add {
            background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);
            color: white;
            margin-bottom: 20px;
            padding: 8px 16px;
        }
        .btn-view { background-color: #4CAF50; color: white; }
        .btn-edit { background-color: #FF9800; color: white; }
        .btn-delete { background-color: #f44336; color: white; }
        .btn:hover { opacity: 0.9; }

        /* 状态标签 */
        .status-badge {
            padding: 3px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: bold;
            color: white;
        }
        .status-active { background-color: #2196F3; }
        .status-inactive { background-color: #f44336; }

        /* 提示框 */
        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 4px;
            font-weight: bold;
        }
        .alert-success {
            background-color: #e8f5e9;
            color: #2e7d32;
            border: 1px solid #c8e6c9;
        }
        .alert-error {
            background-color: #ffebee;
            color: #c62828;
            border: 1px solid #ffcdd2;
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
        <span class="icon">🏢</span>
        <h1>供应商管理</h1>
    </div>

    <c:if test="${not empty sessionScope.successMessage}">
        <div class="alert alert-success">${sessionScope.successMessage}</div>
        <c:remove var="successMessage" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
        <div class="alert alert-error">${sessionScope.errorMessage}</div>
        <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <a href="${pageContext.request.contextPath}/suppliers?action=add" class="btn btn-add">添加新供应商</a>

    <table>
        <thead>
        <tr>
            <th>ID</th><th>供应商编码</th><th>名称</th><th>状态</th><th>类型</th>
            <th>联系人</th><th>联系电话</th><th>邮箱</th><th>地址</th>
            <th>营业执照</th><th>银行账户</th><th>购入药品</th><th>操作</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="supplier" items="${suppliers}">
            <tr>
                <td>${supplier.id}</td><td>${supplier.supplierCode}</td><td>${supplier.supplierName}</td>
                <td>
                    <span class="status-badge ${supplier.status == 1 ? 'status-active' : 'status-inactive'}">
                            ${supplier.statusText}
                    </span>
                </td>
                <td>${supplier.type}</td><td>${supplier.contactPerson}</td><td>${supplier.phone}</td>
                <td>${supplier.email}</td><td>${supplier.address}</td><td>${supplier.businessLicense}</td>
                <td>${supplier.bankAccount}</td>
                <td>
                    <c:if test="${supplier.medicineCount > 0}">
                        <a href="javascript:void(0);"
                           onclick="window.location='${pageContext.request.contextPath}/suppliers?action=medicines&id=${supplier.id}'"
                           class="medicine-link" title="查看药品详情">
                                ${supplier.medicineCount}种药品
                        </a>
                    </c:if>
                    <c:if test="${supplier.medicineCount == 0}">暂无药品</c:if>
                </td>
                <td class="action-cell">
                    <a href="${pageContext.request.contextPath}/suppliers?action=view&id=${supplier.id}"
                       class="btn btn-view">查看</a>
                    <a href="${pageContext.request.contextPath}/suppliers?action=edit&id=${supplier.id}"
                       class="btn btn-edit">编辑</a>
                    <a href="javascript:void(0);" onclick="confirmDelete(${supplier.id}, '${supplier.supplierName}')"
                       class="btn btn-delete">删除</a>
                </td>
            </tr>
        </c:forEach>
        <c:if test="${empty suppliers}">
            <tr class="empty-row"><td colspan="13" style="text-align: center; color: #777; padding: 20px;">暂无供应商数据</td></tr>
        </c:if>
        </tbody>
    </table>
</div>

<script>
    // 确认删除
    function confirmDelete(id, name) {
        if (confirm("确定要删除供应商【" + name + "】吗？此操作不可恢复！")) {
            var form = document.createElement("form");
            form.method = "post";
            form.action = "${pageContext.request.contextPath}/suppliers";

            var actionInput = document.createElement("input");
            actionInput.type = "hidden";
            actionInput.name = "action";
            actionInput.value = "delete";
            form.appendChild(actionInput);

            var idInput = document.createElement("input");
            idInput.type = "hidden";
            idInput.name = "id";
            idInput.value = id;
            form.appendChild(idInput);

            document.body.appendChild(form);
            form.submit();
        }
    }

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