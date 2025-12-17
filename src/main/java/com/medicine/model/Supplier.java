package com.medicine.model;

import java.sql.Timestamp;

public class Supplier {
    private Long id;
    private String supplierCode;
    private String supplierName;
    private String type; // 类型（生产商/经销商/代理商）
    private String contactPerson;
    private String phone;
    private String email;
    private String address;
    private String businessLicense;
    private String taxNumber;
    private String bankAccount;
    private String paymentTerms;
    private Integer status; // 状态：1-启用，0-停用
    private Timestamp createdAt;
    private Timestamp updatedAt;

    // 非数据库字段
    private String statusText; // 状态文本显示
    private Integer medicineCount; // 供应商供应的药品数量

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getSupplierCode() { return supplierCode; }
    public void setSupplierCode(String supplierCode) { this.supplierCode = supplierCode; }

    public String getSupplierName() { return supplierName; }
    public void setSupplierName(String supplierName) { this.supplierName = supplierName; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getBusinessLicense() { return businessLicense; }
    public void setBusinessLicense(String businessLicense) { this.businessLicense = businessLicense; }

    public String getTaxNumber() { return taxNumber; }
    public void setTaxNumber(String taxNumber) { this.taxNumber = taxNumber; }

    public String getBankAccount() { return bankAccount; }
    public void setBankAccount(String bankAccount) { this.bankAccount = bankAccount; }

    public String getPaymentTerms() { return paymentTerms; }
    public void setPaymentTerms(String paymentTerms) { this.paymentTerms = paymentTerms; }

    public Integer getStatus() { return status; }
    public void setStatus(Integer status) {
        this.status = status;
        this.statusText = status == 1 ? "正在合作" : "停止合作";
    }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getStatusText() { return statusText; }
    public void setStatusText(String statusText) { this.statusText = statusText; }

    public Integer getMedicineCount() { return medicineCount; }
    public void setMedicineCount(Integer medicineCount) { this.medicineCount = medicineCount; }
}