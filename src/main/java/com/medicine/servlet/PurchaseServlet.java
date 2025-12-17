package com.medicine.servlet;

import com.medicine.dao.PurchaseOrderDAO;
import com.medicine.dao.MedicineDAO;
import com.medicine.model.PurchaseOrder;
import com.medicine.model.Medicine;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/purchase/orders")
public class PurchaseServlet extends HttpServlet {
    private PurchaseOrderDAO purchaseOrderDAO = new PurchaseOrderDAO();
    private MedicineDAO medicineDAO = new MedicineDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String supplierIdParam = req.getParameter("supplierId");
        String medicineIdParam = req.getParameter("medicineId");
        String filterType = "";
        List<PurchaseOrder> orders = null;
        String filterName = "";
        String medicineName = "";
        Long supplierId = null;
        Long medicineId = null;

        if (supplierIdParam != null && !supplierIdParam.trim().isEmpty()) {
            try {
                supplierId = Long.parseLong(supplierIdParam);
                orders = purchaseOrderDAO.getOrdersBySupplierId(supplierId);
                filterType = "supplier";
                filterName = "供应商采购记录";
                req.setAttribute("supplierId", supplierId.toString()); // 转换为字符串
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        } else if (medicineIdParam != null && !medicineIdParam.trim().isEmpty()) {
            try {
                medicineId = Long.parseLong(medicineIdParam);
                orders = purchaseOrderDAO.getOrdersByMedicineId(medicineId);
                filterType = "medicine";

                // 获取药品名称
                Medicine medicine = medicineDAO.getMedicineById(medicineId);
                if (medicine != null) {
                    medicineName = medicine.getName();
                    filterName = medicineName + " - 采购记录";
                } else {
                    filterName = "药品采购记录";
                }

                // 将ID转换为字符串存储
                req.setAttribute("medicineId", medicineId.toString());
                req.setAttribute("medicineName", medicineName);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }

        req.setAttribute("orders", orders);
        req.setAttribute("filterType", filterType);
        req.setAttribute("filterName", filterName);
        req.getRequestDispatcher("/WEB-INF/views/purchase/orders.jsp").forward(req, resp);
    }
}