<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>药品预警系统</title>
    <style>
        .warning-box {
            border: 1px solid #ddd;
            padding: 15px;
            margin: 10px 0;
            border-radius: 5px;
        }
        .stock-warning {
            border-left: 4px solid #f0ad4e;
        }
        .expiry-warning {
            border-left: 4px solid #d9534f;
        }
        .search-form {
            margin: 20px 0;
            padding: 15px;
            background-color: #f5f5f5;
            border-radius: 5px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin: 10px 0;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: left;
        }
        th {
            background-color: #f2f2f2;
        }
    </style>
</head>
<body>
<h1>药品预警系统</h1>

<div class="search-form">
    <h3>药品信息查询</h3>
    <form action="${pageContext.request.contextPath}/warnings" method="get">
        <div>
            <label for="keyword">关键词：</label>
            <input type="text" id="keyword" name="keyword" value="${keyword}" placeholder="药品名称或标签">
        </div>
        <div>
            <label for="category">类别：</label>
            <select id="category" name="category">
                <option value="all" ${selectedCategory == 'all' ? 'selected' : ''}>所有类别</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat}" ${selectedCategory == cat ? 'selected' : ''}>${cat}</option>
                </c:forEach>
            </select>
        </div>
        <div>
            <button type="submit">查询</button>
        </div>
    </form>
</div>

<div class="warning-box stock-warning">
    <h2>库存预警（数量低于${threshold}）</h2>
    <c:if test="${empty lowStockMedicines}">
        <p>没有库存不足的药品</p>
    </c:if>
    <c:if test="${not empty lowStockMedicines}">
        <table>
            <tr>
                <th>ID</th>
                <th>名称</th>
                <th>类别</th>
                <th>规格</th>
                <th>单位</th>
                <th>单价</th>
                <th>当前库存</th>
                <th>供应商</th>
            </tr>
            <c:forEach var="med" items="${lowStockMedicines}">
                <tr>
                    <td>${med.id}</td>
                    <td>${med.name}</td>
                    <td>${med.category}</td>
                    <td>${med.specification}</td>
                    <td>${med.unit}</td>
                    <td>${med.price}</td>
                    <td style="color: #d9534f;">${med.inventoryQuantity}</td>
                    <td>${med.supplier}</td>
                </tr>
            </c:forEach>
        </table>
    </c:if>
    <p><a href="${pageContext.request.contextPath}/warnings?action=stock">查看全部库存预警</a></p>
</div>

<div class="warning-box expiry-warning">
    <h2>保质期预警（${days}天内过期）</h2>
    <c:if test="${empty expiryMedicines}">
        <p>没有即将过期的药品</p>
    </c:if>
    <c:if test="${not empty expiryMedicines}">
        <table>
            <tr>
                <th>ID</th>
                <th>名称</th>
                <th>类别</th>
                <th>规格</th>
                <th>生产日期</th>
                <th>有效期至</th>
                <th>当前库存</th>
                <th>供应商</th>
            </tr>
            <c:forEach var="med" items="${expiryMedicines}">
                <tr>
                    <td>${med.id}</td>
                    <td>${med.name}</td>
                    <td>${med.category}</td>
                    <td>${med.specification}</td>
                    <td>${med.productionDate}</td>
                    <td style="color: #d9534f;">${med.expiryDate}</td>
                    <td>${med.inventoryQuantity}</td>
                    <td>${med.supplier}</td>
                </tr>
            </c:forEach>
        </table>
    </c:if>
    <p><a href="${pageContext.request.contextPath}/warnings?action=expiry">查看全部保质期预警</a></p>
</div>
</body>
</html>
