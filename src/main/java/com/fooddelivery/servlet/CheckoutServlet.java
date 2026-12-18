package com.fooddelivery.servlet;

import com.fooddelivery.dao.CartDAO;
import com.fooddelivery.dao.OrderDAO;
import com.fooddelivery.model.Cart;
import com.fooddelivery.model.Order;
import com.fooddelivery.model.OrderDetail;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private CartDAO cartDAO;
    private OrderDAO orderDAO;

    @Override
    public void init() throws ServletException {
        cartDAO = new CartDAO();
        orderDAO = new OrderDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Prevent caching
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        try {
            String customerName = request.getParameter("customerName");
            String address = request.getParameter("address");
            String phone = request.getParameter("phone");
            String paymentMethod = request.getParameter("paymentMethod");

            // Validate inputs
            if (isNullOrEmpty(customerName) || isNullOrEmpty(address) ||
                    isNullOrEmpty(phone) || isNullOrEmpty(paymentMethod)) {
                request.setAttribute("error", "All fields are required");
                request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                return;
            }

            HttpSession session = request.getSession(true);
            String sessionId = getCartKey(session);

            List<Cart> cartItems = cartDAO.getCartItems(sessionId);

            if (cartItems.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/cart.jsp");
                return;
            }

            // Calculate total
            BigDecimal totalPrice = BigDecimal.ZERO;
            for (Cart item : cartItems) {
                if (item.getSubtotal() != null) {
                    totalPrice = totalPrice.add(item.getSubtotal());
                }
            }

            // Create order
            Order order = new Order(customerName, address, phone, totalPrice, paymentMethod);

            // Create order details
            List<OrderDetail> orderDetails = new ArrayList<>();
            for (Cart item : cartItems) {
                OrderDetail detail = new OrderDetail(0, item.getItemId(), item.getQuantity(), item.getItemPrice());
                orderDetails.add(detail);
            }

            // Save order
            Integer customerId = (Integer) session.getAttribute("customerId");
            int orderId = customerId == null
                    ? orderDAO.createOrder(order, orderDetails)
                    : orderDAO.createOrder(order, orderDetails, customerId);

            if (orderId > 0) {
                // Clear cart
                cartDAO.clearCart(sessionId);

                // Store order ID in session
                session.setAttribute("lastOrderId", orderId);

                // Redirect to confirmation page
                response.sendRedirect(request.getContextPath() + "/orderConfirmation.jsp");
            } else {
                request.setAttribute("error", "Failed to place order. Please try again.");
                request.getRequestDispatcher("/checkout.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred: " + e.getMessage());
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/checkout.jsp");
    }

    private boolean isNullOrEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }

    private String getCartKey(HttpSession session) {
        Object key = session.getAttribute("cartKey");
        return key instanceof String ? (String) key : session.getId();
    }
}