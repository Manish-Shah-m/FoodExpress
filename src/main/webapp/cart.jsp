<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, java.math.BigDecimal" %>
<%@ page import="com.fooddelivery.dao.CartDAO" %>
<%@ page import="com.fooddelivery.model.Cart" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    CartDAO cartDAO = new CartDAO();
    Object cartKeyValue = session.getAttribute("cartKey");
    String sessionId = cartKeyValue instanceof String ? (String) cartKeyValue : session.getId();
    List<Cart> cartItems = new ArrayList<>();
    BigDecimal totalPrice = BigDecimal.ZERO;

    try {
        cartItems = cartDAO.getCartItems(sessionId);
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
    <meta name="description" content="View your shopping cart and proceed to checkout.">
    <title>Shopping Cart - FoodExpress</title>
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
            --shadow-card-hover: 0 4px 16px rgba(0, 0, 0, 0.08), 0 12px 32px rgba(0, 0, 0, 0.1);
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

        .cart-badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 22px;
            height: 22px;
            padding: 0 7px;
            font-size: 12px;
            font-weight: 600;
            color: #fff;
            background: var(--clr-terracotta);
            border-radius: 11px;
        }

        /* ========== MAIN CONTENT ========== */
        main {
            padding-top: 72px;
            min-height: 100vh;
            background: var(--clr-warm-white);
        }

        .cart-section {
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

        /* ========== EMPTY STATE ========== */
        .empty-state {
            text-align: center;
            padding: 80px 24px;
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            max-width: 480px;
            margin: 0 auto;
        }

        .empty-state-icon {
            width: 80px;
            height: 80px;
            margin: 0 auto 24px;
            background: var(--clr-cream);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .empty-state-icon svg {
            width: 40px;
            height: 40px;
            color: var(--clr-text-lighter);
        }

        .empty-state h3 {
            font-family: var(--ff-display);
            font-size: 24px;
            font-weight: 600;
            color: var(--clr-dark);
            margin-bottom: 8px;
        }

        .empty-state p {
            font-size: 15px;
            color: var(--clr-text-soft);
            margin-bottom: 32px;
        }

        /* ========== CART CONTAINER ========== */
        .cart-container {
            display: grid;
            grid-template-columns: 1fr 400px;
            gap: 32px;
            align-items: start;
        }

        .cart-items-wrapper {
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            overflow: hidden;
        }

        .cart-items-header {
            padding: 24px 28px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .cart-items-header h3 {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        .cart-items-list {
            padding: 0;
        }

        .cart-item {
            display: flex;
            gap: 20px;
            padding: 24px 28px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
            transition: background-color 200ms ease;
        }

        .cart-item:last-child {
            border-bottom: none;
        }

        .cart-item:hover {
            background: var(--clr-cream);
        }

        .cart-item-image {
            width: 100px;
            height: 100px;
            object-fit: cover;
            border-radius: 12px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            flex-shrink: 0;
        }

        .cart-item-details {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .cart-item-header {
            display: flex;
            justify-content: space-between;
            align-items: start;
            margin-bottom: 8px;
        }

        .cart-item-name {
            font-family: var(--ff-display);
            font-size: 18px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        .cart-item-info {
            display: flex;
            gap: 24px;
            align-items: center;
            margin-bottom: 12px;
        }

        .cart-item-price {
            font-size: 14px;
            color: var(--clr-text-soft);
        }

        .cart-item-quantity {
            font-size: 14px;
            color: var(--clr-text-soft);
        }

        .cart-item-quantity strong {
            color: var(--clr-dark);
            font-weight: 600;
        }

        .cart-quantity-form {
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .cart-quantity-input {
            width: 68px;
            padding: 7px 8px;
            border: 1px solid var(--clr-stone);
            border-radius: 8px;
            font: inherit;
        }

        .cart-item-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .cart-item-subtotal {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        /* ========== CART SUMMARY (SIDEBAR) ========== */
        .cart-summary {
            position: sticky;
            top: 96px;
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            overflow: hidden;
        }

        .summary-header {
            padding: 24px 28px;
            border-bottom: 1px solid rgba(0, 0, 0, 0.06);
        }

        .summary-header h3 {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        .summary-content {
            padding: 24px 28px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .summary-row:last-child {
            margin-bottom: 0;
        }

        .summary-label {
            font-size: 15px;
            font-weight: 500;
            color: var(--clr-text-soft);
        }

        .summary-value {
            font-size: 15px;
            font-weight: 600;
            color: var(--clr-dark);
        }

        .summary-total {
            padding-top: 20px;
            margin-top: 20px;
            border-top: 2px solid rgba(0, 0, 0, 0.06);
        }

        .summary-total .summary-label {
            font-size: 16px;
            font-weight: 600;
            color: var(--clr-dark);
        }

        .summary-total .summary-value {
            font-family: var(--ff-display);
            font-size: 28px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        .summary-actions {
            padding: 0 28px 28px;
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
            width: 100%;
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

        .btn-danger {
            color: #fff;
            background: #dc2626;
            box-shadow: 0 1px 3px rgba(220, 38, 38, 0.12);
        }

        .btn-danger:hover {
            background: #b91c1c;
            box-shadow: 0 2px 6px rgba(220, 38, 38, 0.16);
            transform: translateY(-1px);
        }

        .btn-danger:active {
            transform: translateY(0);
        }

        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
            border-radius: 10px;
        }

        .btn-icon {
            padding: 8px 12px;
        }

        .btn svg {
            width: 18px;
            height: 18px;
        }

        .btn-sm svg {
            width: 16px;
            height: 16px;
        }

        /* ========== CART ACTIONS ========== */
        .cart-actions-bar {
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            padding: 24px 28px;
            margin-top: 32px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
        }

        .cart-actions-left {
            display: flex;
            gap: 12px;
            align-items: center;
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
            .cart-container {
                grid-template-columns: 1fr;
            }

            .cart-summary {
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

            .cart-section {
                padding: 48px 0 80px;
            }

            .cart-item {
                flex-direction: column;
                gap: 16px;
            }

            .cart-item-image {
                width: 100%;
                height: 200px;
            }

            .cart-actions-bar {
                flex-direction: column;
                align-items: stretch;
            }

            .cart-actions-left {
                flex-direction: column;
                width: 100%;
            }

            .cart-actions-left .btn {
                width: 100%;
            }
        }

        @media (max-width: 480px) {
            .page-title {
                font-size: 28px;
            }

            .cart-items-header,
            .cart-item,
            .summary-header,
            .summary-content,
            .summary-actions {
                padding-left: 20px;
                padding-right: 20px;
            }

            .cart-item-name {
                font-size: 16px;
            }

            .cart-item-subtotal {
                font-size: 18px;
            }

            .summary-total .summary-value {
                font-size: 24px;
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

        .cart-container,
        .empty-state,
        .cart-actions-bar {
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
                <a href="<%= request.getContextPath() %>/cart.jsp" class="nav-link active" aria-current="page">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="9" cy="21" r="1"></circle>
                        <circle cx="20" cy="21" r="1"></circle>
                        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                    </svg>
                    <span>Cart</span>
                    <% if (cartItems.size() > 0) { %>
                    <span class="cart-badge"><%= cartItems.size() %></span>
                    <% } %>
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/adminLogin.jsp" class="nav-link">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                        <circle cx="12" cy="7" r="4"></circle>
                    </svg>
                    <span>Admin</span>
                </a>
            </li>
            <% if (session.getAttribute("customer") != null) { %>
            <li><a href="<%= request.getContextPath() %>/profile.jsp" class="nav-link">Profile</a></li>
            <li><a href="<%= request.getContextPath() %>/auth?action=logout" class="nav-link">Logout</a></li>
            <% } else { %>
            <li><a href="<%= request.getContextPath() %>/login.jsp" class="nav-link">Login</a></li>
            <li><a href="<%= request.getContextPath() %>/login.jsp?mode=register" class="nav-link">Register</a></li>
            <% } %>
        </ul>
    </div>
</nav>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <section class="cart-section">
        <div class="container">
            <div class="page-header">
                <h1 class="page-title">Shopping Cart</h1>
                <p class="page-subtitle">
                    <% if (cartItems.isEmpty()) { %>
                    Your cart is waiting for delicious items
                    <% } else { %>
                    <%= cartItems.size() %> <%= cartItems.size() == 1 ? "item" : "items" %> in your cart
                    <% } %>
                </p>
            </div>

            <% if (cartItems.isEmpty()) { %>
            <!-- Empty Cart State -->
            <div class="empty-state">
                <div class="empty-state-icon">
                    <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true">
                        <circle cx="9" cy="21" r="1"></circle>
                        <circle cx="20" cy="21" r="1"></circle>
                        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                    </svg>
                </div>
                <h3>Your cart is empty</h3>
                <p>Start adding delicious items to your cart</p>
                <a href="<%= request.getContextPath() %>/" class="btn btn-primary">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                        <polyline points="12 5 19 12 12 19"></polyline>
                    </svg>
                    <span>Browse Menu</span>
                </a>
            </div>
            <% } else { %>
            <!-- Cart Items -->
            <div class="cart-container">
                <!-- Items List -->
                <div class="cart-items-wrapper">
                    <div class="cart-items-header">
                        <h3>Your Items</h3>
                    </div>
                    <% if ("true".equals(request.getParameter("updated"))) { %>
                    <p role="status">Cart quantity updated.</p>
                    <% } else if (request.getParameter("error") != null) { %>
                    <p role="alert">Could not update the cart. Use a quantity from 1 to 10 and try again.</p>
                    <% } %>
                    <div class="cart-items-list">
                        <% for (Cart item : cartItems) { %>
                        <div class="cart-item">
                            <img src="<%= request.getContextPath() %>/uploads/<%= item.getItemImage() %>"
                                 alt="<%= item.getItemName() %>"
                                 class="cart-item-image"
                                 loading="lazy"
                                 onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=200&h=200&fit=crop&q=80'">

                            <div class="cart-item-details">
                                <div class="cart-item-header">
                                    <h4 class="cart-item-name"><%= item.getItemName() %></h4>
                                </div>

                                <div class="cart-item-info">
                                    <div class="cart-item-price">
                                        <strong>NPR <%= item.getItemPrice() %></strong> each
                                    </div>
                                    <div class="cart-item-quantity">
                                        <form action="<%= request.getContextPath() %>/cart" method="post" class="cart-quantity-form">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="cartId" value="<%= item.getCartId() %>">
                                            <label for="quantity-<%= item.getCartId() %>">Qty</label>
                                            <input class="cart-quantity-input" id="quantity-<%= item.getCartId() %>"
                                                   type="number" name="quantity" min="1" max="10"
                                                   value="<%= item.getQuantity() %>" required>
                                            <button type="submit" class="btn btn-secondary btn-sm">Update</button>
                                        </form>
                                    </div>
                                </div>

                                <div class="cart-item-footer">
                                    <div class="cart-item-subtotal">
                                        NPR <%= item.getSubtotal() %>
                                    </div>
                                    <a href="<%= request.getContextPath() %>/cart?action=remove&cartId=<%= item.getCartId() %>"
                                       class="btn btn-danger btn-sm btn-icon"
                                       onclick="return confirm('Remove <%= item.getItemName() %> from cart?')"
                                       aria-label="Remove <%= item.getItemName() %> from cart">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                            <polyline points="3 6 5 6 21 6"></polyline>
                                            <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
                                        </svg>
                                        <span>Remove</span>
                                    </a>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>

                <!-- Order Summary -->
                <div class="cart-summary">
                    <div class="summary-header">
                        <h3>Order Summary</h3>
                    </div>
                    <div class="summary-content">
                        <div class="summary-row">
                            <span class="summary-label">Subtotal</span>
                            <span class="summary-value">NPR <%= totalPrice %></span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-label">Delivery</span>
                            <span class="summary-value">Free</span>
                        </div>
                        <div class="summary-row summary-total">
                            <span class="summary-label">Total</span>
                            <span class="summary-value">NPR <%= totalPrice %></span>
                        </div>
                    </div>
                    <div class="summary-actions">
                        <a href="<%= request.getContextPath() %>/checkout.jsp" class="btn btn-primary">
                            <span>Proceed to Checkout</span>
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <line x1="5" y1="12" x2="19" y2="12"></line>
                                <polyline points="12 5 19 12 12 19"></polyline>
                            </svg>
                        </a>
                    </div>
                </div>
            </div>

            <!-- Cart Actions -->
            <div class="cart-actions-bar">
                <div class="cart-actions-left">
                    <a href="<%= request.getContextPath() %>/" class="btn btn-secondary">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <line x1="19" y1="12" x2="5" y2="12"></line>
                            <polyline points="12 19 5 12 12 5"></polyline>
                        </svg>
                        <span>Continue Shopping</span>
                    </a>
                    <form action="<%= request.getContextPath() %>/cart" method="post" style="display: inline;" onsubmit="return confirm('Clear all items from cart?')">
                        <input type="hidden" name="action" value="clear">
                        <button type="submit" class="btn btn-danger">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <polyline points="3 6 5 6 21 6"></polyline>
                                <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
                            </svg>
                            <span>Clear Cart</span>
                        </button>
                    </form>
                </div>
            </div>
            <% } %>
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
