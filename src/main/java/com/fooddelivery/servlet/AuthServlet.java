package com.fooddelivery.servlet;

import com.fooddelivery.dao.UserDAO;
import com.fooddelivery.dao.CartDAO;
import com.fooddelivery.model.User;
import com.fooddelivery.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.Locale;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(urlPatterns = {"/auth"})
public class AuthServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AuthServlet.class.getName());
    private final UserDAO userDAO = new UserDAO();
    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("register".equals(action)) register(req, resp);
        else if ("login".equals(action)) login(req, resp);
        else if ("logout".equals(action)) logout(req, resp);
        else if ("profile".equals(action)) updateProfile(req, resp);
        else if ("password".equals(action)) changePassword(req, resp);
        else resp.sendRedirect(req.getContextPath() + "/");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("logout".equals(req.getParameter("action"))) logout(req, resp);
        else resp.sendRedirect(req.getContextPath() + "/");
    }

    private void register(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String name = trim(req.getParameter("fullName"));
        String email = trim(req.getParameter("email")).toLowerCase(Locale.ROOT);
        String phone = trim(req.getParameter("phone"));
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirmPassword");

        if (name.isEmpty() || email.isEmpty() || phone.isEmpty() || password == null) {
            forwardAuth(req, resp, "All fields are required.", "register");
            return;
        }
        if (!email.matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            forwardAuth(req, resp, "Enter a valid email address.", "register");
            return;
        }
        if (!PasswordUtil.isStrong(password)) {
            forwardAuth(req, resp, "Password must be at least 8 characters with uppercase, lowercase and a number.", "register");
            return;
        }
        if (!password.equals(confirm)) {
            forwardAuth(req, resp, "Passwords do not match.", "register");
            return;
        }
        try {
            if (userDAO.emailExists(email)) {
                forwardAuth(req, resp, "An account already exists for this email.", "register");
                return;
            }

            User user = new User();
            user.setFullName(name);
            user.setEmail(email);
            user.setPhone(phone);
            user.setPasswordHash(PasswordUtil.hash(password));
            user.setRole("CUSTOMER");
            user.setAccountStatus("ACTIVE");
            int id = userDAO.register(user);
            if (id <= 0) {
                forwardAuth(req, resp, "Registration could not be completed.", "register");
                return;
            }
            user.setUserId(id);
            createSession(req, user);
            resp.sendRedirect(req.getContextPath() + "/");
        } catch (RuntimeException e) {
            LOGGER.log(Level.SEVERE, "Customer registration failed", e);
            forwardAuth(req, resp,
                    "Customer registration is unavailable because the database schema is not ready. " +
                            "In phpMyAdmin, select food_delivery_db and import sql/migration_customer_ai.sql, then retry.",
                    "register");
        }
    }

    private void login(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = trim(req.getParameter("email")).toLowerCase(Locale.ROOT);
        String password = req.getParameter("password");
        try {
            User user = userDAO.findByEmail(email);
            if (user == null || !"ACTIVE".equalsIgnoreCase(user.getAccountStatus()) ||
                    !PasswordUtil.verify(password == null ? "" : password, user.getPasswordHash())) {
                forwardAuth(req, resp, "Invalid email or password.", "login");
                return;
            }
            createSession(req, user);
            String redirect = req.getParameter("redirect");
            resp.sendRedirect(getLoginRedirect(req.getContextPath(), redirect));
        } catch (RuntimeException e) {
            LOGGER.log(Level.SEVERE, "Customer sign-in failed while reading account data", e);
            forwardAuth(req, resp, "Sign-in is temporarily unavailable.", "login");
        }
    }

    private void createSession(HttpServletRequest req, User user) {
        HttpSession session = req.getSession(false);
        String accountCartKey = "user:" + user.getUserId();
        String cartKey = accountCartKey;
        if (session != null) {
            Object existingCartKey = session.getAttribute("cartKey");
            String guestCartKey = existingCartKey instanceof String
                    ? (String) existingCartKey : session.getId();
            if (!guestCartKey.startsWith("user:") && !guestCartKey.equals(accountCartKey)) {
                if (!cartDAO.moveGuestCartToAccount(guestCartKey, accountCartKey, user.getUserId())) {
                    cartKey = guestCartKey;
                }
            }
            session.invalidate();
        }
        session = req.getSession(true);
        session.setAttribute("customer", user);
        session.setAttribute("customerId", user.getUserId());
        session.setAttribute("cartKey", cartKey);
        session.setMaxInactiveInterval(30 * 60);
    }

    static String getLoginRedirect(String contextPath, String redirect) {
        if (redirect == null || !redirect.startsWith("/") || redirect.startsWith("//")
                || redirect.indexOf('\r') >= 0 || redirect.indexOf('\n') >= 0) {
            redirect = "/";
        } else if (!contextPath.isEmpty()
                && (redirect.equals(contextPath) || redirect.startsWith(contextPath + "/"))) {
            redirect = redirect.substring(contextPath.length());
            if (redirect.isEmpty()) {
                redirect = "/";
            }
        }
        return contextPath + redirect;
    }

    private void logout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) session.invalidate();
        resp.sendRedirect(req.getContextPath() + "/");
    }

    private void updateProfile(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer id = (Integer) req.getSession().getAttribute("customerId");
        if (id == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        String name = trim(req.getParameter("fullName"));
        String phone = trim(req.getParameter("phone"));
        if (name.isEmpty()) {
            req.setAttribute("error", "Full name is required.");
            req.getRequestDispatcher("/profile.jsp").forward(req, resp);
            return;
        }
        userDAO.updateProfile(id, name, phone);
        User user = userDAO.findById(id);
        req.getSession().setAttribute("customer", user);
        resp.sendRedirect(req.getContextPath() + "/profile.jsp?updated=true");
    }

    private void changePassword(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer id = (Integer) req.getSession().getAttribute("customerId");
        if (id == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        User user = userDAO.findById(id);
        String current = req.getParameter("currentPassword");
        String next = req.getParameter("newPassword");
        String confirm = req.getParameter("confirmPassword");
        if (!PasswordUtil.verify(current == null ? "" : current, user.getPasswordHash())) {
            req.setAttribute("error", "Current password is incorrect.");
        } else if (!PasswordUtil.isStrong(next)) {
            req.setAttribute("error", "New password must be at least 8 characters with uppercase, lowercase and a number.");
        } else if (!next.equals(confirm)) {
            req.setAttribute("error", "New passwords do not match.");
        } else {
            userDAO.updatePassword(id, PasswordUtil.hash(next));
            req.setAttribute("success", "Password changed successfully.");
        }
        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }

    private void forwardAuth(HttpServletRequest req, HttpServletResponse resp, String error, String mode)
            throws ServletException, IOException {
        req.setAttribute("error", error);
        req.setAttribute("authMode", mode);
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    private String trim(String value) { return value == null ? "" : value.trim(); }
}
