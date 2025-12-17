package com.medicine.servlet;

import com.medicine.dao.MedicineDAO;
import com.medicine.model.Medicine;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Calendar;
import java.util.Date;

@WebServlet("/medicine/detail")
public class MedicineDetailServlet extends HttpServlet {
    private MedicineDAO medicineDAO = new MedicineDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String id = req.getParameter("id");

        if (id != null && !id.isEmpty()) {
            try {
                Long medicineId = Long.parseLong(id);
                Medicine medicine = medicineDAO.getMedicineById(medicineId);

                if (medicine != null) {
                    // 计算30天后的日期，用于判断是否即将过期
                    Calendar calendar = Calendar.getInstance();
                    calendar.add(Calendar.DAY_OF_YEAR, 30);
                    Date thirtyDaysLater = calendar.getTime();

                    req.setAttribute("medicine", medicine);
                    req.setAttribute("thirtyDaysLater", thirtyDaysLater);
                    req.getRequestDispatcher("/WEB-INF/views/medicine/medicine_detail.jsp").forward(req, resp);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/medicines");
                }
            } catch (NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/medicines");
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/medicines");
        }
    }
}