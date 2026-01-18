<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.math.BigDecimal" %>
<%@ page import="com.fooddelivery.dao.OrderDAO" %>
<%@ page import="com.fooddelivery.model.Order, com.fooddelivery.model.OrderDetail" %>
<%
    Integer lastOrderId = (Integer) session.getAttribute("lastOrderId");

    if (lastOrderId == null) {
        response.sendRedirect(request.getContextPath() + "/");
        return;
    }

    OrderDAO orderDAO = new OrderDAO();
    Order order = orderDAO.getOrderById(lastOrderId);
    List<OrderDetail> orderDetails = orderDAO.getOrderDetails(lastOrderId);

    if (order == null) {
        response.sendRedirect(request.getContextPath() + "/");
        return;
    }

    // Clear the order ID from session after displaying
    session.removeAttribute("lastOrderId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="description" content="Order confirmation and details.">
    <title>Order Confirmed - FoodExpress</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

<!-- ==================== NAVIGATION ==================== -->
<nav class="navbar" role="navigation" aria-label="Main navigation">
    <div class="container">
        <div class="nav-brand">
            <a href="<%= request.getContextPath() %>/" aria-label="FoodExpress Home">
                <h2>FoodExpress</h2>
            </a>
        </div>

        <ul class="nav-menu">
            <li>
                <a href="<%= request.getContextPath() %>/" class="nav-link">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                        <polyline points="9 22 9 12 15 12 15 22"></polyline>
                    </svg>
                    <span>Home</span>
                </a>
            </li>
        </ul>
    </div>
</nav>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <section class="confirmation-section">
        <div class="container">
            <div class="confirmation-container">
                <div class="success-header">
                    <div class="success-icon" aria-hidden="true">
                        <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="20 6 9 17 4 12"></polyline>
                        </svg>
                    </div>
                    <h1>Order Placed Successfully!</h1>
                    <p class="success-message">Thank you for your order. We'll deliver it to you soon.</p>
                </div>

                <!-- Order Details -->
                <div class="order-details-section">
                    <h2 class="section-heading">Order Information</h2>
                    <div class="details-grid">
                        <div class="detail-item">
                            <span class="detail-label">Order Number</span>
                            <span class="detail-value">#<%= order.getOrderId() %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Customer Name</span>
                            <span class="detail-value"><%= order.getCustomerName() %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Phone Number</span>
                            <span class="detail-value"><%= order.getPhone() %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Delivery Address</span>
                            <span class="detail-value"><%= order.getAddress() %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Payment Method</span>
                            <span class="detail-value"><%= order.getPaymentMethod() %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Order Date</span>
                            <span class="detail-value"><%= order.getOrderDate() %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Status</span>
                            <span class="status-badge"><%= order.getStatus() %></span>
                        </div>
                    </div>
                </div>

                <!-- Order Items -->
                <div class="order-items-section">
                    <h2 class="section-heading">Order Items</h2>
                    <table class="order-table">
                        <thead>
                        <tr>
                            <th scope="col">Item</th>
                            <th scope="col">Quantity</th>
                            <th scope="col">Price</th>
                            <th scope="col">Subtotal</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% for (OrderDetail detail : orderDetails) { %>
                        <tr>
                            <td><%= detail.getItemName() %></td>
                            <td><%= detail.getQuantity() %></td>
                            <td>NPR <%= detail.getPrice() %></td>
                            <td>NPR <%= detail.getPrice().multiply(new BigDecimal(detail.getQuantity())) %></td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>

                    <div class="order-total">
                        <span class="total-label">Total Amount</span>
                        <span class="total-amount">NPR <%= order.getTotalPrice() %></span>
                    </div>
                </div>

                <div class="confirmation-actions">
                    <a href="<%= request.getContextPath() %>/" class="btn btn-primary btn-lg">
                        <span>Continue Shopping</span>
                    </a>
                </div>
            </div>
        </div>
    </section>
</main>

<!-- ==================== FOOTER ==================== -->
<footer class="footer" role="contentinfo">
    <div class="container">
        <div class="footer-content">
            <div class="footer-brand">
                <h3>FoodExpress</h3>
                <p>Fresh food, delivered with care</p>
            </div>
            <div class="footer-links">
                <a href="#">About</a>
                <a href="#">Contact</a>
                <a href="#">Privacy</a>
                <a href="#">Terms</a>
            </div>
        </div>
        <div class="footer-bottom">
            <p>&copy; 2024 FoodExpress. All rights reserved.</p>
        </div>
    </div>
</footer>
</body>
</html>