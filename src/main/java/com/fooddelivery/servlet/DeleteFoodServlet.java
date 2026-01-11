package com.fooddelivery.servlet;

import com.fooddelivery.dao.FoodItemDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/deleteFood")
public class DeleteFoodServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(DeleteFoodServlet.class.getName());
    private FoodItemDAO foodItemDAO;

    @Override
    public void init() throws ServletException {
        foodItemDAO = new FoodItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            response.sendRedirect("adminLogin.jsp");
            return;
        }

        try {
            int itemId = Integer.parseInt(request.getParameter("id"));
            boolean success = foodItemDAO.deleteFoodItem(itemId);

            if (success) {
                request.setAttribute("success", "Food item deleted successfully");
            } else {
                request.setAttribute("error", "Failed to delete food item");
            }

        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid item ID");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error deleting food item", e);
            request.setAttribute("error", "Error: " + e.getMessage());
        }

        request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}