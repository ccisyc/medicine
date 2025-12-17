package com.medicine.servlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session != null) {
            String username = (String) session.getAttribute("username");
            if (username != null) {
                System.out.println("用户注销: " + username);
            }
            // ⭐ 核心：只做这一句
            session.invalidate();
        }

        resp.sendRedirect(req.getContextPath() + "/login?msg=" +
                URLEncoder.encode("已成功退出登录", "UTF-8"));
    }
}
