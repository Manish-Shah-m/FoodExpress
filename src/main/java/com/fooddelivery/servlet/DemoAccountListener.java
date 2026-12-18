package com.fooddelivery.servlet;

import com.fooddelivery.dao.UserDAO;
import com.fooddelivery.model.User;
import com.fooddelivery.util.PasswordUtil;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebListener
public class DemoAccountListener implements ServletContextListener {
    private static final Logger LOGGER = Logger.getLogger(DemoAccountListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try {
            UserDAO dao = new UserDAO();
            if (dao.findByEmail("demo.customer@foodmind.demo") == null) {
                User user = new User();
                user.setFullName("AI - Customer");
                user.setEmail("demo.customer@foodmind.demo");
                user.setPhone("");
                user.setPasswordHash(PasswordUtil.hash("FoodMind@123"));
                user.setRole("CUSTOMER");
                user.setAccountStatus("ACTIVE");
                dao.register(user);
            }
        } catch (RuntimeException e) {
            LOGGER.log(Level.WARNING,
                    "Demo customer account was not seeded; verify database access and apply the customer migration.", e);
        }
    }
}
