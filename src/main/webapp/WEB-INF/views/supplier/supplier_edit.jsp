<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <title>编辑供应商 - 中药仓库管理系统</title>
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

        .alert {
            padding: 16px 20px;
            margin-bottom: 25px;
            border-radius: 10px;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        }

        .alert-error {
            background: linear-gradient(135deg, #ffebee 0%, #ffcdd2 100%);
            color: #c62828;
            border-left: 5px solid #f44336;
        }

        .alert-success {
            background: linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%);
            color: #2e7d32;
            border-left: 5px solid #4caf50;
        }

        .form-container {
            background: linear-gradient(135deg, #ffffff 0%, #f9fdf9 100%);
            padding: 30px;
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(46, 125, 50, 0.1);
            border: 1px solid rgba(129, 199, 132, 0.2);
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #555;
            font-size: 15px;
        }

        input, select, textarea {
            width: 100%;
            padding: 12px 16px;
            box-sizing: border-box;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s ease;
            background: white;
        }

        input:focus, select:focus, textarea:focus {
            outline: none;
            border-color: var(--accent-color);
            box-shadow: 0 0 0 3px rgba(129, 199, 132, 0.2);
        }

        textarea {
            height: 100px;
            resize: vertical;
            line-height: 1.5;
        }

        .form-row {
            display: flex;
            gap: 20px;
        }

        .form-row .form-group {
            flex: 1;
        }

        .required label::after {
            content: " *";
            color: #f44336;
        }

        .btn-group {
            display: flex;
            gap: 15px;
            margin-top: 30px;
            flex-wrap: wrap;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 28px;
            text-decoration: none;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-size: 15px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .btn-submit {
            background: linear-gradient(135deg, var(--primary-light) 0%, var(--primary-color) 100%);
            color: white;
        }

        .btn-cancel {
            background: linear-gradient(135deg, #9e9e9e 0%, #757575 100%);
            color: white;
        }

        .btn-delete {
            background: linear-gradient(135deg, #f44336 0%, #d32f2f 100%);
            color: white;
        }

        .btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(0,0,0,0.15);
            opacity: 0.95;
        }

        /* 当前供应商信息 */
        .current-supplier {
            background: rgba(129, 199, 132, 0.1);
            padding: 15px 20px;
            border-radius: 10px;
            margin-bottom: 25px;
            border-left: 4px solid var(--primary-color);
        }

        .current-supplier h4 {
            color: var(--primary-color);
            margin-bottom: 10px;
            font-size: 1.1rem;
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
        <span class="icon">✏️</span>
        <h1>编辑供应商</h1>
    </div>

    <div class="current-supplier">
        <h4>📋 当前编辑：${supplier.supplierName} (${supplier.supplierCode})</h4>
        <div style="color: #666; font-size: 0.9rem;">
            状态：<span class="${supplier.status == 1 ? 'status-active' : 'status-inactive'}"
                       style="padding: 2px 8px; border-radius: 4px; color: white;">
            ${supplier.statusText}
        </span>
            | 类型：${supplier.type} | 联系人：${supplier.contactPerson}
        </div>
    </div>

    <c:if test="${not empty sessionScope.errorMessage}">
        <div class="alert alert-error">⚠️ ${sessionScope.errorMessage}</div>
        <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <c:if test="${not empty sessionScope.successMessage}">
        <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
        <c:remove var="successMessage" scope="session"/>
    </c:if>

    <div class="form-container">
        <form action="${pageContext.request.contextPath}/suppliers" method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="id" value="${supplier.id}">

            <div class="form-row">
                <div class="form-group required">
                    <label for="supplierCode">供应商编码</label>
                    <input type="text" id="supplierCode" name="supplierCode"
                           value="${supplier.supplierCode}" required
                           placeholder="请输入供应商编码">
                </div>
                <div class="form-group required">
                    <label for="supplierName">供应商名称</label>
                    <input type="text" id="supplierName" name="supplierName"
                           value="${supplier.supplierName}" required
                           placeholder="请输入供应商名称">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="type">供应商类型</label>
                    <select id="type" name="type">
                        <option value="">请选择类型</option>
                        <option value="生产商" ${supplier.type == '生产商' ? 'selected' : ''}>生产商</option>
                        <option value="经销商" ${supplier.type == '经销商' ? 'selected' : ''}>经销商</option>
                        <option value="代理商" ${supplier.type == '代理商' ? 'selected' : ''}>代理商</option>
                        <c:forEach var="type" items="${types}">
                            <option value="${type}" ${supplier.type == type ? 'selected' : ''}>${type}</option>
                        </c:forEach>
                        <option value="其他" ${supplier.type == '其他' ? 'selected' : ''}>其他</option>
                    </select>
                </div>
                <div class="form-group required">
                    <label for="status">合作状态</label>
                    <select id="status" name="status" required>
                        <option value="1" ${supplier.status == 1 ? 'selected' : ''}>✅ 正在合作</option>
                        <option value="0" ${supplier.status == 0 ? 'selected' : ''}>❌ 停止合作</option>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="contactPerson">联系人</label>
                    <input type="text" id="contactPerson" name="contactPerson"
                           value="${supplier.contactPerson}"
                           placeholder="请输入联系人姓名">
                </div>
                <div class="form-group">
                    <label for="phone">联系电话</label>
                    <input type="text" id="phone" name="phone"
                           value="${supplier.phone}"
                           placeholder="请输入联系电话">
                </div>
            </div>

            <div class="form-group">
                <label for="email">邮箱地址</label>
                <input type="email" id="email" name="email"
                       value="${supplier.email}"
                       placeholder="请输入邮箱地址">
            </div>

            <div class="form-group">
                <label for="address">联系地址</label>
                <input type="text" id="address" name="address"
                       value="${supplier.address}"
                       placeholder="请输入详细地址">
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="businessLicense">营业执照号</label>
                    <input type="text" id="businessLicense" name="businessLicense"
                           value="${supplier.businessLicense}"
                           placeholder="请输入营业执照号">
                </div>
                <div class="form-group">
                    <label for="taxNumber">税务登记号</label>
                    <input type="text" id="taxNumber" name="taxNumber"
                           value="${supplier.taxNumber}"
                           placeholder="请输入税务登记号">
                </div>
            </div>

            <div class="form-group">
                <label for="bankAccount">银行账户</label>
                <input type="text" id="bankAccount" name="bankAccount"
                       value="${supplier.bankAccount}"
                       placeholder="请输入银行账户信息">
            </div>

            <div class="form-group">
                <label for="paymentTerms">付款条件</label>
                <textarea id="paymentTerms" name="paymentTerms"
                          placeholder="请输入付款条件和条款">${supplier.paymentTerms}</textarea>
            </div>

            <div class="btn-group">
                <button type="submit" class="btn btn-submit">
                    💾 更新供应商信息
                </button>
                <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-cancel">
                    ↩️ 取消返回
                </a>
                <a href="javascript:void(0);" onclick="confirmDelete(${supplier.id}, '${supplier.supplierName}')"
                   class="btn btn-delete">
                    🗑️ 删除供应商
                </a>
            </div>
        </form>
    </div>
</div>

<script>
    // 确认删除
    function confirmDelete(id, name) {
        if (confirm("⚠️ 确定要删除供应商【" + name + "】吗？\n\n此操作将永久删除该供应商及其关联数据，不可恢复！")) {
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

    // 表单验证
    function validateForm() {
        const supplierCode = document.getElementById('supplierCode').value;
        const supplierName = document.getElementById('supplierName').value;

        if (!supplierCode.trim()) {
            alert('请输入供应商编码');
            return false;
        }

        if (!supplierName.trim()) {
            alert('请输入供应商名称');
            return false;
        }

        return true;
    }

    // 初始化效果
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();

        // 添加表单提交验证
        const form = document.querySelector('form');
        form.addEventListener('submit', function(e) {
            if (!validateForm()) {
                e.preventDefault();
            }
        });

        // 每10秒重新生成小草
        setInterval(() => {
            document.getElementById('grassContainer').innerHTML = '';
            createGrass();
        }, 10000);
    });
</script>
</body>
</html>