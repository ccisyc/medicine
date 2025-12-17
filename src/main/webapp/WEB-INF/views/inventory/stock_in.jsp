<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>药品入库 - 中药仓库管理系统</title>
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

        /* 标签页容器 */
        .tab-container {
            margin: 20px 0 30px;
            display: flex;
            border-bottom: 1px solid #e0e0e0;
            padding-bottom: 0;
        }

        /* 标签按钮样式 */
        .tab-btn {
            padding: 12px 24px;
            background: transparent;
            border: none;
            cursor: pointer;
            font-size: 16px;
            font-weight: 500;
            color: #757575;
            border-radius: 8px 8px 0 0;
            margin-right: 4px;
            transition: all 0.3s ease;
            position: relative;
        }
        .tab-btn:hover { color: #4caf50; background-color: #f1f8e9; }
        .tab-btn.active {
            color: #2e7d32;
            background-color: #ffffff;
        }
        .tab-btn.active::after {
            content: "";
            position: absolute;
            bottom: -1px;
            left: 0;
            width: 100%;
            height: 3px;
            background: #4caf50;
            border-radius: 3px 3px 0 0;
        }

        /* 标签面板样式 */
        .tab-panel { display: none; padding: 5px 0; }
        .tab-panel.active { display: block; animation: fadeIn 0.4s ease; }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* 表单区块样式 */
        .form-section {
            margin: 20px 0;
            padding: 20px;
            background: #fafbf7;
            border-radius: 12px;
            border: 1px solid #e8f5e9;
        }

        /* 表单组样式 */
        .form-group { margin-bottom: 20px; }
        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #424242;
            font-size: 15px;
        }
        label span { color: #e53935; margin-left: 4px; }

        /* 输入框/下拉框/文本域通用样式 */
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
        input::placeholder, textarea::placeholder {
            color: #9e9e9e;
            font-size: 14px;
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

        /* 按钮通用样式 */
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

        /* 筛选区域样式 */
        .form-group > div { display: flex; gap: 12px; align-items: center; }
        #tagFilter { flex-grow: 1; }
        small { display: block; margin-top: 6px; color: #757575; font-size: 13px; }

        @media (max-width: 768px) {
            .container { padding: 20px; margin: 0 15px; }
            .form-group > div { flex-direction: column; gap: 10px !important; }
            .btn { width: 100%; margin-top: 5px; }
            .tab-btn { padding: 10px 16px; font-size: 14px; }
            h2 { font-size: 20px; }
        }

        /* 新增图片上传样式 */
        .image-upload-section {
            margin: 20px 0;
            padding: 20px;
            background: #f9f9f9;
            border-radius: 12px;
            border: 2px dashed #c8e6c9;
        }

        .image-preview {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            margin-top: 15px;
        }

        .image-preview-item {
            position: relative;
            width: 120px;
            height: 120px;
            border-radius: 8px;
            overflow: hidden;
            border: 2px solid #c8e6c9;
            background: white;
        }

        .image-preview-item img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .image-preview-item .remove-btn {
            position: absolute;
            top: 5px;
            right: 5px;
            background: rgba(255, 0, 0, 0.7);
            color: white;
            border: none;
            border-radius: 50%;
            width: 24px;
            height: 24px;
            cursor: pointer;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .upload-area {
            width: 120px;
            height: 120px;
            border: 2px dashed #4caf50;
            border-radius: 8px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            background: #f1f8e9;
            transition: all 0.3s ease;
        }

        .upload-area:hover {
            background: #e8f5e9;
            border-color: #2e7d32;
        }

        .upload-icon {
            font-size: 28px;
            color: #4caf50;
            margin-bottom: 8px;
        }

        .upload-text {
            font-size: 12px;
            color: #666;
            text-align: center;
        }

        #imageFile {
            display: none;
        }

        /* 新增：已有图片展示 */
        .existing-image {
            width: 120px;
            height: 120px;
            border-radius: 8px;
            overflow: hidden;
            border: 2px solid #81c784;
            background: white;
        }

        .existing-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .image-label {
            font-size: 12px;
            color: #666;
            margin-top: 5px;
            text-align: center;
        }

        /* 新增：图片上传模式样式 */
        .upload-mode-header {
            background: #e8f5e9;
            padding: 15px 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            border-left: 4px solid #4caf50;
        }

        .upload-mode-header h2 {
            color: #2e7d32;
            margin-bottom: 5px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .upload-mode-info {
            color: #666;
            font-size: 14px;
        }

        /* 隐藏不需要的表单元素 */
        .hide-in-upload-mode {
            display: none;
        }

        /* 简化表单样式 */
        .simple-upload-form {
            background: var(--surface);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
            border: 1px solid var(--border);
            border-top: 4px solid var(--accent-color);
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
    <a href="${pageContext.request.contextPath}/inventory/stock-out" class="unified-btn">出库管理</a>
    <a href="${pageContext.request.contextPath}/records" class="unified-btn">操作记录</a>
    <a href="${pageContext.request.contextPath}/suppliers" class="unified-btn">供应商管理</a>
</div>

<div class="container">
    <div class="page-title">
        <h1>药品入库管理</h1>
    </div>

    <c:if test="${not empty sessionScope.successMessage}">
        <div class="alert alert-success">${sessionScope.successMessage}</div>
        <c:remove var="successMessage" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
        <div class="alert alert-error">${sessionScope.errorMessage}</div>
        <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <!-- 标签页切换 -->
    <div class="tab-container">
        <button class="tab-btn active" onclick="switchTab('existing-tab')">已有药材入库</button>
        <button class="tab-btn" onclick="switchTab('new-tab')">新增药材并入库</button>
    </div>

    <!-- 已有药材入库面板 -->
    <div id="existing-tab" class="tab-panel active">
        <form action="${pageContext.request.contextPath}/inventory/stock-in" method="post" enctype="multipart/form-data" id="existingForm">
            <input type="hidden" name="type" value="existing">
            <input type="hidden" name="userId" value="${sessionScope.loginUser.id}">

            <!-- 多维度筛选区域 -->
            <div class="form-group">
                <label>精准筛选：</label>
                <div style="display: flex; gap: 12px; margin-bottom: 10px;">
                    <input type="text" id="nameFilter" placeholder="输入药材名称关键字（如：归、参）">
                    <select id="categoryFilter">
                        <option value="">全部类别</option>
                        <c:forEach items="${categoryList}" var="category">
                            <option value="${category}">${category}</option>
                        </c:forEach>
                    </select>
                </div>
                <div style="display: flex; gap: 12px; align-items: center;">
                    <input type="text" id="tagFilter" style="flex-grow: 1;" placeholder="输入标签关键词（如：味苦、清热解毒）">
                    <button type="button" class="btn" onclick="filterMedicines()">综合筛选</button>
                    <button type="button" class="btn" onclick="clearAllFilter()">清空筛选</button>
                </div>
                <small>支持：名称关键字模糊匹配、类别精准筛选、标签关键词匹配（多标签用逗号/空格分隔）</small>
            </div>

            <!-- 药品选择 -->
            <div class="form-group">
                <label for="medicineId">选择药品（筛选后仅显示匹配标签的药品）：</label>
                <select id="medicineId" name="medicineId" required onchange="loadMedicineImage(this.value)">
                    <option value="">-- 请选择药品或通过筛选条件查询 --</option>
                    <c:forEach items="${medicineList}" var="medicine">
                        <option value="${medicine.id}"
                                data-tags="${medicine.tags}"
                                data-category="${medicine.category}"
                                data-image="${medicine.imageFileName != null ? medicine.imageFileName : ''}">
                                ${medicine.name}（类别：${medicine.category} | 标签：${medicine.tags} | 库存：${medicine.inventoryQuantity}${medicine.unit}）
                        </option>
                    </c:forEach>
                </select>
            </div>

            <!-- 新增：图片上传区域 -->
            <div class="image-upload-section">
                <h3 style="margin-bottom: 15px; color: var(--primary-color);">药品图片</h3>

                <!-- 现有图片预览 -->
                <div id="existingImageContainer" style="margin-bottom: 20px; display: none;">
                    <p style="width: 100%; color: #666; font-size: 14px; margin-bottom: 10px;">当前图片：</p>
                    <div class="existing-image" id="currentImage"></div>
                </div>

                <!-- 新图片上传 -->
                <div class="image-preview" id="imagePreview">
                    <div class="upload-area" onclick="document.getElementById('imageFile').click()">
                        <div class="upload-icon">📷</div>
                        <div class="upload-text">点击上传<br>新药品图片</div>
                    </div>
                </div>

                <input type="file" id="imageFile" name="imageFile" accept="image/*" onchange="previewImage(event)" style="display: none;">
                <input type="hidden" id="existingImageFileName" name="existingImageFileName">
                <small style="display: block; margin-top: 10px; color: #757575;">
                    支持 JPG、PNG 格式，最大 5MB。上传新图片将替换原有图片。
                </small>
            </div>

            <!-- 入库数量 -->
            <div class="form-group">
                <label for="quantity">入库数量：</label>
                <input type="number" id="quantity" name="quantity" min="1" required>
            </div>

            <!-- 入库备注 -->
            <div class="form-group">
                <label for="notes">入库备注：</label>
                <textarea id="notes" name="notes" rows="3" placeholder="如：产地、批次、验收情况等"></textarea>
            </div>

            <button type="submit" class="btn" id="submitBtn">确认入库</button>
        </form>
    </div>

    <!-- 新增药材并入库面板 -->
    <div id="new-tab" class="tab-panel">
        <form action="${pageContext.request.contextPath}/inventory/stock-in" method="post" onsubmit="return validateNewMedicineForm()">
            <input type="hidden" name="type" value="new">
            <input type="hidden" name="userId" value="${sessionScope.loginUser.id}">

            <!-- 药材基础信息 -->
            <div class="form-section">
                <h3>药材基础信息</h3>
                <div class="form-group">
                    <label for="newName">药品名称 <span>*</span>：</label>
                    <input type="text" id="newName" name="newName" required placeholder="如：当归">
                </div>
                <div class="form-group">
                    <label for="newCategory">药品类别 <span>*</span>：</label>
                    <input type="text" id="newCategory" name="newCategory" required placeholder="如：中药/根茎类">
                </div>
                <div class="form-group">
                    <label for="newSpecification">药品规格 <span>*</span>：</label>
                    <input type="text" id="newSpecification" name="newSpecification" required placeholder="如：500g/袋">
                </div>
                <div class="form-group">
                    <label for="newUnit">药品单位 <span>*</span>：</label>
                    <input type="text" id="newUnit" name="newUnit" required placeholder="如：g/袋/kg">
                </div>
                <div class="form-group">
                    <label for="newPrice">单价（元） <span>*</span>：</label>
                    <input type="number" id="newPrice" name="newPrice" min="0.01" step="0.01" required placeholder="如：25.50">
                </div>
                <div class="form-group">
                    <label for="newProductionDate">生产日期 <span>*</span>：</label>
                    <input type="date" id="newProductionDate" name="newProductionDate" required>
                </div>
                <div class="form-group">
                    <label for="newExpiryDate">有效期至 <span>*</span>：</label>
                    <input type="date" id="newExpiryDate" name="newExpiryDate" required>
                </div>
                <div class="form-group">
                    <label for="newSupplier">供应商：</label>
                    <input type="text" id="newSupplier" name="newSupplier" placeholder="如：XX药材公司">
                </div>
                <div class="form-group">
                    <label for="newTags">特性标签：</label>
                    <input type="text" id="newTags" name="newTags" placeholder="多个用逗号分隔，如：味苦,性温,补血活血">
                </div>
            </div>

            <!-- 新增：图片上传区域 -->
            <div class="image-upload-section">
                <h3 style="margin-bottom: 15px; color: var(--primary-color);">药品图片</h3>

                <div class="image-preview" id="newImagePreview">
                    <div class="upload-area" onclick="document.getElementById('newImageFile').click()">
                        <div class="upload-icon">📷</div>
                        <div class="upload-text">点击上传<br>药品图片</div>
                    </div>
                </div>

                <input type="file" id="newImageFile" name="newImageFile" accept="image/*" onchange="previewNewImage(event)" style="display: none;">
                <small style="display: block; margin-top: 10px; color: #757575;">
                    支持 JPG、PNG 格式，最大 5MB。建议上传清晰的药材图片。
                </small>
            </div>

            <!-- 入库信息 -->
            <div class="form-section">
                <h3>入库信息</h3>
                <div class="form-group">
                    <label for="newQuantity">入库数量 <span>*</span>：</label>
                    <input type="number" id="newQuantity" name="newQuantity" min="1" required placeholder="如：10">
                </div>
                <div class="form-group">
                    <label for="newLocation">存放位置：</label>
                    <input type="text" id="newLocation" name="newLocation" placeholder="如：A区货架1层">
                </div>
                <div class="form-group">
                    <label for="newNotes">入库备注：</label>
                    <textarea id="newNotes" name="newNotes" rows="3" placeholder="如：首次入库、产地云南等"></textarea>
                </div>
            </div>

            <button type="submit" class="btn">新增并入库</button>
        </form>
    </div>
</div>

<script>
    // 全局保存原始药品选项
    let originalMedicineOptions = [];
    let currentImage = null;
    let newImage = null;

    // 标签页切换
    function switchTab(tabId) {
        document.querySelectorAll('.tab-panel').forEach(panel => panel.classList.remove('active'));
        document.querySelectorAll('.tab-btn').forEach(btn => btn.classList.remove('active'));
        document.getElementById(tabId).classList.add('active');
        event.target.classList.add('active');
    }

    // 新增药材表单校验
    function validateNewMedicineForm() {
        const prodDate = new Date(document.getElementById('newProductionDate').value);
        const expiryDate = new Date(document.getElementById('newExpiryDate').value);
        if (expiryDate <= prodDate) {
            alert('有效期至必须晚于生产日期！');
            return false;
        }
        return true;
    }

    // 初始化页面加载
    document.addEventListener('DOMContentLoaded', function () {
        // 1. 保存原始药品选项
        initMedicineOptions();
        // 2. 绑定回车筛选事件
        bindFilterEvents();
        // 3. 创建动画效果
        createRain();
        createGrass();
        setInterval(() => {
            document.getElementById('grassContainer').innerHTML = '';
            createGrass();
        }, 10000);
    });

    // 初始化药品选项数据
    function initMedicineOptions() {
        const select = document.getElementById('medicineId');
        originalMedicineOptions = [];
        for (let i = 1; i < select.options.length; i++) {
            originalMedicineOptions.push({
                value: select.options[i].value,
                text: select.options[i].text,
                tags: select.options[i].dataset.tags || '',
                name: select.options[i].text.split('（')[0] || '',
                category: select.options[i].dataset.category || '',
                image: select.options[i].dataset.image || ''
            });
        }
    }

    // 绑定筛选回车事件
    function bindFilterEvents() {
        const nameFilter = document.getElementById('nameFilter');
        const tagFilter = document.getElementById('tagFilter');
        if (nameFilter) {
            nameFilter.addEventListener('keydown', function(e) {
                if (e.key === 'Enter') filterMedicines();
            });
        }
        if (tagFilter) {
            tagFilter.addEventListener('keydown', function(e) {
                if (e.key === 'Enter') filterMedicines();
            });
        }
    }

    // 核心：综合筛选（名称+类别+标签）
    function filterMedicines() {
        const nameKeyword = document.getElementById('nameFilter').value.trim().toLowerCase();
        const categoryValue = document.getElementById('categoryFilter').value.trim();
        const tagKeyword = document.getElementById('tagFilter').value.trim().toLowerCase();

        const select = document.getElementById('medicineId');
        select.innerHTML = '<option value="">-- 请选择药品（筛选结果）--</option>';

        // 多条件筛选逻辑
        const filteredOptions = originalMedicineOptions.filter(option => {
            const nameMatch = !nameKeyword || option.name.toLowerCase().includes(nameKeyword);
            const categoryMatch = !categoryValue || option.category === categoryValue;
            const medicineTags = option.tags.toLowerCase();
            let tagMatch = true;
            if (tagKeyword) {
                const tagList = tagKeyword.split(/[,\s，\s]+/).filter(k => k.trim());
                tagMatch = tagList.every(tag => medicineTags.includes(tag.trim()));
            }
            return nameMatch && categoryMatch && tagMatch;
        });

        // 渲染筛选结果
        if (filteredOptions.length > 0) {
            filteredOptions.forEach(option => {
                const newOption = document.createElement('option');
                newOption.value = option.value;
                newOption.text = option.text;
                newOption.dataset.tags = option.tags;
                newOption.dataset.category = option.category;
                newOption.dataset.image = option.image;
                select.appendChild(newOption);
            });
        } else {
            const noResultOption = document.createElement('option');
            noResultOption.value = "";
            noResultOption.disabled = true;
            noResultOption.textContent = "无匹配的药品，请调整筛选条件";
            select.appendChild(noResultOption);
        }
    }

    // 清空所有筛选条件
    function clearAllFilter() {
        document.getElementById('nameFilter').value = '';
        document.getElementById('categoryFilter').value = '';
        document.getElementById('tagFilter').value = '';

        const select = document.getElementById('medicineId');
        select.innerHTML = '<option value="">-- 请选择药品或通过筛选条件查询 --</option>';
        originalMedicineOptions.forEach(option => {
            const newOption = document.createElement('option');
            newOption.value = option.value;
            newOption.text = option.text;
            newOption.dataset.tags = option.tags;
            newOption.dataset.category = option.category;
            newOption.dataset.image = option.image;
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

    // 加载已有药品的图片
    function loadMedicineImage(medicineId) {
        const select = document.getElementById('medicineId');
        const selectedOption = select.options[select.selectedIndex];
        const imageFileName = selectedOption.dataset.image;
        const container = document.getElementById('existingImageContainer');
        const currentImageDiv = document.getElementById('currentImage');

        console.log("加载药品图片，文件名:", imageFileName);

        if (imageFileName && imageFileName !== 'null' && imageFileName.trim() !== '') {
            container.style.display = 'block';
            // 修复图片路径
            currentImageDiv.innerHTML = `
                <img src="${pageContext.request.contextPath}/medicine_images/${imageFileName}"
                     alt="药品图片"
                     onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/images/default-medicine.png'; this.alt='默认药品图片'">
                <div class="image-label">当前图片</div>
            `;
            document.getElementById('existingImageFileName').value = imageFileName;
        } else {
            container.style.display = 'none';
            document.getElementById('existingImageFileName').value = '';
        }
    }

    // 预览图片（已有药材）
    function previewImage(event) {
        const file = event.target.files[0];
        if (!file) return;

        if (!file.type.match('image.*')) {
            alert('请选择图片文件！');
            return;
        }

        if (file.size > 5 * 1024 * 1024) {
            alert('图片大小不能超过5MB！');
            return;
        }

        const reader = new FileReader();
        reader.onload = function(e) {
            currentImage = {
                data: e.target.result,
                fileName: file.name,
                type: file.type,
                file: file
            };

            // 创建图片预览
            const previewItem = document.createElement('div');
            previewItem.className = 'image-preview-item';
            previewItem.innerHTML = `
                <img src="${currentImage.data}" alt="预览">
                <button type="button" class="remove-btn" onclick="removeImage()">×</button>
            `;

            const previewContainer = document.getElementById('imagePreview');
            previewContainer.innerHTML = '';
            previewContainer.appendChild(previewItem);

            // 隐藏原有图片
            document.getElementById('existingImageContainer').style.display = 'none';
        };

        reader.readAsDataURL(file);
    }

    // 预览新药材图片
    function previewNewImage(event) {
        const file = event.target.files[0];
        if (!file) return;

        if (!file.type.match('image.*')) {
            alert('请选择图片文件！');
            return;
        }

        if (file.size > 5 * 1024 * 1024) {
            alert('图片大小不能超过5MB！');
            return;
        }

        const reader = new FileReader();
        reader.onload = function(e) {
            newImage = {
                data: e.target.result,
                fileName: file.name,
                type: file.type,
                file: file
            };

            // 创建图片预览
            const previewItem = document.createElement('div');
            previewItem.className = 'image-preview-item';
            previewItem.innerHTML = `
                <img src="${newImage.data}" alt="预览">
                <button type="button" class="remove-btn" onclick="removeNewImage()">×</button>
            `;

            const previewContainer = document.getElementById('newImagePreview');
            previewContainer.innerHTML = '';
            previewContainer.appendChild(previewItem);
        };

        reader.readAsDataURL(file);
    }

    // 移除图片
    function removeImage() {
        currentImage = null;
        const previewContainer = document.getElementById('imagePreview');
        previewContainer.innerHTML = `
            <div class="upload-area" onclick="document.getElementById('imageFile').click()">
                <div class="upload-icon">📷</div>
                <div class="upload-text">点击上传<br>新药品图片</div>
            </div>
        `;

        // 显示原有图片
        const medicineId = document.getElementById('medicineId').value;
        if (medicineId) {
            loadMedicineImage(medicineId);
        }

        // 重置文件输入
        document.getElementById('imageFile').value = '';
    }

    // 移除新药材图片
    function removeNewImage() {
        newImage = null;
        const previewContainer = document.getElementById('newImagePreview');
        previewContainer.innerHTML = `
            <div class="upload-area" onclick="document.getElementById('newImageFile').click()">
                <div class="upload-icon">📷</div>
                <div class="upload-text">点击上传<br>药品图片</div>
            </div>
        `;

        // 重置文件输入
        document.getElementById('newImageFile').value = '';
    }

    // 页面加载完成后的初始化
    document.addEventListener('DOMContentLoaded', function() {
        // 设置拖拽上传
        setupDragAndDrop();

        // 初始化药品筛选
        initMedicineOptions();

        // 检查是否是图片上传模式
        const urlParams = new URLSearchParams(window.location.search);
        const medicineId = urlParams.get('medicineId');
        if (medicineId) {
            // 切换到已有药材标签页
            switchTab('existing-tab');
            // 选中对应的药品
            setTimeout(() => {
                const select = document.getElementById('medicineId');
                for (let i = 0; i < select.options.length; i++) {
                    if (select.options[i].value === medicineId) {
                        select.selectedIndex = i;
                        loadMedicineImage(medicineId);
                        break;
                    }
                }
            }, 100);
        }
    });

    // 设置拖拽上传
    function setupDragAndDrop() {
        const uploadAreas = document.querySelectorAll('.upload-area');

        uploadAreas.forEach(area => {
            area.addEventListener('dragover', function(e) {
                e.preventDefault();
                e.stopPropagation();
                this.style.background = '#e8f5e9';
                this.style.borderColor = '#2e7d32';
            });

            area.addEventListener('dragleave', function(e) {
                e.preventDefault();
                e.stopPropagation();
                this.style.background = '#f1f8e9';
                this.style.borderColor = '#4caf50';
            });

            area.addEventListener('drop', function(e) {
                e.preventDefault();
                e.stopPropagation();
                this.style.background = '#f1f8e9';
                this.style.borderColor = '#4caf50';

                const files = e.dataTransfer.files;
                if (files.length > 0) {
                    // 获取对应的input
                    let input;
                    if (this.closest('#existing-tab')) {
                        input = document.getElementById('imageFile');
                    } else {
                        input = document.getElementById('newImageFile');
                    }

                    // 模拟选择文件
                    const dataTransfer = new DataTransfer();
                    dataTransfer.items.add(files[0]);
                    input.files = dataTransfer.files;

                    // 触发change事件
                    const event = new Event('change', { bubbles: true });
                    input.dispatchEvent(event);
                }
            });
        });
    }

    // 表单提交前的验证
    function validateForm() {
        const existingForm = document.getElementById('existingForm');
        if (existingForm) {
            existingForm.addEventListener('submit', function(e) {
                const medicineId = document.getElementById('medicineId').value;
                if (!medicineId) {
                    alert('请选择药品！');
                    e.preventDefault();
                    return false;
                }

                const quantity = document.getElementById('quantity').value;
                if (!quantity || quantity <= 0) {
                    alert('请输入有效的入库数量！');
                    e.preventDefault();
                    return false;
                }

                // 如果有图片，确保表单是multipart格式
                if (currentImage) {
                    // 确保表单设置了正确的编码类型
                    if (!this.getAttribute('enctype')) {
                        this.setAttribute('enctype', 'multipart/form-data');
                    }
                }
                return true;
            });
        }

        const newForm = document.querySelector('#new-tab form');
        if (newForm) {
            newForm.addEventListener('submit', function(e) {
                // 验证新药材表单
                if (!validateNewMedicineForm()) {
                    e.preventDefault();
                    return false;
                }

                // 如果有图片，确保表单是multipart格式
                if (newImage) {
                    // 确保表单设置了正确的编码类型
                    if (!this.getAttribute('enctype')) {
                        this.setAttribute('enctype', 'multipart/form-data');
                    }
                }
                return true;
            });
        }
    }

    // 调用表单验证初始化
    validateForm();
</script>
</body>
</html>