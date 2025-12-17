<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>添加供应商 - 中药仓库管理系统</title>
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
            0% {
                transform: translateY(-100px) rotate(15deg);
                opacity: 0;
            }
            10% {
                opacity: 0.6;
            }
            90% {
                opacity: 0.6;
            }
            100% {
                transform: translateY(100vh) rotate(15deg);
                opacity: 0;
            }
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
            0% {
                transform: scaleY(0) rotate(0deg);
                opacity: 0;
            }
            50% {
                opacity: 0.8;
            }
            100% {
                transform: scaleY(1) rotate(var(--rotate, 0deg));
                opacity: 0.7;
            }
        }

        /* 漂浮的叶子 */
        .floating-leaves {
            position: fixed;
            font-size: 1.2rem;
            opacity: 0.3;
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

        /* 容器样式 */
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            padding: 30px;
            border-radius: 16px;
            box-shadow: 0 8px 24px rgba(76, 175, 80, 0.08);
            border: 1px solid #e8f5e9;
            position: relative;
            z-index: 10;
        }

        h2 {
            color: #2e7d32;
            border-bottom: 2px solid #c8e6c9;
            padding-bottom: 12px;
            margin-bottom: 25px;
            margin-top: 10px;
            font-size: 24px;
            font-weight: 600;
            position: relative;
        }

        h2::after {
            content: "";
            position: absolute;
            bottom: -2px;
            left: 0;
            width: 80px;
            height: 2px;
            background: #4caf50;
            border-radius: 1px;
        }

        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 10px;
            font-weight: 500;
            border-left: 4px solid;
        }

        .alert-error {
            background-color: #ffebee;
            color: #c62828;
            border-color: #ef5350;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #424242;
            font-size: 15px;
        }

        input, select, textarea {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #c8e6c9;
            border-radius: 10px;
            font-size: 15px;
            color: #333;
            background: #ffffff;
            transition: all 0.3s ease;
            outline: none;
        }

        input:focus, select:focus, textarea:focus {
            border-color: #4caf50;
            box-shadow: 0 0 0 3px rgba(76, 175, 80, 0.1);
        }

        textarea {
            height: 100px;
            resize: vertical;
        }

        /* 下拉框样式优化 */
        select {
            appearance: none;
            background: url("data:image/svg+xml;charset=utf-8,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%234caf50' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M6 9l6 6 6-6'/%3E%3C/svg%3E") no-repeat right 16px center;
            background-size: 16px;
            padding-right: 40px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        /* 统一按钮样式 */
        .btn {
            display: inline-block;
            padding: 12px 24px;
            background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);
            color: white;
            text-decoration: none;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-size: 15px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.2);
        }

        .btn:hover {
            background: linear-gradient(135deg, #43a047 0%, #27692b 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(76, 175, 80, 0.3);
        }

        .btn:active {
            transform: translateY(0);
            box-shadow: 0 2px 8px rgba(76, 175, 80, 0.2);
        }

        .btn-cancel {
            background: #9e9e9e;
            margin-left: 10px;
        }

        .btn-cancel:hover {
            background: #757575;
        }

        .form-row {
            display: flex;
            gap: 20px;
        }

        .form-row .form-group {
            flex: 1;
        }

        /* 响应式适配 */
        @media (max-width: 768px) {
            .container {
                padding: 20px;
                margin: 0 15px;
            }

            .form-row {
                flex-direction: column;
                gap: 15px;
            }

            h2 {
                font-size: 20px;
            }

            .btn {
                width: 100%;
                margin-bottom: 10px;
                margin-left: 0 !important;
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

<div class="container">
    <h2>添加新供应商</h2>

    <c:if test="${not empty sessionScope.errorMessage}">
        <div class="alert alert-error">${sessionScope.errorMessage}</div>
        <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <form action="${pageContext.request.contextPath}/suppliers" method="post">
        <input type="hidden" name="action" value="add">

        <div class="form-row">
            <div class="form-group">
                <label for="supplierCode">供应商编码 *</label>
                <input type="text" id="supplierCode" name="supplierCode" required
                       placeholder="请输入供应商编码">
            </div>
            <div class="form-group">
                <label for="supplierName">供应商名称 *</label>
                <input type="text" id="supplierName" name="supplierName" required
                       placeholder="请输入供应商名称">
            </div>
        </div>

        <div class="form-row">
            <div class="form-group">
                <label for="type">类型</label>
                <select id="type" name="type">
                    <option value="">请选择类型</option>
                    <option value="生产商">生产商</option>
                    <option value="经销商">经销商</option>
                    <option value="代理商">代理商</option>
                    <c:forEach var="type" items="${types}">
                        <option value="${type}">${type}</option>
                    </c:forEach>
                    <option value="其他">其他</option>
                </select>
            </div>
            <div class="form-group">
                <label for="status">状态 *</label>
                <select id="status" name="status" required>
                    <option value="1">正在合作</option>
                    <option value="0">停止合作</option>
                </select>
            </div>
        </div>

        <div class="form-row">
            <div class="form-group">
                <label for="contactPerson">联系人</label>
                <input type="text" id="contactPerson" name="contactPerson"
                       placeholder="请输入联系人姓名">
            </div>
            <div class="form-group">
                <label for="phone">联系电话</label>
                <input type="text" id="phone" name="phone"
                       placeholder="请输入联系电话">
            </div>
        </div>

        <div class="form-group">
            <label for="email">邮箱</label>
            <input type="email" id="email" name="email"
                   placeholder="请输入邮箱地址">
        </div>

        <div class="form-group">
            <label for="address">地址</label>
            <input type="text" id="address" name="address"
                   placeholder="请输入详细地址">
        </div>

        <div class="form-row">
            <div class="form-group">
                <label for="businessLicense">营业执照号</label>
                <input type="text" id="businessLicense" name="businessLicense"
                       placeholder="请输入营业执照号">
            </div>
            <div class="form-group">
                <label for="taxNumber">税务登记号</label>
                <input type="text" id="taxNumber" name="taxNumber"
                       placeholder="请输入税务登记号">
            </div>
        </div>

        <div class="form-group">
            <label for="bankAccount">银行账户</label>
            <input type="text" id="bankAccount" name="bankAccount"
                   placeholder="请输入银行账户信息">
        </div>

        <div class="form-group">
            <label for="paymentTerms">付款条件</label>
            <textarea id="paymentTerms" name="paymentTerms"
                      placeholder="请输入付款条件和条款..."></textarea>
        </div>

        <div style="margin-top: 30px;">
            <button type="submit" class="btn">添加供应商</button>
            <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-cancel">取消</a>
        </div>
    </form>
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

        // 每10秒重新创建小草，保持生机勃勃的效果
        setInterval(() => {
            const grassContainer = document.getElementById('grassContainer');
            grassContainer.innerHTML = '';
            createGrass();
        }, 10000);
    });
</script>
</body>
</html>