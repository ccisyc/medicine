package com.medicine.dao;

import com.medicine.model.Medicine;
import com.medicine.model.Supplier;
import com.medicine.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SupplierDAO {

    // 获取所有供应商
    public List<Supplier> getAllSuppliers() {
        String sql = "SELECT s.*, COUNT(m.id) as medicine_count " +
                "FROM supplier s " +
                "LEFT JOIN medicine m ON s.supplier_name = m.supplier " +
                "GROUP BY s.id " +
                "ORDER BY s.status DESC, s.supplier_name";
        List<Supplier> suppliers = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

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
        } catch (Exception e) {
            e.printStackTrace();
        }
        return suppliers;
    }

    // 根据ID获取供应商
    public Supplier getSupplierById(Long id) {
        String sql = "SELECT * FROM supplier WHERE id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, id);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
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

                    return supplier;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // 根据供应商名称获取药品列表
    public List<String> getMedicinesBySupplier(String supplierName) {
        String sql = "SELECT name FROM medicine WHERE supplier = ? ORDER BY name";
        List<String> medicines = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, supplierName);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    medicines.add(rs.getString("name"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return medicines;
    }

    // 添加供应商
    public boolean addSupplier(Supplier supplier) {
        String sql = "INSERT INTO supplier (supplier_code, supplier_name, type, contact_person, phone, email, address, " +
                "business_license, tax_number, bank_account, payment_terms, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            pstmt.setString(1, supplier.getSupplierCode());
            pstmt.setString(2, supplier.getSupplierName());
            pstmt.setString(3, supplier.getType());
            pstmt.setString(4, supplier.getContactPerson());
            pstmt.setString(5, supplier.getPhone());
            pstmt.setString(6, supplier.getEmail());
            pstmt.setString(7, supplier.getAddress());
            pstmt.setString(8, supplier.getBusinessLicense());
            pstmt.setString(9, supplier.getTaxNumber());
            pstmt.setString(10, supplier.getBankAccount());
            pstmt.setString(11, supplier.getPaymentTerms());
            pstmt.setInt(12, supplier.getStatus());

            int affectedRows = pstmt.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        supplier.setId(rs.getLong(1));
                    }
                }
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // 更新供应商
    public boolean updateSupplier(Supplier supplier) {
        String sql = "UPDATE supplier SET supplier_code = ?, supplier_name = ?, type = ?, contact_person = ?, " +
                "phone = ?, email = ?, address = ?, business_license = ?, tax_number = ?, bank_account = ?, " +
                "payment_terms = ?, status = ? WHERE id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, supplier.getSupplierCode());
            pstmt.setString(2, supplier.getSupplierName());
            pstmt.setString(3, supplier.getType());
            pstmt.setString(4, supplier.getContactPerson());
            pstmt.setString(5, supplier.getPhone());
            pstmt.setString(6, supplier.getEmail());
            pstmt.setString(7, supplier.getAddress());
            pstmt.setString(8, supplier.getBusinessLicense());
            pstmt.setString(9, supplier.getTaxNumber());
            pstmt.setString(10, supplier.getBankAccount());
            pstmt.setString(11, supplier.getPaymentTerms());
            pstmt.setInt(12, supplier.getStatus());
            pstmt.setLong(13, supplier.getId());

            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // 删除供应商
    public boolean deleteSupplier(Long id) {
        String sql = "DELETE FROM supplier WHERE id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // 获取供应商类型列表
    public List<String> getSupplierTypes() {
        String sql = "SELECT DISTINCT type FROM supplier WHERE type IS NOT NULL AND type != '' ORDER BY type";
        List<String> types = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                types.add(rs.getString("type"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return types;
    }

    public List<Medicine> getMedicinesBySupplierId(Long supplierId) {
        String sql = "SELECT m.*, IFNULL(i.quantity, 0) as inventory_quantity " +
                "FROM medicine m " +
                "LEFT JOIN inventory i ON m.id = i.medicine_id " +
                "WHERE m.supplier = (SELECT supplier_name FROM supplier WHERE id = ?) " +
                "ORDER BY m.name";
        List<Medicine> medicines = new ArrayList<>();

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, supplierId);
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

    public int getTotalSupplierCount() {
        String sql = "SELECT COUNT(*) as total FROM supplier";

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

    // 获取正在合作的供应商数量
    public int getActiveSupplierCount() {
        String sql = "SELECT COUNT(*) as total FROM supplier WHERE status = 1";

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
}