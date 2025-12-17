package com.medicine.dao;

import com.medicine.model.Medicine;
import com.medicine.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicineDAO {

    // 获取药品总数（带搜索条件）
    public int getTotalMedicines(String keyword, String searchType, String category) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) as total FROM medicine m WHERE 1=1 "
        );

        if (keyword != null && !keyword.trim().isEmpty()) {
            if ("name".equals(searchType)) {
                sql.append("AND m.name LIKE CONCAT('%', ?, '%') ");
            } else if ("code".equals(searchType)) {
                sql.append("AND m.id = ? ");
            } else if ("tags".equals(searchType)) {
                sql.append("AND m.tags LIKE CONCAT('%', ?, '%') ");
            } else {
                sql.append("AND (m.name LIKE CONCAT('%', ?, '%') OR m.tags LIKE CONCAT('%', ?, '%')) ");
            }
        }

        if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
            sql.append("AND m.category = ? ");
        }

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                if ("code".equals(searchType)) {
                    try {
                        pstmt.setLong(paramIndex++, Long.parseLong(keyword));
                    } catch (NumberFormatException e) {
                        pstmt.setLong(paramIndex++, 0);
                    }
                } else if ("name".equals(searchType) || "tags".equals(searchType)) {
                    pstmt.setString(paramIndex++, keyword);
                } else {
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                }
            }

            if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
                pstmt.setString(paramIndex++, category);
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
// 添加到 MedicineDAO 类中：

    // 根据ID列表查询药材（用于选择导出）
    public List<Medicine> getMedicinesByIds(List<Long> ids) {
        System.out.println("=== 开始根据ID列表查询药材 ===");
        System.out.println("查询ID列表: " + ids);

        if (ids == null || ids.isEmpty()) {
            System.out.println("ID列表为空，返回空列表");
            return new ArrayList<>();
        }

        // 构建SQL查询
        StringBuilder sql = new StringBuilder(
                "SELECT m.*, IFNULL(i.quantity, 0) as inventoryQuantity " +
                        "FROM medicine m " +
                        "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                        "WHERE m.id IN ("
        );

        // 添加占位符
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) {
                sql.append(",");
            }
            sql.append("?");
        }
        sql.append(") ORDER BY FIELD(m.id, ");

        // 保持传入的顺序
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) {
                sql.append(",");
            }
            sql.append("?");
        }
        sql.append(")");

        System.out.println("执行的SQL: " + sql.toString());

        List<Medicine> medicines = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            // 设置参数 - 两遍ID列表
            int paramIndex = 1;
            for (Long id : ids) {
                pstmt.setLong(paramIndex++, id);
            }
            for (Long id : ids) {
                pstmt.setLong(paramIndex++, id);
            }

            try (ResultSet rs = pstmt.executeQuery()) {
                int count = 0;
                while (rs.next()) {
                    count++;
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setInventoryQuantity(rs.getInt("inventoryQuantity"));
                    medicine.setCreatedAt(rs.getTimestamp("created_at"));
                    medicine.setUpdatedAt(rs.getTimestamp("updated_at"));
                    medicines.add(medicine);

                    if (count <= 3) {
                        System.out.println("查询到第" + count + "条数据: ID=" + medicine.getId() +
                                ", 名称=" + medicine.getName());
                    }
                }
                System.out.println("=== 根据ID列表查询完成，共 " + count + " 条药材数据 ===");

                // 检查是否有ID没找到
                if (count < ids.size()) {
                    System.out.println("警告：有 " + (ids.size() - count) + " 个ID未找到数据");
                    // 找出未找到的ID
                    List<Long> foundIds = new ArrayList<>();
                    for (Medicine m : medicines) {
                        foundIds.add(m.getId());
                    }
                    for (Long id : ids) {
                        if (!foundIds.contains(id)) {
                            System.out.println("未找到ID: " + id);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("根据ID列表查询药材失败: " + e.getMessage());
            e.printStackTrace();
        }
        return medicines;
    }
    // 获取分页数据（带搜索条件）
    public List<Medicine> getMedicinesWithPagination(int page, int pageSize, String keyword, String searchType, String category) {
        StringBuilder sql = new StringBuilder(
                "SELECT m.*, IFNULL(i.quantity, 0) as inventoryQuantity " + // 修复别名：inventoryQuantity（和实体类匹配）
                        "FROM medicine m " +
                        "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                        "WHERE 1=1 "
        );

        List<Medicine> medicines = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            if ("name".equals(searchType)) {
                sql.append("AND m.name LIKE CONCAT('%', ?, '%') ");
            } else if ("code".equals(searchType)) {
                sql.append("AND m.id = ? ");
            } else if ("tags".equals(searchType)) {
                sql.append("AND m.tags LIKE CONCAT('%', ?, '%') ");
            } else {
                sql.append("AND (m.name LIKE CONCAT('%', ?, '%') OR m.tags LIKE CONCAT('%', ?, '%')) ");
            }
        }

        if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
            sql.append("AND m.category = ? ");
        }

        sql.append("ORDER BY m.name ");
        sql.append("LIMIT ?, ?");

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                if ("code".equals(searchType)) {
                    try {
                        pstmt.setLong(paramIndex++, Long.parseLong(keyword));
                    } catch (NumberFormatException e) {
                        pstmt.setLong(paramIndex++, 0);
                    }
                } else if ("name".equals(searchType) || "tags".equals(searchType)) {
                    pstmt.setString(paramIndex++, keyword);
                } else {
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                }
            }

            if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
                pstmt.setString(paramIndex++, category);
            }

            int offset = (page - 1) * pageSize;
            pstmt.setInt(paramIndex++, offset);
            pstmt.setInt(paramIndex++, pageSize);

            try (ResultSet rs = pstmt.executeQuery()) {
                int count = 0; // 调试：统计当前页读取的条数
                while (rs.next()) {
                    count++;
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setInventoryQuantity(rs.getInt("inventoryQuantity")); // 修复：读取正确别名
                    medicines.add(medicine);
                }
                System.out.println("第" + page + "页，读取到" + count + "条数据"); // 调试日志
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    // 同时更新addMedicine方法，支持插入标签（之前的代码基础上增加）
    public Long addMedicine(Medicine medicine) {
        String sql = "INSERT INTO medicine (name, category, specification, unit, price, production_date, expiry_date, supplier, tags, image_file_name) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            pstmt.setString(1, medicine.getName());
            pstmt.setString(2, medicine.getCategory());
            pstmt.setString(3, medicine.getSpecification());
            pstmt.setString(4, medicine.getUnit());
            pstmt.setBigDecimal(5, medicine.getPrice());
            pstmt.setDate(6, medicine.getProductionDate());
            pstmt.setDate(7, medicine.getExpiryDate());
            pstmt.setString(8, medicine.getSupplier());
            pstmt.setString(9, medicine.getTags());
            pstmt.setString(10, medicine.getImageFileName()); // 新增：图片文件名

            pstmt.executeUpdate();

            try (ResultSet rs = pstmt.getGeneratedKeys()) {
                if (rs.next()) {
                    Long newId = rs.getLong(1);
                    medicine.setId(newId);
                    return newId;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public int getTotalMedicineCount() {
        String sql = "SELECT COUNT(*) as total FROM medicine";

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

    public List<Medicine> getAllMedicinesWithInventory() {
        String sql = "SELECT m.*, IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "ORDER BY m.name";
        List<Medicine> medicines = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                Medicine medicine = new Medicine();
                medicine.setId(rs.getLong("id"));
                medicine.setName(rs.getString("name"));
                medicine.setCategory(rs.getString("category"));
                medicine.setSpecification(rs.getString("specification"));
                medicine.setUnit(rs.getString("unit"));
                medicine.setPrice(rs.getBigDecimal("price"));
                medicine.setProductionDate(rs.getDate("production_date"));
                medicine.setExpiryDate(rs.getDate("expiry_date"));
                medicine.setSupplier(rs.getString("supplier"));
                medicine.setTags(rs.getString("tags"));
                medicine.setImageFileName(rs.getString("image_file_name")); // 确保这行存在
                medicine.setInventoryQuantity(rs.getInt("inventory_quantity"));
                medicines.add(medicine);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    // 修改 getMedicineById 方法，获取图片文件名
    public Medicine getMedicineById(Long id) {
        String sql = "SELECT m.*, IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "WHERE m.id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setLong(1, id);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setImageFileName(rs.getString("image_file_name")); // 确保这一行存在
                    medicine.setInventoryQuantity(rs.getInt("inventory_quantity")); // 库存数量
                    return medicine;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
    // 库存预警：查询库存不足的药品（低于指定阈值）
    public List<Medicine> getMedicinesWithLowStock(int threshold) {
        String sql = "SELECT m.*, IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "WHERE IFNULL(i.quantity, 0) <= ? " +
                "ORDER BY inventory_quantity ASC";
        List<Medicine> medicines = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, threshold);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setInventoryQuantity(rs.getInt("inventory_quantity"));
                    medicines.add(medicine);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    // 保质期预警：查询即将过期的药品（在指定天数内过期）
    public List<Medicine> getMedicinesNearExpiry(int days) {
        String sql = "SELECT m.*, IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "WHERE m.expiry_date IS NOT NULL " +
                "AND m.expiry_date <= DATE_ADD(CURDATE(), INTERVAL ? DAY) " +
                "AND m.expiry_date >= CURDATE() " +
                "ORDER BY m.expiry_date ASC";
        List<Medicine> medicines = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, days);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setInventoryQuantity(rs.getInt("inventory_quantity"));
                    medicines.add(medicine);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    // 综合查询药品信息（支持按名称、类别、标签等查询）
    public List<Medicine> searchMedicines(String keyword, String category) {
        StringBuilder sql = new StringBuilder("SELECT m.*, IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "WHERE 1=1 ");

        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (m.name LIKE CONCAT('%', ?, '%') OR m.tags LIKE CONCAT('%', ?, '%')) ");
            params.add(keyword);
            params.add(keyword);
        }

        if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
            sql.append("AND m.category = ? ");
            params.add(category);
        }

        sql.append("ORDER BY m.name");

        List<Medicine> medicines = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setInventoryQuantity(rs.getInt("inventory_quantity"));
                    medicines.add(medicine);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    // 获取所有药品类别（用于查询筛选）
    public List<String> getAllCategories() {
        // 临时去掉WHERE条件，查询所有category（包括空值）
        String sql = "SELECT DISTINCT TRIM(category) as category FROM medicine ORDER BY category";
        List<String> categories = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                String category = rs.getString("category").trim();
                // 即使是空字符串也添加（用于调试）
                categories.add(category);
                System.out.println("读取到的category：" + category);
            }
            System.out.println("最终返回的categories：" + categories);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return categories;
    }

    // 获取所有药材数据（用于导出Excel）- 添加了调试信息
    // 修改 getMedicinesForExport 和 getAllMedicinesForExport 方法，包含图片文件名
    public List<Medicine> getAllMedicinesForExport() {
        System.out.println("=== 开始查询药材数据（导出用）===");
        String sql = "SELECT m.*, IFNULL(i.quantity, 0) as inventoryQuantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "ORDER BY m.id";
        List<Medicine> medicines = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            System.out.println("执行SQL查询: " + sql);
            int count = 0;

            while (rs.next()) {
                count++;
                Medicine medicine = new Medicine();
                medicine.setId(rs.getLong("id"));
                medicine.setName(rs.getString("name"));
                medicine.setCategory(rs.getString("category"));
                medicine.setSpecification(rs.getString("specification"));
                medicine.setUnit(rs.getString("unit"));
                medicine.setPrice(rs.getBigDecimal("price"));
                medicine.setProductionDate(rs.getDate("production_date"));
                medicine.setExpiryDate(rs.getDate("expiry_date"));
                medicine.setSupplier(rs.getString("supplier"));
                medicine.setTags(rs.getString("tags"));
                medicine.setImageFileName(rs.getString("image_file_name")); // 新增
                medicine.setInventoryQuantity(rs.getInt("inventoryQuantity"));
                medicine.setCreatedAt(rs.getTimestamp("created_at"));
                medicine.setUpdatedAt(rs.getTimestamp("updated_at"));
                medicines.add(medicine);
            }
            System.out.println("=== 查询完成，共 " + count + " 条药材数据 ===");
        } catch (Exception e) {
            System.err.println("查询药材数据失败: " + e.getMessage());
            e.printStackTrace();
        }
        return medicines;
    }

    // 也可以添加带搜索条件的导出方法
    public List<Medicine> getMedicinesForExport(String keyword, String searchType, String category) {
        System.out.println("=== 开始查询筛选药材数据（导出用）===");
        System.out.println("查询条件: keyword=" + keyword + ", searchType=" + searchType + ", category=" + category);

        StringBuilder sql = new StringBuilder(
                "SELECT m.*, IFNULL(i.quantity, 0) as inventoryQuantity " +
                        "FROM medicine m " +
                        "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                        "WHERE 1=1 "
        );

        List<Medicine> medicines = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            if ("name".equals(searchType)) {
                sql.append("AND m.name LIKE CONCAT('%', ?, '%') ");
            } else if ("code".equals(searchType)) {
                sql.append("AND m.id = ? ");
            } else if ("tags".equals(searchType)) {
                sql.append("AND m.tags LIKE CONCAT('%', ?, '%') ");
            } else {
                sql.append("AND (m.name LIKE CONCAT('%', ?, '%') OR m.tags LIKE CONCAT('%', ?, '%')) ");
            }
        }

        if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
            sql.append("AND m.category = ? ");
        }

        sql.append("ORDER BY m.id");

        System.out.println("执行的SQL: " + sql.toString());

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                if ("code".equals(searchType)) {
                    try {
                        pstmt.setLong(paramIndex++, Long.parseLong(keyword));
                    } catch (NumberFormatException e) {
                        pstmt.setLong(paramIndex++, 0);
                    }
                } else if ("name".equals(searchType) || "tags".equals(searchType)) {
                    pstmt.setString(paramIndex++, keyword);
                } else {
                    pstmt.setString(paramIndex++, keyword);
                    pstmt.setString(paramIndex++, keyword);
                }
            }

            if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
                pstmt.setString(paramIndex++, category);
            }

            try (ResultSet rs = pstmt.executeQuery()) {
                int count = 0;
                while (rs.next()) {
                    count++;
                    Medicine medicine = new Medicine();
                    medicine.setId(rs.getLong("id"));
                    medicine.setName(rs.getString("name"));
                    medicine.setCategory(rs.getString("category"));
                    medicine.setSpecification(rs.getString("specification"));
                    medicine.setUnit(rs.getString("unit"));
                    medicine.setPrice(rs.getBigDecimal("price"));
                    medicine.setProductionDate(rs.getDate("production_date"));
                    medicine.setExpiryDate(rs.getDate("expiry_date"));
                    medicine.setSupplier(rs.getString("supplier"));
                    medicine.setTags(rs.getString("tags"));
                    medicine.setInventoryQuantity(rs.getInt("inventoryQuantity"));
                    medicine.setCreatedAt(rs.getTimestamp("created_at"));
                    medicine.setUpdatedAt(rs.getTimestamp("updated_at"));
                    medicines.add(medicine);

                    if (count <= 3) {
                        System.out.println("筛选第" + count + "条数据: ID=" + medicine.getId() +
                                ", 名称=" + medicine.getName());
                    }
                }
                System.out.println("=== 筛选查询完成，共 " + count + " 条药材数据 ===");
            }
        } catch (Exception e) {
            System.err.println("查询筛选药材数据失败: " + e.getMessage());
            e.printStackTrace();
        }
        return medicines;
    }

    public boolean updateMedicineImage(Long medicineId, String imageFileName) {
        String sql = "UPDATE medicine SET image_file_name = ? WHERE id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, imageFileName);
            pstmt.setLong(2, medicineId);

            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

}