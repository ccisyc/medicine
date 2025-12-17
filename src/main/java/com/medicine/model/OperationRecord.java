package com.medicine.model;

import java.sql.Timestamp;

public class OperationRecord {
    private Long id;
    private Long medicineId;
    // 核心修改：Integer → Long（匹配数据库bigint类型）
    private Long userId;
    private String operationType; // "IN" 或 "OUT"
    private Integer quantity;
    private Timestamp operationTime;
    private String notes;

    // 非数据库字段，用于页面显示
    private String medicineName;
    private String username;

    // --- Getters and Setters ---
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Long getMedicineId() { return medicineId; }
    public void setMedicineId(Long medicineId) { this.medicineId = medicineId; }

    // 同步修改getter/setter为Long
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }

    public String getOperationType() { return operationType; }
    public void setOperationType(String operationType) { this.operationType = operationType; }
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    public Timestamp getOperationTime() { return operationTime; }
    public void setOperationTime(Timestamp operationTime) { this.operationTime = operationTime; }
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public String getMedicineName() { return medicineName; }
    public void setMedicineName(String medicineName) { this.medicineName = medicineName; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
}