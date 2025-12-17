package com.medicine.servlet;

import com.medicine.dao.MedicineDAO;
import com.medicine.model.Medicine;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.sql.Date;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@WebServlet("/medicines")
public class MedicineServlet extends HttpServlet {
    private MedicineDAO medicineDAO = new MedicineDAO();

    // Excel导出功能
    private void exportExcel(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        System.out.println("=== 开始导出Excel ===");

        String exportType = req.getParameter("exportType"); // all:全部, filtered:筛选结果, selected:选中项
        String keyword = req.getParameter("keyword");
        String searchType = req.getParameter("searchType");
        String category = req.getParameter("category");
        String selectedIdsParam = req.getParameter("selectedIds");

        try {
            List<Medicine> medicineList = null;
            String exportDesc = "";

            // 根据导出类型获取数据
            if ("selected".equals(exportType) && selectedIdsParam != null && !selectedIdsParam.trim().isEmpty()) {
                // 导出选中的药材
                String[] idArray = selectedIdsParam.split(",");
                List<Long> selectedIds = new ArrayList<>();
                for (String idStr : idArray) {
                    try {
                        selectedIds.add(Long.parseLong(idStr.trim()));
                    } catch (NumberFormatException e) {
                        System.err.println("无效的ID: " + idStr);
                    }
                }

                System.out.println("导出选中的药材，ID列表: " + selectedIds);
                medicineList = medicineDAO.getMedicinesByIds(selectedIds);
                exportDesc = "选中药材 (" + selectedIds.size() + "项)";

            } else if ("filtered".equals(exportType) && (keyword != null || category != null)) {
                // 导出筛选结果
                System.out.println("导出筛选结果，关键词: " + keyword + ", 类别: " + category);
                medicineList = medicineDAO.getMedicinesForExport(keyword, searchType, category);
                exportDesc = "筛选结果";
                if (keyword != null && !keyword.isEmpty()) {
                    exportDesc += " (关键词: " + keyword + ")";
                }

            } else {
                // 导出全部数据
                System.out.println("导出全部药材数据");
                medicineList = medicineDAO.getAllMedicinesForExport();
                exportDesc = "全部药材";
            }

            System.out.println("获取到 " + (medicineList != null ? medicineList.size() : 0) + " 条数据");

            if (medicineList == null || medicineList.isEmpty()) {
                resp.setContentType("text/html;charset=UTF-8");
                resp.getWriter().write("没有数据可导出");
                return;
            }

            // 创建Excel工作簿
            Workbook workbook = new XSSFWorkbook();

            // 创建工作表
            Sheet sheet = workbook.createSheet("中药材信息");

            // 创建表头
            Row headerRow = sheet.createRow(0);
            String[] headers = {"ID", "药材名称", "类别", "规格", "单位", "单价(元)",
                    "生产日期", "有效期至", "供应商", "库存数量", "特性标签"};

            // 创建表头样式
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerFont.setFontHeightInPoints((short) 12);
            headerStyle.setFont(headerFont);
            headerStyle.setAlignment(HorizontalAlignment.CENTER);
            headerStyle.setFillForegroundColor(IndexedColors.LIGHT_GREEN.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setBorderBottom(BorderStyle.THIN);
            headerStyle.setBorderTop(BorderStyle.THIN);
            headerStyle.setBorderLeft(BorderStyle.THIN);
            headerStyle.setBorderRight(BorderStyle.THIN);

            // 设置表头单元格
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            // 填充数据
            int rowNum = 1;
            System.out.println("开始填充Excel数据...");

            for (Medicine medicine : medicineList) {
                Row row = sheet.createRow(rowNum++);

                // ID
                row.createCell(0).setCellValue(medicine.getId() != null ? medicine.getId() : 0);

                // 名称
                row.createCell(1).setCellValue(medicine.getName() != null ? medicine.getName() : "");

                // 类别
                row.createCell(2).setCellValue(medicine.getCategory() != null ? medicine.getCategory() : "");

                // 规格
                row.createCell(3).setCellValue(medicine.getSpecification() != null ? medicine.getSpecification() : "");

                // 单位
                row.createCell(4).setCellValue(medicine.getUnit() != null ? medicine.getUnit() : "");

                // 单价
                if (medicine.getPrice() != null) {
                    row.createCell(5).setCellValue(medicine.getPrice().doubleValue());
                } else {
                    row.createCell(5).setCellValue(0);
                }

                // 生产日期
                if (medicine.getProductionDate() != null) {
                    row.createCell(6).setCellValue(medicine.getProductionDate().toString());
                } else {
                    row.createCell(6).setCellValue("");
                }

                // 有效期至
                if (medicine.getExpiryDate() != null) {
                    row.createCell(7).setCellValue(medicine.getExpiryDate().toString());
                } else {
                    row.createCell(7).setCellValue("");
                }

                // 供应商
                row.createCell(8).setCellValue(medicine.getSupplier() != null ? medicine.getSupplier() : "");

                // 库存数量
                if (medicine.getInventoryQuantity() != null) {
                    row.createCell(9).setCellValue(medicine.getInventoryQuantity());
                } else {
                    row.createCell(9).setCellValue(0);
                }

                // 特性标签
                row.createCell(10).setCellValue(medicine.getTags() != null ? medicine.getTags() : "");
            }

            System.out.println("填充完成，共 " + (rowNum-1) + " 行数据");

            // 自动调整列宽
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            // 设置响应头
            resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            resp.setCharacterEncoding("UTF-8");

            // 生成文件名
            java.util.Date now = new java.util.Date();
            String fileName = "中药材信息_" + exportDesc + "_" +
                    new SimpleDateFormat("yyyyMMddHHmmss").format(now) + ".xlsx";
            fileName = URLEncoder.encode(fileName, "UTF-8");
            resp.setHeader("Content-Disposition", "attachment;filename=" + fileName);

            // 写入响应流
            try (OutputStream outputStream = resp.getOutputStream()) {
                workbook.write(outputStream);
                outputStream.flush();
                System.out.println("Excel导出成功！文件名：" + fileName);
            }

            // 关闭工作簿
            workbook.close();

        } catch (Exception e) {
            System.err.println("导出Excel失败: " + e.getMessage());
            e.printStackTrace();
            resp.setContentType("text/html;charset=UTF-8");
            resp.getWriter().write("导出失败：" + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");

        // 如果是导出请求
        if ("export".equals(action)) {
            exportExcel(req, resp);
            return;
        }
        
        String pageParam = req.getParameter("page");
        String keyword = req.getParameter("keyword");
        String searchType = req.getParameter("searchType");
        String category = req.getParameter("category");

        // 获取传递过来的已选择ID（用于页面跳转时保持选择）
        String selectedIdsParam = req.getParameter("selectedIds");

        int page = 1;
        int pageSize = 10;

        if (pageParam != null && !pageParam.isEmpty()) {
            try {
                page = Integer.parseInt(pageParam);
                if (page < 1) page = 1;
            } catch (NumberFormatException e) {
                page = 1;
            }
        }

        int totalMedicines = medicineDAO.getTotalMedicines(keyword, searchType, category);
        int totalPages = (int) Math.ceil((double) totalMedicines / pageSize);

        if (page > totalPages && totalPages > 0) {
            page = totalPages;
        }

        List<Medicine> medicineList = medicineDAO.getMedicinesWithPagination(page, pageSize, keyword, searchType, category);
        List<String> categories = medicineDAO.getAllCategories();

        req.setAttribute("medicineList", medicineList);
        req.setAttribute("categories", categories);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("keyword", keyword);
        req.setAttribute("searchType", searchType);
        req.setAttribute("selectedCategory", category);
        req.setAttribute("totalMedicines", totalMedicines);

        // 传递已选择的ID到页面（用于回显）
        if (selectedIdsParam != null && !selectedIdsParam.isEmpty()) {
            req.setAttribute("preselectedIds", selectedIdsParam);
        }

        req.getRequestDispatcher("/WEB-INF/views/medicine/medicine_list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            Medicine medicine = new Medicine();
            medicine.setName(req.getParameter("name"));
            medicine.setCategory(req.getParameter("category"));
            medicine.setSpecification(req.getParameter("specification"));
            medicine.setUnit(req.getParameter("unit"));

            String priceStr = req.getParameter("price");
            medicine.setPrice(priceStr != null && !priceStr.isEmpty() ? new BigDecimal(priceStr) : BigDecimal.ZERO);

            String prodDateStr = req.getParameter("productionDate");
            medicine.setProductionDate(prodDateStr != null && !prodDateStr.isEmpty() ? Date.valueOf(prodDateStr) : null);

            String expiryDateStr = req.getParameter("expiryDate");
            medicine.setExpiryDate(expiryDateStr != null && !expiryDateStr.isEmpty() ? Date.valueOf(expiryDateStr) : null);

            medicine.setSupplier(req.getParameter("supplier"));
            medicine.setTags(req.getParameter("tags"));

            Long newMedicineId = medicineDAO.addMedicine(medicine);
            if (newMedicineId != null && newMedicineId > 0) {
                req.getSession().setAttribute("successMessage", "药品信息添加成功！");
            } else {
                req.getSession().setAttribute("errorMessage", "药品信息添加失败！");
            }
        } catch (IllegalArgumentException e) {
            req.getSession().setAttribute("errorMessage", "添加失败：日期格式错误（需为yyyy-MM-dd）！");
        } catch (Exception e) {
            e.printStackTrace();
            req.getSession().setAttribute("errorMessage", "添加失败：" + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/medicines");
    }
}