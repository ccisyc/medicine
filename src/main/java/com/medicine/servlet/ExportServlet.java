package com.medicine.servlet;

import com.medicine.dao.MedicineDAO;
import com.medicine.model.Medicine;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.*;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

@WebServlet("/export/medicines")
public class ExportServlet extends HttpServlet {
    private MedicineDAO medicineDAO = new MedicineDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 获取查询参数（支持导出当前搜索结果）
        String keyword = req.getParameter("keyword");
        String searchType = req.getParameter("searchType");
        String category = req.getParameter("category");
        String exportType = req.getParameter("exportType"); // all:全部, filtered:筛选结果

        // 设置响应头
        resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        resp.setCharacterEncoding("UTF-8");

        String fileName;
        if ("filtered".equals(exportType) && (keyword != null || category != null)) {
            fileName = "中药材筛选结果_" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()) + ".xlsx";
        } else {
            fileName = "中药材全部数据_" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()) + ".xlsx";
        }
        fileName = URLEncoder.encode(fileName, "UTF-8");
        resp.setHeader("Content-Disposition", "attachment;filename=" + fileName);

        try (Workbook workbook = new XSSFWorkbook();
             OutputStream outputStream = resp.getOutputStream()) {

            // 创建Excel工作表
            Sheet sheet = workbook.createSheet("中药材信息");

            // 创建表头
            Row headerRow = sheet.createRow(0);
            String[] headers = {
                    "ID", "药材名称", "类别", "规格", "单位",
                    "单价(元)", "生产日期", "有效期至",
                    "供应商", "当前库存", "特性标签",
                    "创建时间", "更新时间"
            };

            // 设置表头样式
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerFont.setFontHeightInPoints((short) 11);
            headerStyle.setFont(headerFont);
            headerStyle.setAlignment(HorizontalAlignment.CENTER);
            headerStyle.setVerticalAlignment(VerticalAlignment.CENTER);
            headerStyle.setFillForegroundColor(IndexedColors.LIGHT_GREEN.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setBorderBottom(BorderStyle.THIN);
            headerStyle.setBorderTop(BorderStyle.THIN);
            headerStyle.setBorderLeft(BorderStyle.THIN);
            headerStyle.setBorderRight(BorderStyle.THIN);

            // 创建表头单元格
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            // 创建数据样式
            CellStyle dataStyle = workbook.createCellStyle();
            dataStyle.setBorderBottom(BorderStyle.THIN);
            dataStyle.setBorderTop(BorderStyle.THIN);
            dataStyle.setBorderLeft(BorderStyle.THIN);
            dataStyle.setBorderRight(BorderStyle.THIN);
            dataStyle.setVerticalAlignment(VerticalAlignment.CENTER);

            CellStyle numberStyle = workbook.createCellStyle();
            numberStyle.cloneStyleFrom(dataStyle);
            numberStyle.setDataFormat(workbook.createDataFormat().getFormat("0.00"));

            CellStyle dateStyle = workbook.createCellStyle();
            dateStyle.cloneStyleFrom(dataStyle);
            dateStyle.setDataFormat(workbook.createDataFormat().getFormat("yyyy-mm-dd"));

            CellStyle datetimeStyle = workbook.createCellStyle();
            datetimeStyle.cloneStyleFrom(dataStyle);
            datetimeStyle.setDataFormat(workbook.createDataFormat().getFormat("yyyy-mm-dd hh:mm"));

            // 获取数据
            List<Medicine> medicineList;
            if ("filtered".equals(exportType)) {
                // 导出筛选结果
                medicineList = medicineDAO.getMedicinesForExport(keyword, searchType, category);
            } else {
                // 导出全部数据
                medicineList = medicineDAO.getAllMedicinesForExport();
            }

            // 填充数据
            int rowNum = 1;
            for (Medicine medicine : medicineList) {
                Row row = sheet.createRow(rowNum++);

                // ID
                Cell cell0 = row.createCell(0);
                cell0.setCellValue(medicine.getId() != null ? medicine.getId() : 0);
                cell0.setCellStyle(dataStyle);

                // 药材名称
                Cell cell1 = row.createCell(1);
                cell1.setCellValue(medicine.getName() != null ? medicine.getName() : "");
                cell1.setCellStyle(dataStyle);

                // 类别
                Cell cell2 = row.createCell(2);
                cell2.setCellValue(medicine.getCategory() != null ? medicine.getCategory() : "");
                cell2.setCellStyle(dataStyle);

                // 规格
                Cell cell3 = row.createCell(3);
                cell3.setCellValue(medicine.getSpecification() != null ? medicine.getSpecification() : "");
                cell3.setCellStyle(dataStyle);

                // 单位
                Cell cell4 = row.createCell(4);
                cell4.setCellValue(medicine.getUnit() != null ? medicine.getUnit() : "");
                cell4.setCellStyle(dataStyle);

                // 单价
                Cell cell5 = row.createCell(5);
                if (medicine.getPrice() != null) {
                    cell5.setCellValue(medicine.getPrice().doubleValue());
                    cell5.setCellStyle(numberStyle);
                } else {
                    cell5.setCellValue(0);
                    cell5.setCellStyle(numberStyle);
                }

                // 生产日期
                Cell cell6 = row.createCell(6);
                if (medicine.getProductionDate() != null) {
                    cell6.setCellValue(medicine.getProductionDate());
                    cell6.setCellStyle(dateStyle);
                } else {
                    cell6.setCellValue("");
                    cell6.setCellStyle(dataStyle);
                }

                // 有效期至
                Cell cell7 = row.createCell(7);
                if (medicine.getExpiryDate() != null) {
                    cell7.setCellValue(medicine.getExpiryDate());
                    cell7.setCellStyle(dateStyle);
                } else {
                    cell7.setCellValue("");
                    cell7.setCellStyle(dataStyle);
                }

                // 供应商
                Cell cell8 = row.createCell(8);
                cell8.setCellValue(medicine.getSupplier() != null ? medicine.getSupplier() : "");
                cell8.setCellStyle(dataStyle);

                // 当前库存
                Cell cell9 = row.createCell(9);
                cell9.setCellValue(medicine.getInventoryQuantity() != null ? medicine.getInventoryQuantity() : 0);
                cell9.setCellStyle(dataStyle);

                // 特性标签
                Cell cell10 = row.createCell(10);
                cell10.setCellValue(medicine.getTags() != null ? medicine.getTags() : "");
                cell10.setCellStyle(dataStyle);

                // 创建时间
                Cell cell11 = row.createCell(11);
                if (medicine.getCreatedAt() != null) {
                    cell11.setCellValue(medicine.getCreatedAt());
                    cell11.setCellStyle(datetimeStyle);
                } else {
                    cell11.setCellValue("");
                    cell11.setCellStyle(dataStyle);
                }

                // 更新时间
                Cell cell12 = row.createCell(12);
                if (medicine.getUpdatedAt() != null) {
                    cell12.setCellValue(medicine.getUpdatedAt());
                    cell12.setCellStyle(datetimeStyle);
                } else {
                    cell12.setCellValue("");
                    cell12.setCellStyle(dataStyle);
                }
            }

            // 自动调整列宽
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
                // 设置最小列宽
                sheet.setColumnWidth(i, Math.max(sheet.getColumnWidth(i), 3000));
            }

            // 在第一行前插入标题行
            Row titleRow = sheet.createRow(0);
            sheet.shiftRows(0, sheet.getLastRowNum(), 1);

            // 创建标题单元格
            Cell titleCell = sheet.getRow(0).createCell(0);
            titleCell.setCellValue("中药材信息表");

            CellStyle titleStyle = workbook.createCellStyle();
            Font titleFont = workbook.createFont();
            titleFont.setBold(true);
            titleFont.setFontHeightInPoints((short) 14);
            titleStyle.setFont(titleFont);
            titleStyle.setAlignment(HorizontalAlignment.CENTER);
            titleCell.setCellStyle(titleStyle);

            // 合并标题单元格
            sheet.addMergedRegion(new CellRangeAddress(0, 0, 0, headers.length - 1));

            // 在第二行添加导出信息
            Row infoRow = sheet.createRow(1);
            Cell infoCell = infoRow.createCell(0);
            String exportInfo = "导出时间：" + new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
            if ("filtered".equals(exportType) && (keyword != null || category != null)) {
                exportInfo += " | 导出类型：筛选结果";
                if (keyword != null && !keyword.isEmpty()) {
                    exportInfo += " | 关键词：" + keyword;
                }
                if (category != null && !category.isEmpty() && !"all".equals(category)) {
                    exportInfo += " | 类别：" + category;
                }
            } else {
                exportInfo += " | 导出类型：全部数据";
            }
            exportInfo += " | 总记录数：" + medicineList.size();
            infoCell.setCellValue(exportInfo);
            sheet.addMergedRegion(new CellRangeAddress(1, 1, 0, headers.length - 1));

            // 写入输出流
            workbook.write(outputStream);

        } catch (Exception e) {
            e.printStackTrace();
            resp.setContentType("text/html;charset=UTF-8");
            resp.getWriter().write("导出失败：" + e.getMessage());
        }
    }
    // 可选的本地文件生成方法
    private void exportToLocalFile(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // 获取数据
        List<Medicine> medicineList = medicineDAO.getAllMedicinesForExport();

        // 1. 创建工作簿
        Workbook workbook = new XSSFWorkbook();

        // 2. 创建工作表
        Sheet sheet = workbook.createSheet("中药材信息");

        // 3. 创建行和单元格
        Row headerRow = sheet.createRow(0);
        String[] headers = {"ID", "名称", "类别", "规格", "单位", "单价", "库存"};

        for (int i = 0; i < headers.length; i++) {
            Cell cell = headerRow.createCell(i);
            cell.setCellValue(headers[i]);
        }

        // 4. 填充数据
        int rowNum = 1;
        for (Medicine medicine : medicineList) {
            Row row = sheet.createRow(rowNum++);
            row.createCell(0).setCellValue(medicine.getId());
            row.createCell(1).setCellValue(medicine.getName());
            row.createCell(2).setCellValue(medicine.getCategory());
            row.createCell(3).setCellValue(medicine.getSpecification());
            row.createCell(4).setCellValue(medicine.getUnit());
            row.createCell(5).setCellValue(medicine.getPrice() != null ? medicine.getPrice().doubleValue() : 0);
            row.createCell(6).setCellValue(medicine.getInventoryQuantity() != null ? medicine.getInventoryQuantity() : 0);
        }

        // 5. 在服务器本地生成文件
        String timestamp = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
        String fileName = "中药材导出_" + timestamp + ".xlsx";
        String filePath = req.getServletContext().getRealPath("/") + "temp/" + fileName;

        // 确保目录存在
        new File(req.getServletContext().getRealPath("/") + "temp/").mkdirs();

        try (FileOutputStream fileOut = new FileOutputStream(filePath)) {
            workbook.write(fileOut);
        }

        workbook.close();

        // 6. 将文件发送给客户端
        File file = new File(filePath);
        resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        resp.setHeader("Content-Disposition", "attachment;filename=" + URLEncoder.encode(fileName, "UTF-8"));
        resp.setContentLength((int) file.length());

        try (FileInputStream fileIn = new FileInputStream(file);
             OutputStream out = resp.getOutputStream()) {
            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = fileIn.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
    }
}