package com.medicine.dao;

import com.medicine.model.Inventory;
import com.medicine.util.DBUtil;

import java.sql.*;

public class InventoryDAO {

    public boolean updateStock(Long medicineId, int quantity, String location) {
        String checkSql = "SELECT quantity FROM inventory WHERE medicine_id = ? FOR UPDATE";
        String updateSql = "UPDATE inventory SET quantity = ?, location = ?, last_updated_at = CURRENT_TIMESTAMP WHERE medicine_id = ?";
        String insertSql = "INSERT INTO inventory (medicine_id, quantity, location) VALUES (?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 开始事务

            // 1. 检查库存记录是否存在
            int currentStock = 0;
            boolean exists = false;
            try (PreparedStatement pstmt = conn.prepareStatement(checkSql)) {
                pstmt.setLong(1, medicineId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        exists = true;
                        currentStock = rs.getInt("quantity");
                    }
                }
            }

            // 2. 更新或插入库存记录
            int newStock = currentStock + quantity;
            if (newStock < 0) {
                throw new SQLException("库存不足，无法完成操作。");
            }

            if (exists) {
                try (PreparedStatement pstmt = conn.prepareStatement(updateSql)) {
                    pstmt.setInt(1, newStock);
                    pstmt.setString(2, location);
                    pstmt.setLong(3, medicineId);
                    pstmt.executeUpdate();
                }
            } else {
                // 如果是出库操作，但库存记录不存在，则视为错误
                if (quantity < 0) {
                    throw new SQLException("药品尚未入库，无法出库。");
                }
                try (PreparedStatement pstmt = conn.prepareStatement(insertSql)) {
                    pstmt.setLong(1, medicineId);
                    pstmt.setInt(2, newStock);
                    pstmt.setString(3, location);
                    pstmt.executeUpdate();
                }
            }

            conn.commit(); // 提交事务
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true); // 恢复默认状态
                    conn.close();
                } catch (SQLException e) { e.printStackTrace(); }
            }
        }
    }
    // 初始化新药材的库存（专门用于新增药材并入库场景）
    public boolean addInventory(Inventory inventory) {
        String sql = "INSERT INTO inventory (medicine_id, quantity, location, last_updated_at) VALUES (?, ?, ?, CURRENT_TIMESTAMP)";
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 事务控制

            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setLong(1, inventory.getMedicineId());
                pstmt.setInt(2, inventory.getQuantity());
                pstmt.setString(3, inventory.getLocation());

                int rows = pstmt.executeUpdate();
                conn.commit();
                return rows > 0; // 影响行数>0则成功
            }
        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) { e.printStackTrace(); }
            }
        }
    }
}