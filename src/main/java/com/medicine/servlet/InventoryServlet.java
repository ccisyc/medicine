package com.medicine.servlet;

import com.medicine.dao.InventoryDAO;
import com.medicine.dao.MedicineDAO;
import com.medicine.dao.OperationRecordDAO;
import com.medicine.model.Inventory;
import com.medicine.model.Medicine;
import com.medicine.model.OperationRecord;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.text.SimpleDateFormat;
import java.util.List;
import java.util.UUID;

@WebServlet("/inventory/*")
public class InventoryServlet extends HttpServlet {
    private InventoryDAO inventoryDAO = new InventoryDAO();
    private MedicineDAO medicineDAO = new MedicineDAO();
    private OperationRecordDAO recordDAO = new OperationRecordDAO();

    // 图片上传目录
    private static final String UPLOAD_DIRECTORY = "medicine_images";
    private static final int MAX_FILE_SIZE = 5 * 1024 * 1024;
    private static final int MAX_REQUEST_SIZE = 10 * 1024 * 1024;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();

        if ("/stock-in".equals(pathInfo)) {
            String action = req.getParameter("action");
            String medicineId = req.getParameter("medicineId");

            if ("upload".equals(action) && medicineId != null) {
                // 处理图片上传页面
                handleImageUploadPage(req, resp, medicineId);
            } else {
                // 原有逻辑：显示入库页面
                List<Medicine> medicineList = medicineDAO.getAllMedicinesWithInventory();
                List<String> categoryList = medicineDAO.getAllCategories();
                req.setAttribute("medicineList", medicineList);
                req.setAttribute("categoryList", categoryList);
                req.getRequestDispatcher("/WEB-INF/views/inventory/stock_in.jsp").forward(req, resp);
            }
        } else if ("/stock-out".equals(pathInfo)) {
            List<Medicine> medicineList = medicineDAO.getAllMedicinesWithInventory();
            req.setAttribute("medicineList", medicineList);
            req.getRequestDispatcher("/WEB-INF/views/inventory/stock_out.jsp").forward(req, resp);
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // 处理图片上传页面
    private void handleImageUploadPage(HttpServletRequest req, HttpServletResponse resp, String medicineId)
            throws ServletException, IOException {
        try {
            Long id = Long.parseLong(medicineId);
            Medicine medicine = medicineDAO.getMedicineById(id);

            if (medicine != null) {
                req.setAttribute("medicine", medicine);
                req.setAttribute("isImageUpload", true);
                req.getRequestDispatcher("/WEB-INF/views/inventory/stock_in.jsp").forward(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/inventory/stock-in");
            }
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/inventory/stock-in");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        String pathInfo = req.getPathInfo();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            // 检查是否是multipart请求（有文件上传）
            if (ServletFileUpload.isMultipartContent(req)) {
                processMultipartRequest(req, resp, pathInfo, userId);
            } else {
                processRegularRequest(req, resp, pathInfo, userId);
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "操作失败：" + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/inventory" + pathInfo);
        }
    }

    // 处理multipart请求（包含文件上传）
    private void processMultipartRequest(HttpServletRequest req, HttpServletResponse resp,
                                         String pathInfo, Integer userId) throws Exception {
        DiskFileItemFactory factory = new DiskFileItemFactory();
        ServletFileUpload upload = new ServletFileUpload(factory);
        upload.setFileSizeMax(MAX_FILE_SIZE);
        upload.setSizeMax(MAX_REQUEST_SIZE);

        HttpSession session = req.getSession();
        List<FileItem> items = upload.parseRequest(req);

        String operationType = null;
        String medicineId = null;
        String quantity = null;
        String location = null;
        String notes = null;
        String newName = null;
        String newCategory = null;
        String newSpecification = null;
        String newUnit = null;
        String newPrice = null;
        String newProductionDate = null;
        String newExpiryDate = null;
        String newSupplier = null;
        String newTags = null;
        String newQuantity = null;
        String newNotes = null;
        String newLocation = null;

        FileItem imageFile = null;
        FileItem newImageFile = null;

        // 解析所有字段
        for (FileItem item : items) {
            if (item.isFormField()) {
                String fieldName = item.getFieldName();
                String value = item.getString("UTF-8");

                switch (fieldName) {
                    case "type": operationType = value; break;
                    case "medicineId": medicineId = value; break;
                    case "quantity": quantity = value; break;
                    case "location": location = value; break;
                    case "notes": notes = value; break;
                    case "newName": newName = value; break;
                    case "newCategory": newCategory = value; break;
                    case "newSpecification": newSpecification = value; break;
                    case "newUnit": newUnit = value; break;
                    case "newPrice": newPrice = value; break;
                    case "newProductionDate": newProductionDate = value; break;
                    case "newExpiryDate": newExpiryDate = value; break;
                    case "newSupplier": newSupplier = value; break;
                    case "newTags": newTags = value; break;
                    case "newQuantity": newQuantity = value; break;
                    case "newNotes": newNotes = value; break;
                    case "newLocation": newLocation = value; break;
                }
            } else {
                // 文件字段
                if ("imageFile".equals(item.getFieldName())) {
                    imageFile = item;
                } else if ("newImageFile".equals(item.getFieldName())) {
                    newImageFile = item;
                }
            }
        }

        // 处理图片上传
        String imageFileName = null;
        if (imageFile != null && !imageFile.getName().isEmpty()) {
            imageFileName = saveImageFile(imageFile);
        }

        String newImageFileName = null;
        if (newImageFile != null && !newImageFile.getName().isEmpty()) {
            newImageFileName = saveImageFile(newImageFile);
        }

        // 分支1：新增药材并入库
        if ("new".equals(operationType) && "/stock-in".equals(pathInfo)) {
            // 1. 封装新增药材的基础信息
            Medicine newMedicine = new Medicine();
            newMedicine.setName(newName);
            newMedicine.setCategory(newCategory);
            newMedicine.setSpecification(newSpecification);
            newMedicine.setUnit(newUnit);
            newMedicine.setPrice(new BigDecimal(newPrice));
            newMedicine.setProductionDate(Date.valueOf(newProductionDate));
            newMedicine.setExpiryDate(Date.valueOf(newExpiryDate));
            newMedicine.setSupplier(newSupplier);
            newMedicine.setTags(newTags);

            // 关键修改：处理图片文件名
            if (newImageFileName != null && !newImageFileName.isEmpty()) {
                newMedicine.setImageFileName(newImageFileName);
                System.out.println("新增药材图片文件名: " + newImageFileName);
            } else {
                newMedicine.setImageFileName(null);
                System.out.println("新增药材未上传图片");
            }

            // 2. 新增药材到medicine表
            Long newMedicineId = medicineDAO.addMedicine(newMedicine);
            if (newMedicineId == null || newMedicineId <= 0) {
                throw new Exception("新增药材基础信息失败！");
            }

            System.out.println("新增药材ID: " + newMedicineId);

            // 3. 初始化库存
            int newQty = Integer.parseInt(newQuantity);
            Inventory newInventory = new Inventory();
            newInventory.setMedicineId(newMedicineId);
            newInventory.setQuantity(newQty);
            newInventory.setLocation(newLocation);

            boolean addInventorySuccess = inventoryDAO.addInventory(newInventory);
            if (!addInventorySuccess) {
                throw new Exception("初始化药材库存失败！");
            }

            // 4. 记录入库操作记录
            OperationRecord record = new OperationRecord();
            record.setMedicineId(newMedicineId);
            record.setUserId(Long.valueOf(userId));
            record.setOperationType("IN");
            record.setQuantity(newQty);
            record.setNotes("新增药材并入库：" + newNotes);
            recordDAO.addRecord(record);

            // 5. 提示成功
            session.setAttribute("successMessage", "新增药材【" + newMedicine.getName() + "】并入库成功！");

            // 重定向到药品详情页
            resp.sendRedirect(req.getContextPath() + "/medicine/detail?id=" + newMedicineId);
            return;

        } else if ("existing".equals(operationType) && "/stock-in".equals(pathInfo)) {
            // 分支2：已有药材入库
            Long medId = Long.parseLong(medicineId);
            int qty = Integer.parseInt(quantity);

            System.out.println("已有药材入库，药品ID: " + medId + "，数量: " + qty);

            // 如果上传了新图片，更新药品的图片信息
            if (imageFileName != null) {
                System.out.println("更新药品图片: " + imageFileName);
                boolean updateSuccess = medicineDAO.updateMedicineImage(medId, imageFileName);
                if (!updateSuccess) {
                    System.out.println("更新图片失败");
                }
            }

            // 更新库存
            boolean operationSuccess = inventoryDAO.updateStock(medId, qty, location);

            System.out.println("库存更新结果: " + operationSuccess);

            if (operationSuccess) {
                OperationRecord record = new OperationRecord();
                record.setMedicineId(medId);
                record.setUserId(Long.valueOf(userId));
                record.setOperationType("IN");
                record.setQuantity(qty);
                record.setNotes(notes);
                recordDAO.addRecord(record);

                Medicine medicine = medicineDAO.getMedicineById(medId);
                session.setAttribute("successMessage", "药品 '" + medicine.getName() + "' 入库成功！");
            } else {
                session.setAttribute("errorMessage", "入库操作失败，请稍后重试。");
            }

        } else if ("/stock-out".equals(pathInfo)) {
            // 分支3：出库操作（保持原有逻辑，不支持图片）
            Long medId = Long.parseLong(medicineId);
            int qty = Integer.parseInt(quantity);

            boolean operationSuccess = inventoryDAO.updateStock(medId, -qty, location);

            if (operationSuccess) {
                OperationRecord record = new OperationRecord();
                record.setMedicineId(medId);
                record.setUserId(Long.valueOf(userId));
                record.setOperationType("OUT");
                record.setQuantity(qty);
                record.setNotes(notes);
                recordDAO.addRecord(record);

                Medicine medicine = medicineDAO.getMedicineById(medId);
                session.setAttribute("successMessage", "药品 '" + medicine.getName() + "' 出库成功！");
            } else {
                session.setAttribute("errorMessage", "出库操作失败，请稍后重试。");
            }
        }

        resp.sendRedirect(req.getContextPath() + "/inventory" + pathInfo);
    }

    // 处理普通请求（无文件上传）
    private void processRegularRequest(HttpServletRequest req, HttpServletResponse resp,
                                       String pathInfo, Integer userId) throws Exception {
        HttpSession session = req.getSession();

        String operationType = req.getParameter("type");

        // 分支1：新增药材并入库（无图片）
        if ("new".equals(operationType) && "/stock-in".equals(pathInfo)) {
            // 1. 封装新增药材的基础信息
            Medicine newMedicine = new Medicine();
            newMedicine.setName(req.getParameter("newName"));
            newMedicine.setCategory(req.getParameter("newCategory"));
            newMedicine.setSpecification(req.getParameter("newSpecification"));
            newMedicine.setUnit(req.getParameter("newUnit"));
            newMedicine.setPrice(new BigDecimal(req.getParameter("newPrice")));
            newMedicine.setProductionDate(Date.valueOf(req.getParameter("newProductionDate")));
            newMedicine.setExpiryDate(Date.valueOf(req.getParameter("newExpiryDate")));
            newMedicine.setSupplier(req.getParameter("newSupplier"));
            newMedicine.setTags(req.getParameter("newTags"));
            newMedicine.setImageFileName(null); // 无图片

            // 2. 新增药材到medicine表
            Long newMedicineId = medicineDAO.addMedicine(newMedicine);
            if (newMedicineId == null || newMedicineId <= 0) {
                throw new Exception("新增药材基础信息失败！");
            }

            // 3. 初始化库存
            int newQty = Integer.parseInt(req.getParameter("newQuantity"));
            String newLoc = req.getParameter("newLocation");
            Inventory newInventory = new Inventory();
            newInventory.setMedicineId(newMedicineId);
            newInventory.setQuantity(newQty);
            newInventory.setLocation(newLoc);

            boolean addInventorySuccess = inventoryDAO.addInventory(newInventory);
            if (!addInventorySuccess) {
                throw new Exception("初始化药材库存失败！");
            }

            // 4. 记录入库操作记录
            String newNotes = req.getParameter("newNotes");
            OperationRecord record = new OperationRecord();
            record.setMedicineId(newMedicineId);
            record.setUserId(Long.valueOf(userId));
            record.setOperationType("IN");
            record.setQuantity(newQty);
            record.setNotes("新增药材并入库：" + newNotes);
            recordDAO.addRecord(record);

            // 5. 提示成功
            session.setAttribute("successMessage", "新增药材【" + newMedicine.getName() + "】并入库成功！");

            // 重定向到药品详情页
            resp.sendRedirect(req.getContextPath() + "/medicine/detail?id=" + newMedicineId);
            return;

        } else {
            // 分支2：原有逻辑（已有药材入库/出库）
            Long medicineId = Long.parseLong(req.getParameter("medicineId"));
            int quantity = Integer.parseInt(req.getParameter("quantity"));
            String location = req.getParameter("location");
            String notes = req.getParameter("notes");

            boolean operationSuccess = false;

            if ("/stock-in".equals(pathInfo)) {
                operationSuccess = inventoryDAO.updateStock(medicineId, quantity, location);
            } else if ("/stock-out".equals(pathInfo)) {
                operationSuccess = inventoryDAO.updateStock(medicineId, -quantity, location);
            }

            if (operationSuccess) {
                OperationRecord record = new OperationRecord();
                record.setMedicineId(medicineId);
                record.setUserId(Long.valueOf(userId));
                record.setOperationType("/stock-in".equals(pathInfo) ? "IN" : "OUT");
                record.setQuantity(quantity);
                record.setNotes(notes);
                recordDAO.addRecord(record);

                Medicine medicine = medicineDAO.getMedicineById(medicineId);
                session.setAttribute("successMessage", "药品 '" + medicine.getName() + "' " +
                        ("/stock-in".equals(pathInfo) ? "入库" : "出库") + "成功！");
            } else {
                session.setAttribute("errorMessage", ("/stock-in".equals(pathInfo) ? "入库" : "出库") + "操作失败，请稍后重试。");
            }
        }

        resp.sendRedirect(req.getContextPath() + "/inventory" + pathInfo);
    }

    // 保存图片文件
    private String saveImageFile(FileItem imageFile) throws Exception {
        // 获取上传目录的绝对路径
        String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        // 生成唯一文件名
        String originalFileName = imageFile.getName();
        String fileExtension = "";
        if (originalFileName.lastIndexOf(".") > 0) {
            fileExtension = originalFileName.substring(originalFileName.lastIndexOf("."));
        }
        String uniqueFileName = UUID.randomUUID().toString() + "_" +
                new SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date()) +
                fileExtension;

        // 保存文件
        File storeFile = new File(uploadPath + File.separator + uniqueFileName);
        imageFile.write(storeFile);

        System.out.println("图片保存到: " + storeFile.getAbsolutePath());
        System.out.println("图片文件名: " + uniqueFileName);

        return uniqueFileName;
    }
}