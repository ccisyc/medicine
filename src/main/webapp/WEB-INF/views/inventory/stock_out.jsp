<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>药品出库 - 中药仓库管理系统</title>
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

        /* 表单样式 */
        .form-group { margin-bottom: 20px; }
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

        /* 按钮样式 */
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

        /* 筛选区域样式 */
        .filter-group { display: flex; gap: 12px; align-items: center; }
        #tagFilter { flex-grow: 1; }
        small { display: block; margin-top: 6px; color: #757575; font-size: 13px; }

        /* 提示框样式 */
        .alert {
            padding: 16px 20px;
            margin-bottom: 20px;
            border-radius: 10px;
            font-weight: 500;
            font-size: 14px;
            border: none;
        }
        .alert-success {
            background-color: #e8f5e9;
            color: #2e7d32;
            border-left: 4px solid #4caf50;
        }
        .alert-error {
            background-color: #ffebee;
            color: #c62828;
            border-left: 4px solid #ef5350;
        }

        @media (max-width: 768px) {
            .container { padding: 20px; margin: 0 15px; }
            .filter-group { flex-direction: column; gap: 10px; }
            .btn { width: 100%; }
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
    <a href="${pageContext.request.contextPath}/records" class="unified-btn">操作记录</a>
    <a href="${pageContext.request.contextPath}/suppliers" class="unified-btn">供应商管理</a>
</div>

<div class="container">
    <div class="page-title">
        <h1>药品出库管理</h1>
    </div>

    <c:if test="${not empty sessionScope.successMessage}">
        <div class="alert alert-success">${sessionScope.successMessage}</div>
        <c:remove var="successMessage" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
        <div class="alert alert-error">${sessionScope.errorMessage}</div>
        <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <form action="${pageContext.request.contextPath}/inventory/stock-out" method="post">
        <!-- 标签筛选区域 -->
        <div class="form-group">
            <label>特性标签筛选：</label>
            <div class="filter-group">
                <input type="text" id="tagFilter" placeholder="输入标签关键词（如：味苦、清热解毒）">
                <button type="button" class="btn" onclick="filterMedicinesByTag()">搜索标签</button>
                <button type="button" class="btn" onclick="clearFilter()">清空筛选</button>
            </div>
            <small>输入中药特性标签，快速筛选相同特性的药品</small>
        </div>

        <!-- 药品选择下拉框 -->
        <div class="form-group">
            <label for="medicineId">选择药品（筛选后仅显示匹配标签的药品）：</label>
            <select id="medicineId" name="medicineId" required>
                <option value="">-- 请选择药品或通过标签筛选 --</option>
                <c:forEach items="${medicineList}" var="medicine">
                    <option value="${medicine.id}" data-tags="${medicine.tags}">
                            ${medicine.name}（标签：${medicine.tags} | 库存：${medicine.inventoryQuantity}${medicine.unit}）
                    </option>
                </c:forEach>
            </select>
        </div>

        <!-- 数量输入框 -->
        <div class="form-group">
            <label for="quantity">出库数量：</label>
            <input type="number" id="quantity" name="quantity" min="1" required>
        </div>

        <!-- 确认按钮 -->
        <button type="submit" class="btn">确认出库</button>
    </form>
</div>

<script>
    // 存储原始药品选项
    let originalOptions = [];

    // 页面加载完成后保存原始选项
    document.addEventListener('DOMContentLoaded', function () {
        const select = document.getElementById('medicineId');
        for (let i = 1; i < select.options.length; i++) {
            originalOptions.push({
                value: select.options[i].value,
                text: select.options[i].text,
                tags: select.options[i].dataset.tags || ''
            });
        }
        // 创建动画效果
        createRain();
        createGrass();
        setInterval(() => {
            document.getElementById('grassContainer').innerHTML = '';
            createGrass();
        }, 10000);
    });

    // 根据标签筛选药品
    function filterMedicinesByTag() {
        const tagInput = document.getElementById('tagFilter').value.trim();
        const select = document.getElementById('medicineId');

        if (!tagInput) {
            clearFilter();
            return;
        }

        const keywords = tagInput.split(/[,\s，\s]+/).filter(keyword => keyword.trim() !== '');
        select.innerHTML = '<option value="">-- 请选择药品或通过标签筛选 --</option>';

        originalOptions.forEach(option => {
            const medicineTags = option.tags.toLowerCase();
            let isMatch = true;

            for (const keyword of keywords) {
                const trimmedKeyword = keyword.trim().toLowerCase();
                if (!medicineTags.includes(trimmedKeyword)) {
                    isMatch = false;
                    break;
                }
            }

            if (isMatch) {
                const newOption = document.createElement('option');
                newOption.value = option.value;
                newOption.text = option.text;
                newOption.dataset.tags = option.tags;
                select.appendChild(newOption);
            }
        });

        if (select.options.length === 1) {
            const noResultOption = document.createElement('option');
            noResultOption.value = "";
            noResultOption.disabled = true;
            noResultOption.textContent = "无匹配标签的药品";
            select.appendChild(noResultOption);
        }
    }

    // 清空筛选
    function clearFilter() {
        const select = document.getElementById('medicineId');
        document.getElementById('tagFilter').value = '';
        select.innerHTML = '<option value="">-- 请选择药品或通过标签筛选 --</option>';
        originalOptions.forEach(option => {
            const newOption = document.createElement('option');
            newOption.value = option.value;
            newOption.text = option.text;
            newOption.dataset.tags = option.tags;
            select.appendChild(newOption);
        });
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
</script>
</body>
</html>