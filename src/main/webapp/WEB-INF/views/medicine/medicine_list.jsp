<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>中药管理 - 中药仓库管理系统</title>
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

        /* 搜索表单 */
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
            background: #f1f8e9;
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
        .search-form button:hover { background: var(--primary-dark); }

        /* 表格 */
        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin: 1rem 0;
            background: var(--surface);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(76, 175, 80, 0.05);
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
        .data-table tr:hover { background: #f1f8e9; }
        .empty-row td {
            text-align: center;
            color: #757575;
            padding: 40px 0;
            font-size: 15px;
        }

        /* 药品名称链接样式 */
        .medicine-name-link {
            color: #1b5e20;
            text-decoration: none;
            font-weight: 500;
            transition: all 0.2s ease;
            padding: 4px 8px;
            border-radius: 4px;
            display: inline-block;
        }

        .medicine-name-link:hover {
            color: #4caf50;
            background-color: rgba(76, 175, 80, 0.1);
            text-decoration: underline;
            transform: translateY(-1px);
        }

        .medicine-name-link:active {
            color: #2e7d32;
            transform: translateY(0);
        }

        /* 分页 */
        .pagination {
            margin: 30px 0;
            text-align: center;
        }
        .pagination-btn {
            display: inline-block;
            padding: 8px 16px;
            margin: 0 4px;
            background: #e8f5e9;
            color: #2e7d32;
            border: 1px solid #c8e6c9;
            border-radius: 8px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
        }
        .pagination-btn:hover {
            background: #4caf50;
            color: white;
            border-color: #4caf50;
            transform: translateY(-2px);
        }
        .pagination-btn.active {
            background: #2e7d32;
            color: white;
            border-color: #2e7d32;
        }
        .pagination-btn.disabled {
            background: #f1f8e9;
            color: #9e9e9e;
            border-color: #e8f5e9;
            cursor: not-allowed;
            transform: none;
        }
        .pagination-info {
            margin-bottom: 10px;
            color: #757575;
            font-size: 14px;
        }

        /* 导出部分样式 */
        .export-section {
            margin-bottom: 20px;
        }

        .export-btn {
            background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 8px;
            border: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.15);
            display: inline-flex;
            align-items: center;
            gap: 5px;
            cursor: pointer;
            margin-right: 10px;
        }

        .export-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(76, 175, 80, 0.25);
            text-decoration: none;
            color: white;
        }

        .export-btn.orange {
            background: linear-gradient(135deg, #ff9800 0%, #f57c00 100%);
            box-shadow: 0 4px 12px rgba(255, 152, 0, 0.15);
        }

        .export-btn.orange:hover {
            box-shadow: 0 6px 16px rgba(255, 152, 0, 0.25);
        }

        .export-info {
            margin-top: 10px;
            padding: 8px 12px;
            background: #f1f8e9;
            border-radius: 6px;
            border-left: 4px solid #4caf50;
            font-size: 13px;
            color: #666;
        }

        /* 批量操作工具栏 */
        .batch-toolbar {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 15px;
            padding: 12px 15px;
            background: #fff8e1;
            border-radius: 10px;
            border: 1px solid #ffd54f;
        }

        .batch-info {
            color: #ff6f00;
            font-weight: 500;
        }

        .batch-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        /* 复选框样式 */
        .select-all-checkbox {
            margin-right: 8px;
            cursor: pointer;
            transform: scale(1.2);
        }

        .item-checkbox {
            cursor: pointer;
            transform: scale(1.1);
        }

        /* 弹出窗口样式 */
        .modal-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }

        .modal-content {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
            width: 90%;
            max-width: 500px;
        }

        .modal-title {
            font-size: 18px;
            color: #1b5e20;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 25px;
        }

        .modal-btn {
            padding: 8px 20px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .modal-btn.primary {
            background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);
            color: white;
        }

        .modal-btn.secondary {
            background: #f5f5f5;
            color: #666;
        }

        .modal-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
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
    <a href="${pageContext.request.contextPath}/inventory/stock-in" class="unified-btn">入库管理</a>
    <a href="${pageContext.request.contextPath}/inventory/stock-out" class="unified-btn">出库管理</a>
    <a href="${pageContext.request.contextPath}/records" class="unified-btn">操作记录</a>
    <a href="${pageContext.request.contextPath}/suppliers" class="unified-btn">供应商管理</a>
