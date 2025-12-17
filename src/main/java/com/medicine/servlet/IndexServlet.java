package com.medicine.servlet;

import com.medicine.dao.MedicineDAO;
import com.medicine.model.Medicine;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

// 确保映射所有首页相关路径
@WebServlet(value = {"/", "/index", "/home"})
public class IndexServlet extends HttpServlet {
    private MedicineDAO medicineDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        this.medicineDAO = new MedicineDAO(); // 初始化DAO
        System.out.println("IndexServlet初始化完成"); // 打印初始化日志
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        System.out.println("IndexServlet的doGet方法被调用了"); // 关键：验证是否进入此方法

        // 1. 强制计算预警数（即使DAO返回空，也给默认值0）
        int stockWarningNum = 0;
        List<Medicine> lowStockList = medicineDAO.getMedicinesWithLowStock(10);
        if (lowStockList != null) {
            stockWarningNum = lowStockList.size();
        }
        System.out.println("库存预警数：" + stockWarningNum); // 打印库存预警数

        int expiryWarningNum = 0;
        List<Medicine> expiryList = medicineDAO.getMedicinesNearExpiry(30);
        if (expiryList != null) {
            expiryWarningNum = expiryList.size();
        }
        System.out.println("保质期预警数：" + expiryWarningNum); // 打印保质期预警数

        int totalWarningCount = stockWarningNum + expiryWarningNum;
        System.out.println("总预警数：" + totalWarningCount); // 打印总预警数
        req.setAttribute("warningCount", totalWarningCount); // 强制设置属性

        // 2. 强制转发到首页JSP（必须用绝对路径，避免路径错误）
        req.getRequestDispatcher("/WEB-INF/views/index.jsp").forward(req, resp);
        System.out.println("已转发到首页JSP");
    }
}