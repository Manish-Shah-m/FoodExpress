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
    BigDecimal itemsSubtotal = BigDecimal.ZERO;
    for (OrderDetail detail : orderDetails) {
        itemsSubtotal = itemsSubtotal.add(detail.getPrice().multiply(BigDecimal.valueOf(detail.getQuantity())));
    }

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
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        :root {
            --clr-dark: #1a1a1a;
            --clr-charcoal: #2d2d2d;
            --clr-cream: #f8f5f0;
            --clr-warm-white: #fefdfb;
            --clr-stone: #e8e3da;
            --clr-terracotta: #d4613a;
            --clr-rust: #b34828;
            --clr-clay: #8b3a21;
            --clr-sage: #7a8b74;
            --clr-olive: #5a6650;
            --clr-text: #2d2d2d;
            --clr-text-soft: #6b6b6b;
            --clr-text-lighter: #9a9a9a;

            --ff-display: 'Playfair Display', Georgia, serif;
            --ff-sans: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;

            --shadow-soft: 0 2px 8px rgba(0, 0, 0, 0.06);
            --shadow-medium: 0 4px 16px rgba(0, 0, 0, 0.08);
            --shadow-card: 0 1px 2px rgba(0, 0, 0, 0.04), 0 4px 12px rgba(0, 0, 0, 0.04);
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            font-family: var(--ff-sans);
            font-size: 16px;
            line-height: 1.65;
            color: var(--clr-text);
            background-color: var(--clr-warm-white);
            -webkit-font-smoothing: antialiased;
            -moz-osx-font-smoothing: grayscale;
        }

        .container {
            width: 100%;
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 32px;
        }

        /* ========== NAVBAR ========== */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            z-index: 1000;
            background: rgba(254, 253, 251, 0.85);
            backdrop-filter: blur(20px) saturate(180%);
            -webkit-backdrop-filter: blur(20px) saturate(180%);
            border-bottom: 1px solid rgba(212, 97, 58, 0.08);
        }

        .navbar .container {
            display: flex;
            align-items: center;
            justify-content: space-between;
            height: 72px;
        }

        .nav-brand a {
            text-decoration: none;
            color: var(--clr-dark);
        }

        .nav-brand h2 {
            font-family: var(--ff-display);
            font-size: 22px;
            font-weight: 600;
            letter-spacing: -0.3px;
        }

        .nav-menu {
            display: flex;
            align-items: center;
            gap: 8px;
            list-style: none;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            font-size: 15px;
            font-weight: 500;
            color: var(--clr-text-soft);
            text-decoration: none;
            border-radius: 10px;
            transition: all 180ms cubic-bezier(0.4, 0, 0.2, 1);
        }

        .nav-link:hover {
            color: var(--clr-dark);
            background: var(--clr-stone);
        }

        .nav-link svg {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
        }

        /* ========== MAIN CONTENT ========== */
        main {
            padding-top: 72px;
            min-height: 100vh;
            background: var(--clr-warm-white);
        }

        .confirmation-section {
            padding: 64px 0 100px;
        }

        .confirmation-container {
            max-width: 900px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            overflow: hidden;
            animation: fadeIn 0.5s ease;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* ========== SUCCESS HEADER ========== */
        .success-header {
            text-align: center;
            padding: 48px 32px;
            background: linear-gradient(135deg, var(--clr-cream) 0%, var(--clr-warm-white) 100%);
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .success-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 80px;
            height: 80px;
            margin: 0 auto 24px;
            background: var(--clr-sage);
            border-radius: 50%;
            animation: scaleIn 0.5s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        @keyframes scaleIn {
            from {
                opacity: 0;
                transform: scale(0.5);
            }
            to {
                opacity: 1;
                transform: scale(1);
            }
        }

        .success-icon svg {
            width: 40px;
            height: 40px;
            color: #fff;
        }

        .success-header h1 {
            font-family: var(--ff-display);
            font-size: 32px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.02em;
            margin-bottom: 12px;
        }

        .success-message {
            font-size: 16px;
            color: var(--clr-text-soft);
        }

        /* ========== ORDER DETAILS ========== */
        .order-details-section,
        .order-items-section {
            padding: 40px 32px;
        }

        .order-details-section {
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .section-heading {
            font-family: var(--ff-display);
            font-size: 22px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
            margin-bottom: 24px;
        }

        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 24px;
        }

        .detail-item {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .detail-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--clr-text-soft);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .detail-value {
            font-size: 15px;
            font-weight: 500;
            color: var(--clr-dark);
        }

        .status-badge {
            display: inline-block;
            padding: 6px 14px;
            font-size: 12px;
            font-weight: 600;
            color: #d97706;
            background: #fef3c7;
            border-radius: 20px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        /* ========== ORDER TABLE ========== */
        .order-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 24px;
        }

        .order-table thead {
            background: var(--clr-cream);
        }

        .order-table th {
            padding: 14px 16px;
            font-size: 12px;
            font-weight: 600;
            color: var(--clr-text-soft);
            text-align: left;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .order-table td {
            padding: 16px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
            font-size: 15px;
            color: var(--clr-text);
        }

        .order-table tbody tr:last-child td {
            border-bottom: none;
        }

        .order-total {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 24px;
            background: var(--clr-cream);
            border-radius: 12px;
        }

        .order-total .total-label {
            font-size: 16px;
            font-weight: 600;
            color: var(--clr-dark);
        }

        .order-total .total-amount {
            font-family: var(--ff-display);
            font-size: 28px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        .order-breakdown {
            display: flex;
            flex-direction: column;
            gap: 4px;
            margin-top: 16px;
        }

        .order-breakdown .order-total {
            padding: 12px 24px;
            background: transparent;
        }

        .order-breakdown .total-label {
            font-size: 15px;
            font-weight: 500;
            color: var(--clr-text-soft);
        }

        /* ========== CONFIRMATION ACTIONS ========== */
        .confirmation-actions {
            padding: 32px;
            background: var(--clr-cream);
            border-top: 1px solid rgba(0, 0, 0, 0.06);
            text-align: center;
        }

        /* ========== BUTTONS ========== */
        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            padding: 16px 32px;
            font-family: inherit;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
            border: none;
            border-radius: 14px;
            cursor: pointer;
            transition: all 200ms ease;
            white-space: nowrap;
        }

        .btn-primary {
            color: #fff;
            background: var(--clr-terracotta);
            box-shadow: 0 1px 3px rgba(212, 97, 58, 0.12);
        }

        .btn-primary:hover {
            background: var(--clr-rust);
            box-shadow: 0 2px 6px rgba(212, 97, 58, 0.16);
            transform: translateY(-1px);
        }

        .btn-primary:active {
            transform: translateY(0);
            box-shadow: 0 1px 3px rgba(212, 97, 58, 0.12);
        }

        .btn-lg {
            padding: 18px 40px;
            font-size: 16px;
        }

        .btn svg {
            width: 18px;
            height: 18px;
        }

        /* ========== FOOTER ========== */
        .footer {
            padding: 64px 0 32px;
            background: var(--clr-dark);
            color: rgba(255, 255, 255, 0.7);
        }

        .footer-content {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            flex-wrap: wrap;
            gap: 40px;
            margin-bottom: 48px;
            padding-bottom: 48px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
        }

        .footer-brand h3 {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 10px;
        }

        .footer-brand p {
            font-size: 15px;
        }

        .footer-links {
            display: flex;
            gap: 32px;
            flex-wrap: wrap;
        }

        .footer-links a {
            font-size: 15px;
            color: rgba(255, 255, 255, 0.7);
            text-decoration: none;
            transition: color 180ms ease;
        }

        .footer-links a:hover {
            color: #fff;
        }

        .footer-bottom {
            text-align: center;
        }

        .footer-bottom p {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.4);
        }

        /* ========== RESPONSIVE ========== */
        @media (max-width: 768px) {
            .container {
                padding: 0 20px;
            }

            .navbar .container {
                height: 64px;
            }

            .nav-brand h2 {
                font-size: 19px;
            }

            .nav-link span {
                display: none;
            }

            .nav-link {
                padding: 10px 14px;
            }

            main {
                padding-top: 64px;
            }

            .confirmation-section {
                padding: 48px 0 80px;
            }

            .success-header {
                padding: 40px 24px;
            }

            .success-header h1 {
                font-size: 26px;
            }

            .success-icon {
                width: 70px;
                height: 70px;
            }

            .success-icon svg {
                width: 35px;
                height: 35px;
            }

            .order-details-section,
            .order-items-section {
                padding: 32px 24px;
            }

            .details-grid {
                grid-template-columns: 1fr;
                gap: 20px;
            }

            .section-heading {
                font-size: 20px;
            }

            .order-table {
                font-size: 14px;
            }

            .order-table th,
            .order-table td {
                padding: 12px;
            }

            .order-total {
                padding: 20px;
            }

            .order-total .total-amount {
                font-size: 24px;
            }

            .confirmation-actions {
                padding: 24px;
            }
        }

        @media (max-width: 480px) {
            .success-header h1 {
                font-size: 22px;
            }

            .order-details-section,
            .order-items-section,
            .confirmation-actions {
                padding: 24px 20px;
            }

            .order-table {
                font-size: 13px;
            }

            .order-table th,
            .order-table td {
                padding: 10px;
            }

            /* Stack table on very small screens */
            .order-table thead {
                display: none;
            }

            .order-table,
            .order-table tbody,
            .order-table tr,
            .order-table td {
                display: block;
            }

            .order-table tr {
                margin-bottom: 16px;
                padding-bottom: 16px;
                border-bottom: 2px solid rgba(0, 0, 0, 0.06);
            }

            .order-table td {
                text-align: right;
                padding: 8px 0;
                border-bottom: 1px solid rgba(0, 0, 0, 0.04);
            }

            .order-table td::before {
                content: attr(data-label);
                float: left;
                font-weight: 600;
                color: var(--clr-text-soft);
                text-transform: uppercase;
                font-size: 11px;
                letter-spacing: 0.5px;
            }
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
                        <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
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
                        <div class="detail-item" style="grid-column: 1 / -1;">
                            <span class="detail-label">Delivery Address</span>
                            <span class="detail-value"><%= order.getAddress() %></span>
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
                            <td data-label="Item"><%= detail.getItemName() %></td>
                            <td data-label="Quantity"><%= detail.getQuantity() %></td>
                            <td data-label="Price">NPR <%= detail.getPrice() %></td>
                            <td data-label="Subtotal">NPR <%= detail.getPrice().multiply(new BigDecimal(detail.getQuantity())) %></td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>

                    <div class="order-breakdown">
                        <div class="order-total">
                            <span class="total-label">Subtotal</span>
                            <span>NPR <%= itemsSubtotal.setScale(2, java.math.RoundingMode.HALF_UP) %></span>
                        </div>
                        <div class="order-total">
                            <span class="total-label">Delivery distance</span>
                            <span><%= order.getDeliveryDistanceKm() == null ? "N/A" : order.getDeliveryDistanceKm() + " km" %></span>
                        </div>
                        <div class="order-total">
                            <span class="total-label">Delivery charge</span>
                            <span>NPR <%= order.getDeliveryFee() == null ? "0.00" : order.getDeliveryFee() %></span>
                        </div>
                    </div>
                    <div class="order-total">
                        <span class="total-label">Total Amount</span>
                        <span class="total-amount">NPR <%= order.getTotalPrice() %></span>
                    </div>
                </div>

                <div class="confirmation-actions">
                    <a href="<%= request.getContextPath() %>/" class="btn btn-primary btn-lg">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <line x1="5" y1="12" x2="19" y2="12"></line>
                            <polyline points="12 5 19 12 12 19"></polyline>
                        </svg>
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
                <p>Food that feels like home</p>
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