</div>

<div class="container">
    <div class="page-title">
        <span class="icon">🌿</span>
        <h1>中药管理</h1>
    </div>

    <!-- 搜索表单 -->
    <div class="search-form">
        <h3>药品信息查询</h3>
        <form method="get" action="${pageContext.request.contextPath}/medicines" id="searchForm">
            <div class="form-row">
                <label for="keyword">关键词：</label>
                <input type="text" id="keyword" name="keyword" value="${keyword != null ? keyword : ''}" placeholder="药材名称">
                <label for="category">类别：</label>
                <select id="category" name="category">
                    <option value="all" ${selectedCategory == null || selectedCategory == 'all' ? 'selected' : ''}>全部类别</option>
                    <c:forEach var="cate" items="${categories}">
                        <option value="${cate}" ${selectedCategory == cate ? 'selected' : ''}>${cate}</option>
                    </c:forEach>
                </select>
                <button type="submit">查询</button>
            </div>
            <!-- 隐藏字段，用于保存选择的ID -->
            <input type="hidden" name="selectedIds" id="selectedIdsInput" value="">
        </form>
    </div>

    <!-- 批量操作工具栏 - 只保留导出选中项按钮 -->
    <div class="batch-toolbar" id="batchToolbar" style="display: none;">
        <div class="batch-info">
            已选择 <span id="selectedCount">0</span> 个药材
        </div>
        <div class="batch-actions">
            <button onclick="showExportModal()" class="unified-btn" style="background: linear-gradient(135deg, #ff9800 0%, #f57c00 100%);">
                导出选中项
            </button>
        </div>
    </div>

    <!-- 导出功能区域 -->
    <div class="export-section">
        <div class="search-form" style="margin-top: 10px; background: #fff8e1; border-color: #ffd54f;">
            <h3>数据导出</h3>
            <div style="display: flex; flex-wrap: wrap; gap: 10px; align-items: center;">
                <!-- 导出全部数据 -->
                <a href="${pageContext.request.contextPath}/medicines?action=export&exportType=all"
                   class="unified-btn"
                   style="background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%);">
                    导出全部数据
                </a>

                <!-- 导出筛选结果 -->
                <c:if test="${not empty keyword or (not empty selectedCategory and selectedCategory != 'all')}">
                    <a href="${pageContext.request.contextPath}/medicines?action=export&exportType=filtered&keyword=${keyword}&searchType=${searchType}&category=${selectedCategory}"
                       class="unified-btn"
                       style="background: linear-gradient(135deg, #ff9800 0%, #f57c00 100%);">
                        导出筛选结果
                    </a>
                    <span style="color: #ff6f00; font-size: 14px;">
                        （当前筛选结果：${totalMedicines} 条记录）
                    </span>
                </c:if>

            </div>
        </div>
    </div>

    <!-- 药品表格 -->
    <table class="data-table">
        <thead>
        <tr>
            <th style="width: 40px;">
                <input type="checkbox" class="select-all-checkbox" id="selectAll" onclick="toggleSelectAll(this)">
            </th>
            <th>ID</th>
            <th>药材名称</th>
            <th>类别</th>
            <th>规格</th>
            <th>单位</th>
            <th>单价</th>
            <th>当前库存</th>
            <th>供应商</th>
            <th>特性标签</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="medicine" items="${medicineList}" varStatus="status">
            <tr>
                <td>
                    <input type="checkbox" class="item-checkbox"
                           value="${medicine.id}"
                           data-name="${medicine.name}"
                           onchange="updateSelection()">
                </td>
                <td>${medicine.id}</td>
                <td>
                    <!-- 修改这里：将药品名称改为可点击的链接 -->
                    <a href="${pageContext.request.contextPath}/medicine/detail?id=${medicine.id}"
                       class="medicine-name-link"
                       title="点击查看${medicine.name}的详细信息">
                            ${medicine.name}
                    </a>
                </td>
                <td>${medicine.category}</td>
                <td>${medicine.specification}</td>
                <td>${medicine.unit}</td>
                <td>${medicine.price}</td>
                <td>${medicine.inventoryQuantity}</td>
                <td>${medicine.supplier}</td>
                <td>${medicine.tags}</td>
            </tr>
        </c:forEach>
        <c:if test="${empty medicineList}">
            <tr class="empty-row">
                <td colspan="10">暂无符合条件的中药材数据</td>
            </tr>
        </c:if>
        </tbody>
    </table>

    <!-- 分页控件 -->
    <div class="pagination">
        <div class="pagination-info">共 ${totalMedicines} 条记录，当前第 ${currentPage}/${totalPages} 页</div>
        <a href="#" onclick="goToPage(${currentPage - 1})"
           class="pagination-btn <c:if test="${currentPage == 1}">disabled</c:if>">上一页</a>
        <c:if test="${currentPage > 1}">
            <a href="#" onclick="goToPage(${currentPage - 1})" class="pagination-btn">${currentPage - 1}</a>
        </c:if>
        <a href="#" onclick="goToPage(${currentPage})" class="pagination-btn active">${currentPage}</a>
        <c:if test="${currentPage < totalPages}">
            <a href="#" onclick="goToPage(${currentPage + 1})" class="pagination-btn">${currentPage + 1}</a>
        </c:if>
        <a href="#" onclick="goToPage(${currentPage + 1})"
           class="pagination-btn <c:if test="${currentPage == totalPages}">disabled</c:if>">下一页</a>
    </div>
