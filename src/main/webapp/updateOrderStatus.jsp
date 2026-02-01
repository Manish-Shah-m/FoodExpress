<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.fooddelivery.dao.OrderDAO" %>
<%
    // Check admin session
    if (session.getAttribute("admin") == null) {
        response.sendRedirect(request.getContextPath() + "/adminLogin.jsp");
        return;
    }

    String orderIdStr = request.getParameter("orderId");
    String newStatus = request.getParameter("status");
    String message = "";
    String messageType = "";

    if (orderIdStr != null && !orderIdStr.trim().isEmpty() &&
            newStatus != null && !newStatus.trim().isEmpty()) {

        try {
            int orderId = Integer.parseInt(orderIdStr);

            // Validate status - only allow Pending, Dispatched, Cancelled
            if (newStatus.equals("Pending") ||
                    newStatus.equals("Dispatched") ||
                    newStatus.equals("Cancelled")) {

                // Update order status
                OrderDAO orderDAO = new OrderDAO();
                boolean updated = orderDAO.updateOrderStatus(orderId, newStatus);

                if (updated) {
                    message = "Order #" + orderId + " status updated to " + newStatus;
                    messageType = "success";
                } else {
                    message = "Failed to update order status. Please try again.";
                    messageType = "error";
                }

            } else {
                message = "Invalid status value. Only Pending, Dispatched, or Cancelled allowed.";
                messageType = "error";
            }

        } catch (NumberFormatException e) {
            message = "Invalid order ID format.";
            messageType = "error";
        } catch (Exception e) {
            message = "An error occurred while updating order status: " + e.getMessage();
            messageType = "error";
            e.printStackTrace();
        }

    } else {
        message = "Missing order ID or status value.";
        messageType = "error";
    }

    // Set attributes for dashboard to display
    if (!message.isEmpty()) {
        request.setAttribute(messageType, message);
    }

    // Forward back to admin dashboard
    request.getRequestDispatcher("/adminDashboard.jsp").forward(request, response);
%>
