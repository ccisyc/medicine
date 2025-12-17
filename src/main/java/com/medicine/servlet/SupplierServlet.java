package com.medicine.servlet;

import com.medicine.dao.SupplierDAO;
import com.medicine.dao.MedicineDAO;
import com.medicine.model.Supplier;
import com.medicine.model.Medicine;
import com.medicine.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/suppliers")
public class SupplierServlet extends HttpServlet {
    private SupplierDAO supplierDAO = new SupplierDAO();
    private MedicineDAO medicineDAO = new MedicineDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        String id = req.getParameter("id");
        String pageParam = req.getParameter("page");
        String keyword = req.getParameter("keyword");
        String searchType = req.getParameter("searchType");

        int page = 1;
        int pageSize = 10;

        if (pageParam != null && !pageParam.isEmpty()) {
            page = Integer.parseInt(pageParam);
            if (page < 1) page = 1;
        }

        System.out.println("DEBUG: action = " + action + ", id = " + id);

        if ("view".equals(action) && id != null) {
            // 查看供应商详情
            Supplier supplier = supplierDAO.getSupplierById(Long.parseLong(id));
            if (supplier != null) {
                req.setAttribute("supplier", supplier);
                req.getRequestDispatcher("/WEB-INF/views/supplier/supplier_detail.jsp").forward(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/suppliers");
            }
        } else if ("medicines".equals(action) && id != null) {
            // 查看供应商的药品列表
            System.out.println("DEBUG: Processing medicines action for id = " + id);
            Supplier supplier = supplierDAO.getSupplierById(Long.parseLong(id));
            if (supplier != null) {
                List<Medicine> medicines = supplierDAO.getMedicinesBySupplierId(supplier.getId());
                System.out.println("DEBUG: Found " + medicines.size() + " medicines");
                req.setAttribute("supplier", supplier);
                req.setAttribute("medicines", medicines);
                req.getRequestDispatcher("/WEB-INF/views/supplier/sumedicine_list.jsp").forward(req, resp);
            } else {
                System.out.println("DEBUG: Supplier not found");
                resp.sendRedirect(req.getContextPath() + "/suppliers");
            }
        } else if ("edit".equals(action) && id != null) {
            // 编辑供应商
            Supplier supplier = supplierDAO.getSupplierById(Long.parseLong(id));
            if (supplier != null) {
                List<String> types = supplierDAO.getSupplierTypes();
                req.setAttribute("supplier", supplier);
                req.setAttribute("types", types);
                req.getRequestDispatcher("/WEB-INF/views/supplier/supplier_edit.jsp").forward(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/suppliers");
            }
        } else if ("add".equals(action)) {
            // 添加供应商页面
            List<String> types = supplierDAO.getSupplierTypes();
            req.setAttribute("types", types);
            req.getRequestDispatcher("/WEB-INF/views/supplier/add.jsp").forward(req, resp);
        } else {
            // 供应商列表 - 支持分页和搜索
            // 计算总页数
            int totalSuppliers = getTotalSuppliers(keyword, searchType);
            int totalPages = (int) Math.ceil((double) totalSuppliers / pageSize);

            List<Supplier> suppliers = getSuppliersWithPagination(page, pageSize, keyword, searchType);

            req.setAttribute("suppliers", suppliers);
            req.setAttribute("currentPage", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("keyword", keyword);
            req.setAttribute("searchType", searchType);
            req.getRequestDispatcher("/WEB-INF/views/supplier/supplier_list.jsp").forward(req, resp);
        }
    }

    private int getTotalSuppliers(String keyword, String searchType) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) as total FROM supplier WHERE 1=1 ");

        if (keyword != null && !keyword.trim().isEmpty()) {
            if ("code".equals(searchType)) {
                sql.append("AND supplier_code LIKE CONCAT('%', ?, '%') ");
            } else if ("name".equals(searchType)) {
                sql.append("AND supplier_name LIKE CONCAT('%', ?, '%') ");
            } else {
                sql.append("AND (supplier_code LIKE CONCAT('%', ?, '%') OR supplier_name LIKE CONCAT('%', ?, '%') OR contact_person LIKE CONCAT('%', ?, '%')) ");
            }
        }

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                if ("code".equals(searchType) || "name".equals(searchType)) {
                    pstmt.setString(paramIndex++, keyword);
                } else {
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                }
            }

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("total");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    private List<Supplier> getSuppliersWithPagination(int page, int pageSize, String keyword, String searchType) {
        StringBuilder sql = new StringBuilder(
                "SELECT s.*, COUNT(m.id) as medicine_count " +
                        "FROM supplier s " +
                        "LEFT JOIN medicine m ON s.supplier_name = m.supplier " +
                        "WHERE 1=1 "
        );

        List<Supplier> suppliers = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            if ("code".equals(searchType)) {
                sql.append("AND s.supplier_code LIKE CONCAT('%', ?, '%') ");
            } else if ("name".equals(searchType)) {
                sql.append("AND s.supplier_name LIKE CONCAT('%', ?, '%') ");
            } else {
                sql.append("AND (s.supplier_code LIKE CONCAT('%', ?, '%') OR s.supplier_name LIKE CONCAT('%', ?, '%') OR s.contact_person LIKE CONCAT('%', ?, '%')) ");
            }
        }