</div>

<!-- 导出确认模态框 -->
<div class="modal-overlay" id="exportModal">
    <div class="modal-content">
        <div class="modal-title">
            <span>导出选中药材</span>
        </div>
        <div style="margin-bottom: 20px;">
            <p>确认要导出选中的 <span id="modalSelectedCount" style="font-weight: bold; color: #ff9800;">0</span> 个药材吗？</p>
            <!-- 删除了显示选中药材名称的行 -->
        </div>
        <div class="modal-actions">
            <button class="modal-btn secondary" onclick="closeExportModal()">取消</button>
            <button class="modal-btn primary" onclick="exportSelectedItems()">确认导出</button>
        </div>
    </div>
</div>

<script>
    // 不再使用任何本地存储，只在内存中保持选择
    // 初始化选中的药材 - 只在当前页面生命周期中保持
    let selectedItems = new Map();

    // 从URL参数加载已选择的药材（仅用于分页传递）
    function loadSelectedItemsFromURL() {
        try {
            const preselectedIds = '${preselectedIds}';
            if (preselectedIds && preselectedIds.trim() !== '') {
                const idArray = preselectedIds.split(',');
                idArray.forEach(id => {
                    if (id.trim()) {
                        const checkbox = document.querySelector(`.item-checkbox[value="${id.trim()}"]`);
                        if (checkbox) {
                            checkbox.checked = true;
                            const name = checkbox.dataset.name;
                            selectedItems.set(id.trim(), name);
                        }
                    }
                });
                console.log('从URL参数恢复了', idArray.length, '个选择');
            }
        } catch (e) {
            console.error('加载选择数据失败:', e);
            selectedItems.clear();
        }
    }

    // 页面加载时初始化
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();

        // 清空所有存储的选择数据
        localStorage.removeItem('medicine_selected_items');
        sessionStorage.removeItem('medicine_selected_items');

        // 只从URL参数加载（分页时传递）
        loadSelectedItemsFromURL();

        // 初始化分页链接
        initPaginationLinks();
    });

    // 更新选择状态
    function updateSelection() {
        const checkboxes = document.querySelectorAll('.item-checkbox:checked');
        const currentPageItems = document.querySelectorAll('.item-checkbox');

        // 更新当前页的选择到selectedItems
        currentPageItems.forEach(checkbox => {
            const id = checkbox.value;
            const name = checkbox.dataset.name;

            if (checkbox.checked && !selectedItems.has(id)) {
                selectedItems.set(id, name);
            } else if (!checkbox.checked && selectedItems.has(id)) {
                selectedItems.delete(id);
            }
        });

        const selectedCount = selectedItems.size;

        // 更新选中数量显示
        document.getElementById('selectedCount').textContent = selectedCount;

        // 更新工具栏显示
        const toolbar = document.getElementById('batchToolbar');

        if (selectedCount > 0) {
            toolbar.style.display = 'flex';
            // 只更新数量
            document.getElementById('modalSelectedCount').textContent = selectedCount;
        } else {
            toolbar.style.display = 'none';
        }

        // 更新全选复选框状态（仅针对当前页）
        const currentPageSelected = checkboxes.length;
        const totalCurrentPageItems = currentPageItems.length;
        const selectAllCheckbox = document.getElementById('selectAll');
        selectAllCheckbox.checked = currentPageSelected > 0 && currentPageSelected === totalCurrentPageItems;
        selectAllCheckbox.indeterminate = currentPageSelected > 0 && currentPageSelected < totalCurrentPageItems;
    }

    // 全选/取消全选当前页
    function toggleSelectAll(checkbox) {
        const checkboxes = document.querySelectorAll('.item-checkbox');
        checkboxes.forEach(item => {
            item.checked = checkbox.checked;
            const id = item.value;
            const name = item.dataset.name;

            if (checkbox.checked) {
                selectedItems.set(id, name);
            } else {
                selectedItems.delete(id);
            }
        });
        updateSelection();
    }

    // 显示导出模态框
    function showExportModal() {
        const modal = document.getElementById('exportModal');
        modal.style.display = 'flex';
    }

    // 关闭导出模态框
    function closeExportModal() {
        const modal = document.getElementById('exportModal');
        modal.style.display = 'none';
    }

    // 导出选中的药材
    function exportSelectedItems() {
        if (selectedItems.size === 0) {
            alert('请先选择要导出的药材！');
            return;
        }

        // 获取选中的ID数组
        const selectedIds = Array.from(selectedItems.keys());

        // 构建导出URL
        let exportUrl = '${pageContext.request.contextPath}/medicines?action=export&exportType=selected';

        // 添加选中的ID
        exportUrl += '&selectedIds=' + selectedIds.join(',');

        // 添加当前搜索条件（如果有）
        const keyword = '${keyword}';
        const category = '${selectedCategory}';
        const searchType = '${searchType}';

        if (keyword) {
            exportUrl += '&keyword=' + encodeURIComponent(keyword);
        }
        if (category && category !== 'all') {
            exportUrl += '&category=' + encodeURIComponent(category);
        }
        if (searchType) {
            exportUrl += '&searchType=' + encodeURIComponent(searchType);
        }

        console.log('导出URL:', exportUrl);

        // 导出后立即清空选择
        selectedItems.clear();
        const checkboxes = document.querySelectorAll('.item-checkbox');
        checkboxes.forEach(item => {
            item.checked = false;
        });
        document.getElementById('selectAll').checked = false;
        updateSelection();

        // 在新窗口打开导出链接
        window.open(exportUrl, '_blank');

        // 关闭模态框
        closeExportModal();
    }

    // 跳转到指定页码（带选择保存）
    function goToPage(page) {
        if (page < 1 || page > ${totalPages}) return;

        // 构建URL
        let url = 'medicines?page=' + page;

        const keyword = '${keyword}';
        const category = '${selectedCategory}';

        if (keyword) {
            url += '&keyword=' + encodeURIComponent(keyword);
        }
        if (category && category !== 'all') {
            url += '&category=' + encodeURIComponent(category);
        }

        // 保存当前选择到URL参数（仅用于分页传递）
        const selectedIds = Array.from(selectedItems.keys());
        if (selectedIds.length > 0) {
            url += '&selectedIds=' + selectedIds.join(',');
        }

        // 跳转
        window.location.href = url;
    }

    // 初始化分页链接
    function initPaginationLinks() {
        document.querySelectorAll('.pagination-btn:not(.disabled)').forEach(link => {
            if (link.onclick) return; // 已经有事件处理
            const href = link.getAttribute('href');
            if (href && href.startsWith('medicines?page=')) {
                link.onclick = function(e) {
                    e.preventDefault();
                    const pageMatch = href.match(/page=(\d+)/);
                    if (pageMatch) {
                        goToPage(parseInt(pageMatch[1]));
                    }
                };
            }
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

    // 点击模态框外部关闭
    window.onclick = function(event) {
        const modal = document.getElementById('exportModal');
        if (event.target === modal) {
            closeExportModal();
        }
    }

    // 页面卸载前清空选择
    window.addEventListener('beforeunload', function() {
        // 不需要保存任何内容
    });
</script>
</body>
</html>