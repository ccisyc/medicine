package com.medicine.servlet;

import com.medicine.dao.UserDAO;
import com.medicine.model.User;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        System.out.println("访问注册页面");
        resp.setContentType("text/html;charset=UTF-8");
        req.setCharacterEncoding("UTF-8");
        req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setCharacterEncoding("UTF-8");
            resp.setContentType("text/html;charset=UTF-8");

            String username = req.getParameter("username");
            String password = req.getParameter("password");
            String role = req.getParameter("role") == null ? "user" : req.getParameter("role");

            System.out.println("注册尝试 - 用户名: " + username + ", 角色: " + role);

            if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                req.setAttribute("error", "用户名/密码不能为空");
                req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
                return;
            }

            if (userDAO.existsByUsername(username)) {
                req.setAttribute("error", "用户名已存在");
                req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
                return;
            }

            String hashed = BCrypt.hashpw(password, BCrypt.gensalt(12));
            User u = new User();
            u.setUsername(username);
            u.setPassword(hashed);
            u.setRole(role);
            userDAO.save(u);

            System.out.println("注册成功: " + username);
            resp.sendRedirect(req.getContextPath() + "/login?registered=1");

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "系统错误: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
        }
    }
}