package com.medicine.servlet;

import com.medicine.dao.UserDAO;
import com.medicine.listener.SessionManager;
import com.medicine.model.User;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        try {
            User user = userDAO.findByUsername(username);

            if (user == null || !BCrypt.checkpw(password, user.getPassword())) {
                resp.sendRedirect(req.getContextPath() + "/login?error=" +
                        URLEncoder.encode("用户名或密码错误", "UTF-8"));
                return;
            }

            // 登录成功
            HttpSession session = req.getSession(true);
            session.setAttribute("userId", user.getId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role", user.getRole());
            session.setMaxInactiveInterval(30 * 60);

            // ⭐ 单点登录核心
            SessionManager.bindUserSession(username, session);

            resp.sendRedirect(req.getContextPath() + "/");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/login?error=" +
                    URLEncoder.encode("系统异常，请稍后再试", "UTF-8"));
        }
    }
}
