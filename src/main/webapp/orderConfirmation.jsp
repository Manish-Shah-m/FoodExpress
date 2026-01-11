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
    <style>
        .confirmation-section {
            padding: 64px 0 96px;
        }
        .confirmation-box {
            max-width: 800px;
            margin: 0 auto;
            background: #FFFFFF;
            padding: 48px;
            border-radius: 12px;
            border: 1px solid #E9ECEF;
            text-align: center;
        }
        .success-icon {
            width: 80px;
            height: 80px;
            background: #28A745;
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 24px;
        }
        .confirmation-box h1 {
            font-size: 32px;
            font-weight: 600;
            color: #28A745;
            margin-bottom: 12px;
        }
        .order-details,
        .order-items {
            margin: 40px 0;
            text-align: left;
        }
        .order-details h2,
        .order-items h2 {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 1px solid #E9ECEF;
        }
        .details-table {
            width: 100%;
        }
        .details-table tr td {
            padding: 12px 0;
            border-bottom: 1px solid #F8F9FA;
        }
        .details-table tr td:first-child {
            font-weight: 600;
            color: #4A4A4A;
            width: 40%;
        }
        .items-table {
            width: 100%;
            border-collapse: collapse;
        }
        .items-table thead {
            background: #F8F9FA;
        }
        .items-table th,
        .items-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #E9ECEF;
        }
        .items-table tfoot {
            background: #F8F9FA;
        }
        .items-table tfoot td {
            font-weight: 600;
            font-size: 18px;
        }
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            background: #FFC107;
            color: #1A1A1A;
            border-radius: 9999px;
            font-size: 12px;
            font-weight: 600;
        }
    </style>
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
                <a href="<%= request.getContextPath() %>/">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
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
            <div class="confirmation-box">
                <div class="success-icon" aria-hidden="true">
                    <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
                        <polyline points="20 6 9 17 4 12"></polyline>
                    </svg>
                </div>

                <h1>Order Placed Successfully!</h1>
                <p style="font-size: 16px; color: #6C757D; margin-bottom: 40px;">
                    Thank you for your order. We'll deliver it to you soon.
                </p>

                <!-- Order Details -->
                <div class="order-details">
                    <h2>Order Information</h2>
                    <table class="details-table">
                        <tr>
                            <td>Order Number</td>
                            <td>#<%= order.getOrderId() %></td>
                        </tr>
                        <tr>
                            <td>Customer Name</td>
                            <td><%= order.getCustomerName() %></td>
                        </tr>
                        <tr>
                            <td>Phone Number</td>
                            <td><%= order.getPhone() %></td>
                        </tr>
                        <tr>
                            <td>Delivery Address</td>
                            <td><%= order.getAddress() %></td>
                        </tr>
                        <tr>
                            <td>Payment Method</td>
                            <td><%= order.getPaymentMethod() %></td>
                        </tr>
                        <tr>
                            <td>Order Date</td>
                            <td><%= order.getOrderDate() %></td>
                        </tr>
                        <tr>
                            <td>Status</td>
                            <td><span class="status-badge"><%= order.getStatus() %></span></td>
                        </tr>
                    </table>
                </div>

                <!-- Order Items -->
                <div class="order-items">
                    <h2>Order Items</h2>
                    <table class="items-table">
                        <thead>
                        <tr>
                            <th>Item</th>
                            <th>Quantity</th>
                            <th>Price</th>
                            <th>Subtotal</th>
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
                        <tfoot>
                        <tr>
                            <td colspan="3" class="text-right">Total Amount</td>
                            <td style="color: #FF6B35;">NPR <%= order.getTotalPrice() %></td>
                        </tr>
                        </tfoot>
                    </table>
                </div>

                <a href="<%= request.getContextPath() %>/" class="btn btn-primary btn-lg" style="margin-top: 32px;">
                    <span>Continue Shopping</span>
                </a>
            </div>
        </div>
    </section>
</main>

<!-- ==================== FOOTER ==================== -->
<footer class="footer" role="contentinfo">
    <div class="container">
        <p>&copy; 2024 FoodExpress. All rights reserved.</p>
        <p>Fresh food, delivered with care</p>
    </div>
</footer>
</body>
</html>