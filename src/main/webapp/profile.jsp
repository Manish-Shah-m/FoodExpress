<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.fooddelivery.model.User,com.fooddelivery.dao.OrderDAO,com.fooddelivery.model.Order,com.fooddelivery.model.OrderDetail,java.util.*,java.math.BigDecimal,java.math.RoundingMode" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private String formatMoney(BigDecimal value) {
        return value == null ? "0.00" : value.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    private String statusStyle(String status) {
        if ("Pending".equalsIgnoreCase(status) || "Dispatched".equalsIgnoreCase(status)) return "active";
        if ("Cancelled".equalsIgnoreCase(status)) return "cancelled";
        return "standard";
    }
%>
<%
    User customer = (User) session.getAttribute("customer");
    if (customer == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    OrderDAO orderDAO = new OrderDAO();
    List<Order> orders = orderDAO.getOrdersByUser(customer.getUserId());
    int activeOrders = 0;
    BigDecimal totalSpent = BigDecimal.ZERO;
    for (Order order : orders) {
        String orderStatus = order.getStatus();
        if ("Pending".equalsIgnoreCase(orderStatus) || "Dispatched".equalsIgnoreCase(orderStatus)) {
            activeOrders++;
        }
        if (!"Cancelled".equalsIgnoreCase(orderStatus) && order.getTotalPrice() != null) {
            totalSpent = totalSpent.add(order.getTotalPrice());
        }
    }
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="description" content="Manage your FoodExpress profile and review your orders.">
    <title>My Account - FoodExpress</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --account-ink: #252522;
            --account-muted: #686862;
            --account-border: #e9e6df;
            --account-paper: #fff;
            --account-canvas: #f7f5f0;
            --account-accent: #d4613a;
            --account-accent-dark: #b34828;
            --account-positive: #176b48;
            --account-warning: #855b08;
            --account-negative: #a13d31;
            --account-radius: 12px;
            --account-font: "Plus Jakarta Sans", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
        }

        *, *::before, *::after { box-sizing: border-box; }
        body {
            margin: 0;
            color: var(--account-ink);
            background: var(--account-canvas);
            font: 400 15px/1.55 var(--account-font);
            -webkit-font-smoothing: antialiased;
        }
        a { color: inherit; text-decoration: none; }
        button, input { font: inherit; }
        .account-topbar {
            min-height: 68px;
            background: var(--account-paper);
            border-bottom: 1px solid var(--account-border);
        }
        .account-topbar-inner {
            width: min(1120px, calc(100% - 40px));
            min-height: inherit;
            margin: 0 auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 24px;
        }
        .brand {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 17px;
            font-weight: 700;
            letter-spacing: -0.035em;
        }
        .brand-mark {
            width: 30px;
            height: 30px;
            display: grid;
            place-items: center;
            border-radius: 9px;
            color: #fff;
            background: var(--account-accent);
            font-size: 14px;
        }
        .account-nav { display: flex; align-items: center; gap: 22px; }
        .account-nav a {
            color: var(--account-muted);
            font-size: 13px;
            font-weight: 600;
        }
        .account-nav a:hover, .account-nav a[aria-current="page"] { color: var(--account-accent-dark); }
        .account-main {
            width: min(1120px, calc(100% - 40px));
            margin: 0 auto;
            padding: 38px 0 64px;
        }
        .welcome {
            display: flex;
            align-items: flex-end;
            justify-content: space-between;
            gap: 24px;
            margin-bottom: 26px;
        }
        .eyebrow {
            margin: 0 0 7px;
            color: var(--account-accent-dark);
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .12em;
            text-transform: uppercase;
        }
        h1, h2, h3, p { margin-top: 0; }
        h1 {
            margin-bottom: 7px;
            font-size: clamp(25px, 3vw, 34px);
            line-height: 1.2;
            letter-spacing: -.045em;
        }
        .welcome-copy { margin-bottom: 0; color: var(--account-muted); }
        .welcome-actions { display: flex; gap: 10px; }
        .button {
            min-height: 42px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 0 16px;
            border: 1px solid var(--account-border);
            border-radius: 9px;
            background: var(--account-paper);
            color: var(--account-ink);
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: background 150ms ease, border-color 150ms ease;
        }
        .button:hover { border-color: #d7cfc2; background: #fcfaf6; }
        .button-primary { border-color: var(--account-accent); background: var(--account-accent); color: #fff; }
        .button-primary:hover { border-color: var(--account-accent-dark); background: var(--account-accent-dark); }
        .button:focus-visible, .account-nav a:focus-visible, input:focus-visible {
            outline: 3px solid rgba(212, 97, 58, .25);
            outline-offset: 2px;
        }
        .notice {
            margin: 0 0 18px;
            padding: 12px 14px;
            border: 1px solid;
            border-radius: 9px;
            font-size: 13px;
        }
        .notice-error { border-color: #f0c4bd; background: #fff5f3; color: var(--account-negative); }
        .notice-success { border-color: #b8dfc9; background: #f2fbf5; color: var(--account-positive); }
        .stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 14px;
            margin-bottom: 22px;
        }
        .stat-card, .panel {
            border: 1px solid var(--account-border);
            border-radius: var(--account-radius);
            background: var(--account-paper);
        }
        .stat-card { padding: 18px 20px; }
        .stat-label { display: block; color: var(--account-muted); font-size: 12px; font-weight: 600; }
        .stat-value {
            display: block;
            margin-top: 5px;
            font-size: 25px;
            font-weight: 700;
            line-height: 1.2;
            letter-spacing: -.04em;
            font-variant-numeric: tabular-nums;
        }
        .account-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 18px;
        }
        .panel { padding: 22px; }
        .panel-heading {
            margin-bottom: 18px;
            padding-bottom: 14px;
            border-bottom: 1px solid var(--account-border);
        }
        .panel-heading h2 { margin: 0 0 4px; font-size: 17px; letter-spacing: -.025em; }
        .panel-heading p { margin: 0; color: var(--account-muted); font-size: 12px; }
        .profile-form { display: grid; gap: 13px; }
        .field { display: grid; gap: 6px; }
        .field label { color: #4c4c46; font-size: 12px; font-weight: 700; }
        .field input {
            width: 100%;
            min-height: 42px;
            padding: 9px 11px;
            border: 1px solid #dcd8d0;
            border-radius: 8px;
            background: #fff;
            color: var(--account-ink);
            font-size: 13px;
        }
        .field input:disabled { background: #f6f4f0; color: var(--account-muted); }
        .form-actions { margin-top: 3px; }
        .orders-panel { padding: 22px; }
        .orders-heading {
            display: flex;
            align-items: flex-end;
            justify-content: space-between;
            gap: 16px;
            margin-bottom: 16px;
        }
        .orders-heading h2 { margin: 0 0 4px; font-size: 18px; letter-spacing: -.03em; }
        .orders-heading p { margin: 0; color: var(--account-muted); font-size: 12px; }
        .order-card {
            padding: 17px 0;
            border-top: 1px solid var(--account-border);
        }
        .order-card:first-of-type { border-top: 0; padding-top: 2px; }
        .order-head {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 16px;
            margin-bottom: 12px;
        }
        .order-number { margin: 0 0 3px; font-size: 14px; font-weight: 700; }
        .order-date { color: var(--account-muted); font-size: 12px; }
        .status-pill {
            flex: 0 0 auto;
            padding: 5px 9px;
            border-radius: 999px;
            background: #f3efe7;
            color: #58554e;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .04em;
            text-transform: uppercase;
        }
        .status-active { background: #fff4dc; color: var(--account-warning); }
        .status-cancelled { background: #fff0ed; color: var(--account-negative); }
        .status-standard { background: #f3efe7; color: #58554e; }
        .order-data {
            display: grid;
            grid-template-columns: minmax(0, 1fr) auto;
            gap: 16px;
            align-items: start;
        }
        .order-items { margin: 0; padding-left: 18px; color: #4f4f49; font-size: 12px; }
        .order-items li + li { margin-top: 4px; }
        .order-total { color: var(--account-ink); font-size: 14px; font-weight: 700; white-space: nowrap; }
        .order-address { margin: 10px 0 0; color: var(--account-muted); font-size: 12px; overflow-wrap: anywhere; }
        .order-delivery { margin: 5px 0 0; color: var(--account-muted); font-size: 11px; }
        .empty-orders {
            padding: 28px 16px;
            border-top: 1px solid var(--account-border);
            color: var(--account-muted);
            text-align: center;
        }
        .empty-orders p { margin: 0 0 14px; }
        @media (max-width: 760px) {
            .account-topbar-inner, .account-main { width: min(100% - 32px, 620px); }
            .account-nav { gap: 13px; }
            .account-nav a { font-size: 12px; }
            .welcome { align-items: flex-start; flex-direction: column; }
            .stats { gap: 9px; }
            .stat-card { padding: 15px; }
            .account-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 480px) {
            .account-topbar-inner { width: calc(100% - 28px); }
            .account-nav { gap: 10px; }
            .account-nav a:first-child { display: none; }
            .account-main { width: calc(100% - 28px); padding-top: 26px; }
            .welcome-actions { width: 100%; }
            .welcome-actions .button { flex: 1; padding: 0 10px; }
            .stats { grid-template-columns: 1fr 1fr; }
            .stat-card:last-child { grid-column: 1 / -1; }
            .stat-value { font-size: 22px; }
            .panel, .orders-panel { padding: 17px; }
            .order-data { grid-template-columns: 1fr; gap: 8px; }
            .order-total { grid-row: 1; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { scroll-behavior: auto !important; transition-duration: .01ms !important; }
        }
    </style>
</head>
<body>
<header class="account-topbar">
    <div class="account-topbar-inner">
        <a class="brand" href="<%= request.getContextPath() %>/" aria-label="FoodExpress home">
            <span class="brand-mark" aria-hidden="true">F</span>FoodExpress
        </a>
        <nav class="account-nav" aria-label="Account navigation">
            <a href="<%= request.getContextPath() %>/">Menu</a>
            <a href="<%= request.getContextPath() %>/cart.jsp">Cart</a>
            <a href="#orders">Orders</a>
            <a href="<%= request.getContextPath() %>/auth?action=logout">Log out</a>
        </nav>
    </div>
</header>

<main class="account-main">
    <section class="welcome" aria-labelledby="account-title">
        <div>
            <p class="eyebrow">Your FoodExpress account</p>
            <h1 id="account-title">Welcome back, <%= escapeHtml(customer.getFullName()) %></h1>
            <p class="welcome-copy">Manage your details and keep track of your orders.</p>
        </div>
        <div class="welcome-actions">
            <a class="button button-primary" href="<%= request.getContextPath() %>/">Browse menu</a>
            <a class="button" href="#profile">Edit profile</a>
        </div>
    </section>

    <% if (error != null) { %>
    <p class="notice notice-error" role="alert"><%= escapeHtml(error) %></p>
    <% } %>
    <% if (success != null) { %>
    <p class="notice notice-success" role="status"><%= escapeHtml(success) %></p>
    <% } %>
    <% if ("true".equals(request.getParameter("updated"))) { %>
    <p class="notice notice-success" role="status">Your profile was updated.</p>
    <% } %>

    <section class="stats" aria-label="Order overview">
        <div class="stat-card">
            <span class="stat-label">Orders placed</span>
            <strong class="stat-value"><%= orders.size() %></strong>
        </div>
        <div class="stat-card">
            <span class="stat-label">In progress</span>
            <strong class="stat-value"><%= activeOrders %></strong>
        </div>
        <div class="stat-card">
            <span class="stat-label">Total spent, excluding cancelled orders</span>
            <strong class="stat-value">NPR <%= formatMoney(totalSpent) %></strong>
        </div>
    </section>

    <div class="account-grid">
        <section class="panel" id="profile" aria-labelledby="profile-title">
            <div class="panel-heading">
                <h2 id="profile-title">Personal details</h2>
                <p>Keep your account information up to date.</p>
            </div>
            <form class="profile-form" action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="profile">
                <div class="field">
                    <label for="fullName">Full name</label>
                    <input id="fullName" name="fullName" type="text" maxlength="100"
                           value="<%= escapeHtml(customer.getFullName()) %>" autocomplete="name" required>
                </div>
                <div class="field">
                    <label for="email">Email address</label>
                    <input id="email" type="email" value="<%= escapeHtml(customer.getEmail()) %>" disabled>
                </div>
                <div class="field">
                    <label for="phone">Phone number</label>
                    <input id="phone" name="phone" type="tel" maxlength="20"
                           value="<%= escapeHtml(customer.getPhone()) %>" autocomplete="tel">
                </div>
                <div class="form-actions">
                    <button class="button button-primary" type="submit">Save changes</button>
                </div>
            </form>
        </section>

        <section class="panel" aria-labelledby="password-title">
            <div class="panel-heading">
                <h2 id="password-title">Password and security</h2>
                <p>Use your current password to set a new one.</p>
            </div>
            <form class="profile-form" action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="password">
                <div class="field">
                    <label for="currentPassword">Current password</label>
                    <input id="currentPassword" type="password" name="currentPassword"
                           autocomplete="current-password" required>
                </div>
                <div class="field">
                    <label for="newPassword">New password</label>
                    <input id="newPassword" type="password" name="newPassword" minlength="8"
                           autocomplete="new-password" required>
                </div>
                <div class="field">
                    <label for="confirmPassword">Confirm new password</label>
                    <input id="confirmPassword" type="password" name="confirmPassword"
                           autocomplete="new-password" required>
                </div>
                <div class="form-actions">
                    <button class="button" type="submit">Update password</button>
                </div>
            </form>
        </section>
    </div>

    <section class="panel orders-panel" id="orders" aria-labelledby="orders-title">
        <div class="orders-heading">
            <div>
                <h2 id="orders-title">Order history</h2>
                <p>Your orders, status, and saved delivery details.</p>
            </div>
            <span class="stat-label"><%= orders.size() %> total</span>
        </div>
        <% if (orders.isEmpty()) { %>
        <div class="empty-orders">
            <p>You do not have any orders yet.</p>
            <a class="button button-primary" href="<%= request.getContextPath() %>/">Explore the menu</a>
        </div>
        <% } else { %>
            <% for (Order order : orders) { %>
            <article class="order-card">
                <header class="order-head">
                    <div>
                        <h3 class="order-number">Order #<%= order.getOrderId() %></h3>
                        <time class="order-date"><%= escapeHtml(order.getOrderDate() == null
                                ? "Date unavailable" : order.getOrderDate().toString()) %></time>
                    </div>
                    <span class="status-pill status-<%= statusStyle(order.getStatus()) %>">
                        <%= escapeHtml(order.getStatus()) %>
                    </span>
                </header>
                <div class="order-data">
                    <ul class="order-items">
                        <% for (OrderDetail detail : orderDAO.getOrderDetailsForUser(order.getOrderId(), customer.getUserId())) { %>
                        <li><%= detail.getQuantity() %> × <%= escapeHtml(detail.getItemName()) %>
                            — NPR <%= formatMoney(detail.getPrice() == null ? null
                                    : detail.getPrice().multiply(BigDecimal.valueOf(detail.getQuantity()))) %></li>
                        <% } %>
                    </ul>
                    <strong class="order-total">NPR <%= formatMoney(order.getTotalPrice()) %></strong>
                </div>
                <p class="order-address"><%= escapeHtml(order.getAddress()) %></p>
                <% if (order.getDeliveryDistanceKm() != null) { %>
                <p class="order-delivery">
                    Road distance: <%= order.getDeliveryDistanceKm().setScale(3, RoundingMode.HALF_UP).toPlainString() %> km
                    &nbsp;·&nbsp; Delivery: NPR <%= formatMoney(order.getDeliveryFee()) %>
                </p>
                <% } %>
            </article>
            <% } %>
        <% } %>
    </section>
</main>
</body>
</html>
