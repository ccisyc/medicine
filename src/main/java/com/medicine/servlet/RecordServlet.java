package com.medicine.servlet;

import com.medicine.dao.OperationRecordDAO;
import com.medicine.model.OperationRecord;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/records")
public class RecordServlet extends HttpServlet {
    private OperationRecordDAO recordDAO = new OperationRecordDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pageParam = req.getParameter("page");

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

        // 计算总记录数和总页数
        int totalRecords = recordDAO.getTotalRecords();
        int totalPages = (int) Math.ceil((double) totalRecords / pageSize);

        // 获取当前页数据
        List<OperationRecord> records = recordDAO.getRecordsWithPagination(page, pageSize);

        req.setAttribute("records", records);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalRecords", totalRecords);

        req.getRequestDispatcher("/WEB-INF/views/record/record_list.jsp").forward(req, resp);
    }
}