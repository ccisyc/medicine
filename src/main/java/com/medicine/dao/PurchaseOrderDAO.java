package com.medicine.dao;

import com.medicine.model.PurchaseOrder;
import com.medicine.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PurchaseOrderDAO {

    public List<PurchaseOrder> getOrdersBySupplierId(Long supplierId) {
        String sql = "SELECT po.*, m.name as medicine_name, s.supplier_name, " +
                "(po.quantity * po.unit_price) as total_price " +  // 添加计算字段
                "FROM purchase_order po " +
                "JOIN medicine m ON po.medicine_id = m.id " +
                "JOIN supplier s ON po.supplier_id = s.id " +
                "WHERE po.supplier_id = ? " +
                "ORDER BY po.order_date DESC, po.id DESC";

        List<PurchaseOrder> orders = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, supplierId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    PurchaseOrder order = extractPurchaseOrderFromResultSet(rs);
                    orders.add(order);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return orders;
    }

    public List<PurchaseOrder> getOrdersByMedicineId(Long medicineId) {
        String sql = "SELECT po.*, m.name as medicine_name, s.supplier_name " +
                "FROM purchase_order po " +
                "LEFT JOIN medicine m ON po.medicine_id = m.id " +
                "LEFT JOIN supplier s ON po.supplier_id = s.id " +
                "WHERE po.medicine_id = ? " +
                "ORDER BY po.order_date DESC";

        List<PurchaseOrder> orders = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, medicineId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    PurchaseOrder order = extractPurchaseOrderFromResultSet(rs);
                    orders.add(order);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return orders;
    }

    private PurchaseOrder extractPurchaseOrderFromResultSet(ResultSet rs) throws SQLException {
        PurchaseOrder order = new PurchaseOrder();
        order.setId(rs.getLong("id"));
        order.setOrderNo(rs.getString("order_no"));
        order.setSupplierId(rs.getLong("supplier_id"));
        order.setMedicineId(rs.getLong("medicine_id"));
        order.setQuantity(rs.getInt("quantity"));
        order.setUnitPrice(rs.getBigDecimal("unit_price"));
        order.setReceivedQuantity(rs.getInt("received_quantity"));
        order.setQualityStatus(rs.getString("quality_status"));
        order.setOrderTotalAmount(rs.getBigDecimal("order_total_amount"));
        order.setStatus(rs.getString("status"));
        order.setOrderDate(rs.getDate("order_date"));
        order.setExpectedDelivery(rs.getDate("expected_delivery"));
        order.setActualDelivery(rs.getDate("actual_delivery"));
        order.setDeliveryStatus(rs.getString("delivery_status"));
        order.setPaymentStatus(rs.getString("payment_status"));
        order.setNotes(rs.getString("notes"));
        order.setItemNotes(rs.getString("item_notes"));
        order.setCreatedBy(rs.getLong("created_by"));
        order.setMedicineName(rs.getString("medicine_name"));
        order.setSupplierName(rs.getString("supplier_name"));

        // 设置 totalPrice 字段
        try {
            order.setTotalPrice(rs.getBigDecimal("total_price"));
        } catch (SQLException e) {
            // 如果 total_price 列不存在，则计算它
            BigDecimal unitPrice = order.getUnitPrice();
            Integer quantity = order.getQuantity();
            if (unitPrice != null && quantity != null) {
                order.setTotalPrice(unitPrice.multiply(new BigDecimal(quantity)));
            }
        }

        return order;
    }

}