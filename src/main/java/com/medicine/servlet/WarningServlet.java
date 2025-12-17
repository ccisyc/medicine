package com.medicine.servlet;

import com.medicine.dao.MedicineDAO;
import com.medicine.model.Medicine;
import java.util.Date; // 新增：导入Date类
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/warnings")
public class WarningServlet extends HttpServlet {
    private MedicineDAO medicineDAO = new MedicineDAO();
    private static final int STOCK_WARNING_THRESHOLD = 10; // 库存阈值
    private static final int EXPIRY_WARNING_DAYS = 30; // 保质期预警天数

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        String keyword = req.getParameter("keyword");
        String category = req.getParameter("category");

        // 1. 计算30天后的日期 + 传递统一变量
        Date thirtyDaysLater = new Date(System.currentTimeMillis() + 30L * 24 * 60 * 60 * 1000);
        req.setAttribute("thirtyDaysLater", thirtyDaysLater);
        req.setAttribute("stockThreshold", STOCK_WARNING_THRESHOLD); // 库存阈值
        req.setAttribute("expiryWarningDays", EXPIRY_WARNING_DAYS); // 保质期预警天数

        // 2. 药品查询逻辑
        if (keyword != null || category != null) {
            List<Medicine> medicineList = medicineDAO.searchMedicines(keyword, category);
            List<String> categories = medicineDAO.getAllCategories();
            req.setAttribute("medicineList", medicineList);
            req.setAttribute("categories", categories);
            req.setAttribute("keyword", keyword);
            req.setAttribute("selectedCategory", category);
            req.getRequestDispatcher("/WEB-INF/views/warning/search_result.jsp").forward(req, resp);
            return;
        }

        // 3. 库存预警逻辑
        if ("stock".equals(action)) {
            List<Medicine> lowStockMedicines = medicineDAO.getMedicinesWithLowStock(STOCK_WARNING_THRESHOLD);
            req.setAttribute("lowStockMedicines", lowStockMedicines);
            req.getRequestDispatcher("/WEB-INF/views/warning/stock_warning.jsp").forward(req, resp);
            return;
        }

        // 4. 保质期预警逻辑
        if ("expiry".equals(action)) {
            List<Medicine> expiryMedicines = medicineDAO.getMedicinesNearExpiry(EXPIRY_WARNING_DAYS);
            req.setAttribute("expiryMedicines", expiryMedicines);
            req.getRequestDispatcher("/WEB-INF/views/warning/expiry_warning.jsp").forward(req, resp);
            return;
        }

        // 5. 预警首页逻辑
        List<Medicine> lowStockMedicines = medicineDAO.getMedicinesWithLowStock(STOCK_WARNING_THRESHOLD);
        List<Medicine> expiryMedicines = medicineDAO.getMedicinesNearExpiry(EXPIRY_WARNING_DAYS);
        List<String> categories = medicineDAO.getAllCategories();
        req.setAttribute("lowStockMedicines", lowStockMedicines);
        req.setAttribute("expiryMedicines", expiryMedicines);
        req.setAttribute("categories", categories);
        req.getRequestDispatcher("/WEB-INF/views/warning/warning_index.jsp").forward(req, resp);
    }
}