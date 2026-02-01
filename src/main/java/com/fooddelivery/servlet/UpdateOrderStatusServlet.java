package com.fooddelivery.servlet;

import com.fooddelivery.dao.OrderDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/updateOrderStatus")
public class UpdateOrderStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private OrderDAO orderDAO;

    @Override
    public void init() {
        orderDAO = new OrderDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if admin is logged in
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            response.sendRedirect(request.getContextPath() + "/adminLogin.jsp");
            return;
        }

        try {
            // Get parameters
            String orderIdStr = request.getParameter("orderId");
            String newStatus = request.getParameter("status");

            // Validate parameters
            if (orderIdStr == null || orderIdStr.trim().isEmpty() ||
                    newStatus == null || newStatus.trim().isEmpty()) {
                request.setAttribute("error", "Invalid order ID or status");
                request.getRequestDispatcher("/adminDashboard.jsp").forward(request, response);
                return;
            }

            int orderId = Integer.parseInt(orderIdStr);

            // Validate status value
            if (!isValidStatus(newStatus)) {
                request.setAttribute("error", "Invalid status value");
                request.getRequestDispatcher("/adminDashboard.jsp").forward(request, response);
                return;
            }

            // Update order status
            boolean updated = orderDAO.updateOrderStatus(orderId, newStatus);

            if (updated) {
                request.setAttribute("success", "Order #" + orderId + " status updated to " + newStatus);
            } else {
                request.setAttribute("error", "Failed to update order status");
            }

        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid order ID format");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred while updating order status");
        }

        // Forward back to admin dashboard
        request.getRequestDispatcher("/adminDashboard.jsp").forward(request, response);
    }

    /**
     * Validates if the status is one of the allowed values
     */
    private boolean isValidStatus(String status) {
        return status.equals("Pending") ||
                status.equals("Dispatched") ||
                status.equals("Cancelled");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect GET requests to POST
        response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
    }
}
