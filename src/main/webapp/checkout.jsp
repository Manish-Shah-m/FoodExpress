<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, java.math.BigDecimal" %>
<%@ page import="com.fooddelivery.dao.CartDAO" %>
<%@ page import="com.fooddelivery.model.Cart" %>
<%@ page import="com.fooddelivery.model.DeliveryQuote" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    CartDAO cartDAO = new CartDAO();
    Object cartKeyValue = session.getAttribute("cartKey");
    String sessionId = cartKeyValue instanceof String ? (String) cartKeyValue : session.getId();
    List<Cart> cartItems = new ArrayList<>();
    BigDecimal totalPrice = BigDecimal.ZERO;
    DeliveryQuote deliveryQuote = (DeliveryQuote) request.getAttribute("deliveryQuote");
    String formAddress = (String) request.getAttribute("formAddress");
    String formCustomerName = (String) request.getAttribute("formCustomerName");
    String formPhone = (String) request.getAttribute("formPhone");
    String formPaymentMethod = (String) request.getAttribute("formPaymentMethod");
    String deliveryAddress = deliveryQuote == null ? formAddress : deliveryQuote.getAddress();

    try {
        cartItems = cartDAO.getCartItems(sessionId);

        if (cartItems.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart.jsp");
            return;
        }

        for (Cart item : cartItems) {
            if (item.getSubtotal() != null) {
                totalPrice = totalPrice.add(item.getSubtotal());
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="description" content="Complete your order and provide delivery information.">
    <title>Checkout - FoodExpress</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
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

        .nav-link.active {
            color: var(--clr-dark);
            background: var(--clr-cream);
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

        .checkout-section {
            padding: 64px 0 100px;
        }

        .page-header {
            margin-bottom: 48px;
        }

        .page-title {
            font-family: var(--ff-display);
            font-size: 42px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.02em;
            margin-bottom: 8px;
        }

        .page-subtitle {
            font-size: 16px;
            color: var(--clr-text-soft);
        }

        /* ========== ALERT ========== */
        .alert {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 16px 20px;
            margin-bottom: 32px;
            border-radius: 12px;
            font-size: 15px;
            line-height: 1.6;
            animation: slideDown 0.3s ease;
        }

        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .alert-error {
            color: #991b1b;
            background: #fee2e2;
            border: 1px solid #fecaca;
        }

        .alert svg {
            flex-shrink: 0;
            width: 20px;
            height: 20px;
            margin-top: 1px;
        }

        /* ========== CHECKOUT GRID ========== */
        .checkout-grid {
            display: grid;
            grid-template-columns: 1fr 400px;
            gap: 32px;
            align-items: start;
        }

        /* ========== CHECKOUT FORM ========== */
        .checkout-form {
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            padding: 32px;
        }

        .form-title {
            font-family: var(--ff-display);
            font-size: 24px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
            margin-bottom: 28px;
            padding-bottom: 20px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-text);
            margin-bottom: 8px;
        }

        .required {
            color: var(--clr-terracotta);
            margin-left: 2px;
        }

        .form-control {
            width: 100%;
            padding: 14px 16px;
            font-family: inherit;
            font-size: 15px;
            color: var(--clr-text);
            background-color: #fff;
            border: 1px solid rgba(0, 0, 0, 0.1);
            border-radius: 10px;
            outline: none;
            transition: all 200ms ease;
        }

        .form-control:focus {
            border-color: var(--clr-terracotta);
            background: var(--clr-warm-white);
            box-shadow: 0 0 0 3px rgba(212, 97, 58, 0.08);
        }

        .form-control::placeholder {
            color: var(--clr-text-lighter);
        }

        textarea.form-control {
            resize: vertical;
            min-height: 100px;
        }

        select.form-control {
            cursor: pointer;
        }

        .form-helper {
            display: block;
            margin-top: 6px;
            font-size: 13px;
            color: var(--clr-text-soft);
        }

        .form-actions {
            display: flex;
            gap: 12px;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid rgba(0, 0, 0, 0.06);
        }

        /* ========== ORDER SUMMARY (SIDEBAR) ========== */
        .order-summary {
            position: sticky;
            top: 96px;
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            overflow: hidden;
        }

        .summary-title {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
            padding: 24px 28px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .summary-items {
            padding: 24px 28px;
            max-height: 400px;
            overflow-y: auto;
        }

        .summary-item {
            display: flex;
            justify-content: space-between;
            align-items: start;
            gap: 16px;
            padding-bottom: 16px;
            margin-bottom: 16px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .summary-item:last-child {
            margin-bottom: 0;
            padding-bottom: 0;
            border-bottom: none;
        }

        .summary-item-info {
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .summary-item-name {
            font-size: 15px;
            font-weight: 500;
            color: var(--clr-dark);
        }

        .summary-item-qty {
            font-size: 13px;
            color: var(--clr-text-soft);
        }

        .summary-item-price {
            font-size: 15px;
            font-weight: 600;
            color: var(--clr-dark);
            white-space: nowrap;
        }

        .summary-divider {
            height: 1px;
            background: rgba(0, 0, 0, 0.06);
            margin: 0 28px;
        }

        .summary-total {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 24px 28px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            gap: 16px;
            padding: 12px 28px;
            color: var(--clr-text-soft);
            font-size: 14px;
        }

        .delivery-quote-status {
            padding: 0 28px 16px;
            color: var(--clr-text-soft);
            font-size: 13px;
        }

        .delivery-quote-status.error {
            color: #991b1b;
        }

        .map-attribution {
            display: block;
            padding: 0 28px 16px;
            color: var(--clr-text-lighter);
            font-size: 12px;
        }

        .map-attribution a {
            color: inherit;
        }

        .location-actions {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin: 14px 0 10px;
        }

        .location-actions .btn {
            padding: 11px 16px;
            font-size: 13px;
            border-radius: 9px;
        }

        .location-help,
        .map-status {
            display: block;
            color: var(--clr-text-soft);
            font-size: 13px;
        }

        .map-status {
            min-height: 21px;
            margin: 8px 0;
        }

        .map-status.error {
            color: #991b1b;
        }

        .delivery-map {
            width: 100%;
            height: 340px;
            margin-top: 12px;
            overflow: hidden;
            border: 1px solid rgba(0, 0, 0, 0.1);
            border-radius: 12px;
            background: #e9ece8;
        }

        .delivery-map .leaflet-container {
            width: 100%;
            height: 100%;
            font: inherit;
        }

        .foodexpress-marker {
            width: 20px;
            height: 20px;
            border: 3px solid #fff;
            border-radius: 50% 50% 50% 0;
            background: var(--clr-terracotta);
            box-shadow: 0 1px 5px rgba(0, 0, 0, 0.35);
            transform: rotate(-45deg);
        }

        .total-label {
            font-size: 16px;
            font-weight: 600;
            color: var(--clr-dark);
        }

        .total-amount {
            font-family: var(--ff-sans);
            font-size: 23px;
            font-weight: 700;
            color: var(--clr-dark);
            letter-spacing: -0.025em;
            font-variant-numeric: tabular-nums;
            white-space: nowrap;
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
            flex: 1;
        }

        .btn-primary:hover:not(:disabled) {
            background: var(--clr-rust);
            box-shadow: 0 2px 6px rgba(212, 97, 58, 0.16);
            transform: translateY(-1px);
        }

        .btn-primary:active:not(:disabled) {
            transform: translateY(0);
            box-shadow: 0 1px 3px rgba(212, 97, 58, 0.12);
        }

        .btn-primary:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }

        .btn-secondary {
            color: var(--clr-text);
            background: #fff;
            border: 1px solid rgba(0, 0, 0, 0.1);
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.08);
        }

        .btn-secondary:hover {
            background: var(--clr-cream);
            border-color: rgba(0, 0, 0, 0.15);
            transform: translateY(-1px);
        }

        .btn-secondary:active {
            transform: translateY(0);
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
        @media (max-width: 1024px) {
            .checkout-grid {
                grid-template-columns: 1fr;
            }

            .order-summary {
                position: static;
            }
        }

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

            .page-title {
                font-size: 32px;
            }

            .checkout-section {
                padding: 48px 0 80px;
            }

            .checkout-form {
                padding: 24px;
            }

            .form-title {
                font-size: 20px;
            }

            .form-actions {
                flex-direction: column;
            }

            .form-actions .btn {
                width: 100%;
            }
        }

        @media (max-width: 480px) {
            .page-title {
                font-size: 28px;
            }

            .checkout-form {
                padding: 20px;
            }

            .summary-title,
            .summary-items,
            .summary-total {
                padding-left: 20px;
                padding-right: 20px;
            }

            .total-amount {
                font-size: 20px;
            }

            .delivery-map {
                height: 270px;
            }

            .location-actions {
                flex-direction: column;
            }

            .location-actions .btn {
                width: 100%;
            }
        }

        /* ========== ANIMATIONS ========== */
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

        .checkout-grid {
            animation: fadeIn 0.4s ease forwards;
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
            <li>
                <a href="<%= request.getContextPath() %>/cart.jsp" class="nav-link">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="9" cy="21" r="1"></circle>
                        <circle cx="20" cy="21" r="1"></circle>
                        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                    </svg>
                    <span>Cart</span>
                </a>
            </li>
            <% if (session.getAttribute("customer") != null) { %>
            <li><a href="<%= request.getContextPath() %>/profile.jsp" class="nav-link">Profile</a></li>
            <li><a href="<%= request.getContextPath() %>/auth?action=logout" class="nav-link">Logout</a></li>
            <% } else { %>
            <li><a href="<%= request.getContextPath() %>/login.jsp" class="nav-link">Login</a></li>
            <% } %>
        </ul>
    </div>
</nav>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <section class="checkout-section">
        <div class="container">
            <div class="page-header">
                <h1 class="page-title">Checkout</h1>
                <p class="page-subtitle">Complete your order by providing delivery information</p>
            </div>

            <% String error = (String) request.getAttribute("error"); %>
            <% if (error != null) { %>
            <div class="alert alert-error" role="alert">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <circle cx="12" cy="12" r="10"></circle>
                    <line x1="12" y1="8" x2="12" y2="12"></line>
                    <line x1="12" y1="16" x2="12.01" y2="16"></line>
                </svg>
                <span><%= error %></span>
            </div>
            <% } %>

            <div class="checkout-grid">
                <!-- Checkout Form -->
                <div class="checkout-form">
                    <h2 class="form-title">Delivery Information</h2>

                    <form action="<%= request.getContextPath() %>/checkout" method="post" id="checkoutForm">
                        <div class="form-group">
                            <label for="customerName" class="form-label">
                                Full Name
                                <span class="required">*</span>
                            </label>
                            <input type="text"
                                   id="customerName"
                                   name="customerName"
                                   class="form-control"
                                   required
                                   value="<%= escapeHtml(formCustomerName) %>"
                                   placeholder="Enter your full name"
                                   autocomplete="name"
                                   aria-required="true">
                        </div>

                        <div class="form-group">
                            <label for="phone" class="form-label">
                                Phone Number
                                <span class="required">*</span>
                            </label>
                            <input type="tel"
                                   id="phone"
                                   name="phone"
                                   class="form-control"
                                   required
                                   value="<%= escapeHtml(formPhone) %>"
                                   pattern="[0-9]{10}"
                                   placeholder="9812345678"
                                   title="Enter a valid 10-digit phone number"
                                   autocomplete="tel"
                                   aria-required="true">
                            <small class="form-helper">Enter 10-digit mobile number</small>
                        </div>

                        <div class="form-group">
                            <label for="address" class="form-label">
                                Delivery Address
                                <span class="required">*</span>
                            </label>
                            <textarea id="address"
                                      name="address"
                                      class="form-control"
                                      rows="3"
                                      required
                                      maxlength="255"
                                      placeholder="Enter your complete delivery address"
                                      autocomplete="street-address"
                                      aria-required="true"><%= escapeHtml(deliveryAddress) %></textarea>
                            <input type="hidden" id="latitude" name="latitude"
                                   value="<%= deliveryQuote == null ? "" : deliveryQuote.getLatitude().toPlainString() %>">
                            <input type="hidden" id="longitude" name="longitude"
                                   value="<%= deliveryQuote == null ? "" : deliveryQuote.getLongitude().toPlainString() %>">
                            <div class="location-actions">
                                <button type="button" class="btn btn-secondary" id="findAddressButton">Find address on map</button>
                                <button type="button" class="btn btn-secondary" id="currentLocationButton">Use my current location</button>
                            </div>
                            <small class="location-help">Enter an address and select “Find address on map”, or click or drag the pin. Address lookup is submit-based, not autocomplete.</small>
                            <div id="deliveryMap" class="delivery-map" role="application"
                                 aria-label="Map for choosing your delivery location" tabindex="0"></div>
                            <p class="map-status" id="mapStatus" role="status" aria-live="polite"></p>
                            <small class="form-helper">Delivery is available within the configured Kathmandu service radius.</small>
                        </div>

                        <div class="form-group">
                            <label for="paymentMethod" class="form-label">
                                Payment Method
                                <span class="required">*</span>
                            </label>
                            <select id="paymentMethod"
                                    name="paymentMethod"
                                    class="form-control"
                                    required
                                    aria-required="true">
                                <option value="">Select payment method</option>
                                <option value="Cash on Delivery" <%= "Cash on Delivery".equals(formPaymentMethod) ? "selected" : "" %>>Cash on Delivery</option>
                                <option value="eSewa" <%= "eSewa".equals(formPaymentMethod) ? "selected" : "" %>>eSewa</option>
                                <option value="Bank Transfer" <%= "Bank Transfer".equals(formPaymentMethod) ? "selected" : "" %>>Bank Transfer</option>
                            </select>
                        </div>

                        <div class="form-actions">
                            <a href="<%= request.getContextPath() %>/cart.jsp" class="btn btn-secondary">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <line x1="19" y1="12" x2="5" y2="12"></line>
                                    <polyline points="12 19 5 12 12 5"></polyline>
                                </svg>
                                <span>Back to Cart</span>
                            </a>
                            <button type="submit" class="btn btn-primary" id="placeOrderBtn" disabled>
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <polyline points="20 6 9 17 4 12"></polyline>
                                </svg>
                                <span>Place Order</span>
                            </button>
                        </div>
                    </form>
                </div>

                <!-- Order Summary -->
                <aside class="order-summary" aria-labelledby="order-summary-heading">
                    <h2 id="order-summary-heading" class="summary-title">Order Summary</h2>

                    <div class="summary-items">
                        <% for (Cart item : cartItems) { %>
                        <div class="summary-item">
                            <div class="summary-item-info">
                                <span class="summary-item-name"><%= item.getItemName() %></span>
                                <span class="summary-item-qty">Quantity: <%= item.getQuantity() %></span>
                            </div>
                            <span class="summary-item-price">NPR <%= item.getSubtotal() %></span>
                        </div>
                        <% } %>
                    </div>

                    <div class="summary-divider"></div>

                    <div class="summary-row">
                        <span>Subtotal</span>
                        <span>NPR <%= totalPrice.setScale(2, java.math.RoundingMode.HALF_UP) %></span>
                    </div>
                    <div class="summary-row">
                        <span>Delivery distance</span>
                        <span id="deliveryDistance"><%= deliveryQuote == null ? "Not calculated" : deliveryQuote.getDistanceKm() + " km" %></span>
                    </div>
                    <div class="summary-row">
                        <span>Delivery charge</span>
                        <span id="deliveryFee"><%= deliveryQuote == null ? "Not calculated" : "NPR " + deliveryQuote.getDeliveryFee() %></span>
                    </div>
                    <p class="delivery-quote-status" id="deliveryQuoteStatus" role="status" aria-live="polite">
                        <%= deliveryQuote == null ? "Choose a location to calculate the road distance and fee."
                                : (deliveryQuote.isAddressResolved() ? "Road distance and delivery fee calculated."
                                : "Location pinned. The address lookup is unavailable; the selected coordinates will be used.") %>
                    </p>
                    <small class="map-attribution">Map data © <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener noreferrer">OpenStreetMap contributors</a>; driving distance is provided by OSRM.</small>

                    <div class="summary-total">
                        <span class="total-label">Total</span>
                        <span class="total-amount" id="checkoutTotal"><%= deliveryQuote == null ? "Pending" : "NPR " + totalPrice.add(deliveryQuote.getDeliveryFee()).setScale(2, java.math.RoundingMode.HALF_UP) %></span>
                    </div>
                </aside>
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

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
    // Phone number input validation
    document.getElementById('phone').addEventListener('input', function(e) {
        this.value = this.value.replace(/[^0-9]/g, '').slice(0, 10);
    });

    const checkoutForm = document.getElementById('checkoutForm');
    const addressField = document.getElementById('address');
    const latitudeField = document.getElementById('latitude');
    const longitudeField = document.getElementById('longitude');
    const placeOrderButton = document.getElementById('placeOrderBtn');
    const findAddressButton = document.getElementById('findAddressButton');
    const currentLocationButton = document.getElementById('currentLocationButton');
    const mapStatus = document.getElementById('mapStatus');
    const deliveryDistance = document.getElementById('deliveryDistance');
    const deliveryFee = document.getElementById('deliveryFee');
    const checkoutTotal = document.getElementById('checkoutTotal');
    const quoteStatus = document.getElementById('deliveryQuoteStatus');
    const subtotal = Number("<%= totalPrice.setScale(2, java.math.RoundingMode.HALF_UP).toPlainString() %>");
    let activeQuote = <%= deliveryQuote == null ? "null" :
            "{distanceKm:\"" + deliveryQuote.getDistanceKm().toPlainString() + "\",deliveryFee:\"" +
                    deliveryQuote.getDeliveryFee().toPlainString() + "\",latitude:\"" +
                    deliveryQuote.getLatitude().toPlainString() + "\",longitude:\"" +
                    deliveryQuote.getLongitude().toPlainString() + "\",addressResolved:" +
                    deliveryQuote.isAddressResolved() + "}" %>;
    let quotedAddress = activeQuote ? addressField.value.trim() : null;
    let quoteRequestId = 0;
    let addressBlurTimeout;
    let map;
    let marker;
    let quoteTimer;

    function setMapMessage(message, isError) {
        mapStatus.textContent = message;
        mapStatus.classList.toggle('error', Boolean(isError));
    }

    function setMarker(latitude, longitude, centerMap) {
        if (!map || !window.L) return;
        const location = [latitude, longitude];
        if (!marker) {
            marker = L.marker(location, {
                draggable: true,
                icon: L.divIcon({
                    className: '',
                    html: '<span class="foodexpress-marker" aria-hidden="true"></span>',
                    iconSize: [20, 20],
                    iconAnchor: [10, 20]
                }),
                title: 'Selected delivery location'
            }).addTo(map);
            marker.on('dragend', function() {
                const position = marker.getLatLng();
                scheduleCoordinateQuote(position.lat, position.lng);
            });
        } else {
            marker.setLatLng(location);
        }
        if (centerMap) map.setView(location, Math.max(map.getZoom(), 15));
    }

    function setQuoteLoading() {
        activeQuote = null;
        quotedAddress = null;
        placeOrderButton.disabled = true;
        quoteStatus.classList.remove('error');
        quoteStatus.textContent = 'Calculating driving distance and delivery charge...';
        deliveryDistance.textContent = 'Calculating...';
        deliveryFee.textContent = 'Calculating...';
        checkoutTotal.textContent = 'Calculating...';
    }

    function showQuoteError(message) {
        activeQuote = null;
        quotedAddress = null;
        placeOrderButton.disabled = true;
        deliveryDistance.textContent = 'Not available';
        deliveryFee.textContent = 'Not available';
        checkoutTotal.textContent = 'Pending';
        quoteStatus.textContent = message;
        quoteStatus.classList.add('error');
    }

    function requestDeliveryQuote(location) {
        const requestId = ++quoteRequestId;
        const address = addressField.value.trim();
        if (location.coordinates && (!location.latitude || !location.longitude)) {
            showQuoteError('Choose a valid location on the map.');
            return;
        }
        if (!location.coordinates && address.length < 8) {
            showQuoteError('Enter a complete delivery address to calculate delivery.');
            return;
        }
        setQuoteLoading();

        const data = new URLSearchParams();
        data.append('address', address);
        if (location.coordinates) {
            data.append('latitude', String(location.latitude));
            data.append('longitude', String(location.longitude));
        }
        fetch('<%= request.getContextPath() %>/deliveryQuote', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: data.toString()
        }).then(function(response) {
            return response.json().then(function(result) {
                if (!response.ok) throw new Error(result.message || 'Unable to calculate delivery.');
                return result;
            });
        }).then(function(result) {
            if (requestId !== quoteRequestId) return;
            addressField.value = result.address;
            latitudeField.value = String(result.latitude);
            longitudeField.value = String(result.longitude);
            activeQuote = {
                distanceKm: String(result.distanceKm),
                deliveryFee: String(result.deliveryFee),
                latitude: String(result.latitude),
                longitude: String(result.longitude)
            };
            quotedAddress = result.address.trim();
            setMarker(Number(result.latitude), Number(result.longitude), true);
            deliveryDistance.textContent = result.distanceKm + ' km';
            deliveryFee.textContent = 'NPR ' + Number(result.deliveryFee).toFixed(2);
            checkoutTotal.textContent = 'NPR ' + (subtotal + Number(result.deliveryFee)).toFixed(2);
            quoteStatus.textContent = result.addressResolved
                    ? 'Road distance and delivery fee calculated.'
                    : 'Location pinned. The address lookup is unavailable; the selected coordinates will be used.';
            setMapMessage(result.addressResolved
                    ? 'Selected location: ' + result.address
                    : 'Address details were unavailable; the pin coordinates will be used.', !result.addressResolved);
            placeOrderButton.disabled = false;
        }).catch(function(error) {
            if (requestId === quoteRequestId) {
                showQuoteError(error.message);
                setMapMessage(error.message, true);
            }
        });
    }

    function refreshAddressQuote() {
        clearTimeout(addressBlurTimeout);
        clearTimeout(quoteTimer);
        latitudeField.value = '';
        longitudeField.value = '';
        requestDeliveryQuote({coordinates: false});
    }

    function scheduleCoordinateQuote(latitude, longitude) {
        clearTimeout(quoteTimer);
        quoteRequestId++;
        const selectedLatitude = Number(latitude).toFixed(7);
        const selectedLongitude = Number(longitude).toFixed(7);
        latitudeField.value = selectedLatitude;
        longitudeField.value = selectedLongitude;
        addressField.value = 'Location ' + selectedLatitude + ', ' + selectedLongitude;
        activeQuote = null;
        quotedAddress = null;
        placeOrderButton.disabled = true;
        deliveryDistance.textContent = 'Calculating...';
        deliveryFee.textContent = 'Calculating...';
        checkoutTotal.textContent = 'Calculating...';
        quoteStatus.classList.remove('error');
        quoteStatus.textContent = 'Calculating driving distance and delivery charge...';
        setMapMessage('Location selected. Calculating its road distance and delivery fee...', false);
        quoteTimer = setTimeout(function() {
            requestDeliveryQuote({
                coordinates: true,
                latitude: selectedLatitude,
                longitude: selectedLongitude
            });
        }, 650);
    }

    addressField.addEventListener('input', function() {
        if (addressField.value.trim() === quotedAddress) return;
        clearTimeout(quoteTimer);
        quoteRequestId++;
        latitudeField.value = '';
        longitudeField.value = '';
        if (addressField.value.trim().length < 8) {
            showQuoteError('Enter a complete delivery address to calculate delivery.');
            if (marker && map) map.removeLayer(marker);
            marker = null;
            return;
        }
        activeQuote = null;
        quotedAddress = null;
        placeOrderButton.disabled = true;
        quoteStatus.classList.remove('error');
        quoteStatus.textContent = 'Address changed. Leave this field to calculate the new delivery charge.';
        deliveryDistance.textContent = 'Not calculated';
        deliveryFee.textContent = 'Not calculated';
        checkoutTotal.textContent = 'Pending';
        setMapMessage('Address changed. Find it on the map to update the pin and price.', false);
        if (marker && map) map.removeLayer(marker);
        marker = null;
    });
    addressField.addEventListener('blur', function() {
        clearTimeout(addressBlurTimeout);
        addressBlurTimeout = setTimeout(function() {
            if (addressField.value.trim().length >= 8
                    && (!latitudeField.value || !longitudeField.value)
                    && (!activeQuote || quotedAddress !== addressField.value.trim())) {
                refreshAddressQuote();
            }
        }, 160);
    });

    findAddressButton.addEventListener('click', refreshAddressQuote);
    currentLocationButton.addEventListener('click', function() {
        clearTimeout(addressBlurTimeout);
        if (!navigator.geolocation) {
            setMapMessage('Location services are not available in this browser. You can choose a location on the map.', true);
            return;
        }
        currentLocationButton.disabled = true;
        setMapMessage('Finding your current location...', false);
        navigator.geolocation.getCurrentPosition(function(position) {
            currentLocationButton.disabled = false;
            setMarker(position.coords.latitude, position.coords.longitude, true);
            scheduleCoordinateQuote(position.coords.latitude, position.coords.longitude);
        }, function(error) {
            currentLocationButton.disabled = false;
            const message = error.code === error.PERMISSION_DENIED
                    ? 'Location permission was denied. Choose a location on the map or enter an address.'
                    : error.code === error.POSITION_UNAVAILABLE
                        ? 'Your current location is unavailable. Choose a location on the map or enter an address.'
                        : 'Finding your location timed out. Please try again or choose a location on the map.';
            setMapMessage(message, true);
        }, {enableHighAccuracy: true, timeout: 10000, maximumAge: 60000});
    });

    if (window.L) {
        const restaurantLocation = [27.6851197, 85.3454790];
        map = L.map('deliveryMap').setView(
                activeQuote ? [Number(activeQuote.latitude), Number(activeQuote.longitude)] : restaurantLocation,
                activeQuote ? 15 : 13);
        const tiles = L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a>'
        });
        tiles.on('tileerror', function() {
            setMapMessage('Map tiles could not be loaded. You can still enter an address and calculate delivery.', true);
        });
        tiles.addTo(map);
        map.on('click', function(event) {
            clearTimeout(addressBlurTimeout);
            setMarker(event.latlng.lat, event.latlng.lng, false);
            scheduleCoordinateQuote(event.latlng.lat, event.latlng.lng);
        });
        if (activeQuote) setMarker(Number(activeQuote.latitude), Number(activeQuote.longitude), false);
        window.setTimeout(function() { map.invalidateSize(); }, 100);
        if (activeQuote) {
            setMapMessage('Selected location: ' + addressField.value.trim(), !activeQuote.addressResolved);
        } else {
            setMapMessage('Choose a delivery location to calculate the road distance and fee.', false);
        }
    } else {
        setMapMessage('The map could not be loaded. You can still enter an address and select “Find address on map”.', true);
    }

    if (activeQuote && quotedAddress === addressField.value.trim()
            && latitudeField.value && longitudeField.value) {
        placeOrderButton.disabled = false;
    } else {
        showQuoteError('Choose a delivery location to calculate the road distance and fee.');
    }

    checkoutForm.addEventListener('submit', function(event) {
        if (!activeQuote || quotedAddress !== addressField.value.trim()
                || !latitudeField.value || !longitudeField.value) {
            event.preventDefault();
            clearTimeout(quoteTimer);
            if (latitudeField.value && longitudeField.value) {
                requestDeliveryQuote({
                    coordinates: true,
                    latitude: latitudeField.value,
                    longitude: longitudeField.value
                });
            } else {
                refreshAddressQuote();
            }
            return;
        }
        placeOrderButton.disabled = true;
        placeOrderButton.innerHTML = '<span>Verifying current delivery price...</span>';
    });
</script>
</body>
</html>
