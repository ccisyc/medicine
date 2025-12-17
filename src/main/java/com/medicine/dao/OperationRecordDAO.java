package com.medicine.dao;

import com.medicine.model.OperationRecord;
import com.medicine.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OperationRecordDAO {

    // 获取操作记录总数
    public int getTotalRecords() {
        String sql = "SELECT COUNT(*) as total FROM operation_record";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 获取分页操作记录
    public List<OperationRecord> getRecordsWithPagination(int page, int pageSize) {
        String sql = "SELECT r.*, m.name as medicine_name, u.username " +
                "FROM operation_record r " +
                "JOIN medicine m ON r.medicine_id = m.id " +
                "JOIN users u ON r.user_id = u.id " +
                "ORDER BY r.operation_time DESC " +
                "LIMIT ?, ?";
        List<OperationRecord> records = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            int offset = (page - 1) * pageSize;
            pstmt.setInt(1, offset);
            pstmt.setInt(2, pageSize);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    OperationRecord record = new OperationRecord();
                    record.setId(rs.getLong("id"));
                    record.setMedicineId(rs.getLong("medicine_id"));
                    record.setUserId((long) rs.getInt("user_id"));
                    record.setOperationType(rs.getString("operation_type"));
                    record.setQuantity(rs.getInt("quantity"));
                    record.setOperationTime(rs.getTimestamp("operation_time"));
                    record.setNotes(rs.getString("notes"));
                    record.setMedicineName(rs.getString("medicine_name"));
                    record.setUsername(rs.getString("username"));
                    records.add(record);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return records;
    }
    // 新增：添加操作记录（入库/出库/新增药材入库）
    public boolean addRecord(OperationRecord record) {
        String sql = "INSERT INTO operation_record (medicine_id, user_id, operation_type, quantity, notes, operation_time) VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, record.getMedicineId());
            pstmt.setLong(2, record.getUserId()); // 注意：你的userId是Integer，这里转Long兼容
            pstmt.setString(3, record.getOperationType());
            pstmt.setInt(4, record.getQuantity());
            pstmt.setString(5, record.getNotes());

            int rows = pstmt.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}