        sql.append("GROUP BY s.id ");
        sql.append("ORDER BY s.status DESC, s.supplier_name ");
        sql.append("LIMIT ?, ?");

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                if ("code".equals(searchType) || "name".equals(searchType)) {
                    pstmt.setString(paramIndex++, keyword);
                } else {
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                }
            }

            int offset = (page - 1) * pageSize;
            pstmt.setInt(paramIndex++, offset);
            pstmt.setInt(paramIndex++, pageSize);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Supplier supplier = new Supplier();
                    supplier.setId(rs.getLong("id"));
                    supplier.setSupplierCode(rs.getString("supplier_code"));
                    supplier.setSupplierName(rs.getString("supplier_name"));
                    supplier.setType(rs.getString("type"));
                    supplier.setContactPerson(rs.getString("contact_person"));
                    supplier.setPhone(rs.getString("phone"));
                    supplier.setEmail(rs.getString("email"));
                    supplier.setAddress(rs.getString("address"));
                    supplier.setBusinessLicense(rs.getString("business_license"));
                    supplier.setTaxNumber(rs.getString("tax_number"));
                    supplier.setBankAccount(rs.getString("bank_account"));
                    supplier.setPaymentTerms(rs.getString("payment_terms"));
                    supplier.setStatus(rs.getInt("status"));
                    supplier.setCreatedAt(rs.getTimestamp("created_at"));
                    supplier.setUpdatedAt(rs.getTimestamp("updated_at"));
                    supplier.setMedicineCount(rs.getInt("medicine_count"));

                    suppliers.add(supplier);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return suppliers;
    }

    public List<Map<String, Object>> getSupplierMedicinesDetail(Long supplierId) {
        String sql = "SELECT m.id, m.name, m.category, m.specification, m.unit, " +
                "IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM supplier s " +
                "JOIN medicine m ON s.supplier_name = m.supplier " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "WHERE s.id = ? " +
                "ORDER BY m.name";

        List<Map<String, Object>> medicines = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, supplierId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> medicine = new HashMap<>();
                    medicine.put("id", rs.getLong("id"));
                    medicine.put("name", rs.getString("name"));
                    medicine.put("category", rs.getString("category"));
                    medicine.put("specification", rs.getString("specification"));
                    medicine.put("unit", rs.getString("unit"));
                    medicine.put("inventoryQuantity", rs.getInt("inventory_quantity"));
                    medicines.add(medicine);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        try {
            if ("add".equals(action)) {
                // 添加供应商
                Supplier supplier = new Supplier();
                supplier.setSupplierCode(req.getParameter("supplierCode"));
                supplier.setSupplierName(req.getParameter("supplierName"));
                supplier.setType(req.getParameter("type"));
                supplier.setContactPerson(req.getParameter("contactPerson"));
                supplier.setPhone(req.getParameter("phone"));
                supplier.setEmail(req.getParameter("email"));
                supplier.setAddress(req.getParameter("address"));
                supplier.setBusinessLicense(req.getParameter("businessLicense"));
                supplier.setTaxNumber(req.getParameter("taxNumber"));
                supplier.setBankAccount(req.getParameter("bankAccount"));
                supplier.setPaymentTerms(req.getParameter("paymentTerms"));
                supplier.setStatus(Integer.parseInt(req.getParameter("status")));

                if (supplierDAO.addSupplier(supplier)) {
                    req.getSession().setAttribute("successMessage", "供应商添加成功！");
                } else {
                    req.getSession().setAttribute("errorMessage", "供应商添加失败！");
                }

            } else if ("update".equals(action)) {
                // 更新供应商
                Supplier supplier = new Supplier();
                supplier.setId(Long.parseLong(req.getParameter("id")));
                supplier.setSupplierCode(req.getParameter("supplierCode"));
                supplier.setSupplierName(req.getParameter("supplierName"));
                supplier.setType(req.getParameter("type"));
                supplier.setContactPerson(req.getParameter("contactPerson"));
                supplier.setPhone(req.getParameter("phone"));
                supplier.setEmail(req.getParameter("email"));
                supplier.setAddress(req.getParameter("address"));
                supplier.setBusinessLicense(req.getParameter("businessLicense"));
                supplier.setTaxNumber(req.getParameter("taxNumber"));
                supplier.setBankAccount(req.getParameter("bankAccount"));
                supplier.setPaymentTerms(req.getParameter("paymentTerms"));
                supplier.setStatus(Integer.parseInt(req.getParameter("status")));

                if (supplierDAO.updateSupplier(supplier)) {
                    req.getSession().setAttribute("successMessage", "供应商更新成功！");
                } else {
                    req.getSession().setAttribute("errorMessage", "供应商更新失败！");
                }

            } else if ("delete".equals(action)) {
                // 删除供应商
                Long id = Long.parseLong(req.getParameter("id"));
                if (supplierDAO.deleteSupplier(id)) {
                    req.getSession().setAttribute("successMessage", "供应商删除成功！");
                } else {
                    req.getSession().setAttribute("errorMessage", "供应商删除失败！");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.getSession().setAttribute("errorMessage", "操作失败：" + e.getMessage());
        }

        resp.sendRedirect(req.getContextPath() + "/suppliers");
    }
}