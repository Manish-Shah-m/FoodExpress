<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.fooddelivery.dao.FoodItemDAO" %>
<%@ page import="com.fooddelivery.dao.OrderDAO" %>
<%@ page import="com.fooddelivery.model.FoodItem" %>
<%@ page import="com.fooddelivery.model.Order" %>
<%@ page import="com.fooddelivery.model.OrderDetail" %>
<%@ page import="com.fooddelivery.dao.DeliveryPricingDAO" %>
<%@ page import="com.fooddelivery.model.DeliveryPricing" %>
<%
    // Check admin session
    if (session.getAttribute("admin") == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String adminUsername = (String) session.getAttribute("adminUsername");

    FoodItemDAO foodItemDAO = new FoodItemDAO();
    OrderDAO orderDAO = new OrderDAO();

    List<FoodItem> foodItems = new ArrayList<>();
    List<Order> orders = new ArrayList<>();
    DeliveryPricing deliveryPricing = null;
    String deliveryPricingLoadError = null;

    try {
        foodItems = foodItemDAO.getAllFoodItems();
        orders = orderDAO.getAllOrders();
    } catch (Exception e) {
        e.printStackTrace();
    }
    try {
        deliveryPricing = new DeliveryPricingDAO().getCurrent();
    } catch (Exception e) {
        deliveryPricingLoadError = "Delivery pricing is unavailable. Apply the delivery pricing database migration.";
    }
    String activeAdminTab = (String) request.getAttribute("activeAdminTab");
    if (activeAdminTab == null) activeAdminTab = "foodItems";
    String deliveryPricingError = (String) request.getAttribute("deliveryPricingError");
    String deliveryPricingSuccess = (String) request.getAttribute("deliveryPricingSuccess");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="description" content="FoodExpress Admin Dashboard - Manage food items and orders">
    <title>Admin Dashboard - FoodExpress</title>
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
            max-width: 1400px;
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

        .nav-brand .admin-badge {
            display: inline-block;
            margin-left: 10px;
            padding: 4px 10px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--clr-terracotta);
            background: rgba(212, 97, 58, 0.1);
            border-radius: 6px;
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

        .admin-user {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-dark);
            background: var(--clr-cream);
            border-radius: 10px;
        }

        .admin-user svg {
            width: 18px;
            height: 18px;
            color: var(--clr-terracotta);
        }

        /* ========== MAIN CONTENT ========== */
        main {
            padding: 112px 0 80px;
            min-height: 100vh;
        }

        .page-header {
            margin-bottom: 48px;
            animation: fadeUp 0.5s ease;
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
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

        /* ========== ALERTS ========== */
        .alert {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 18px 22px;
            border-radius: 14px;
            margin-bottom: 32px;
            animation: slideIn 0.4s ease;
        }

        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .alert svg {
            flex-shrink: 0;
            width: 20px;
            height: 20px;
            margin-top: 2px;
        }

        .alert-success {
            background: rgba(122, 139, 116, 0.08);
            color: var(--clr-olive);
            border: 1px solid rgba(122, 139, 116, 0.2);
        }

        .alert-success svg {
            color: var(--clr-sage);
        }

        .alert-error {
            background: rgba(212, 97, 58, 0.08);
            color: var(--clr-clay);
            border: 1px solid rgba(212, 97, 58, 0.2);
        }

        .alert-error svg {
            color: var(--clr-terracotta);
        }

        /* ========== STATS GRID ========== */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 24px;
            margin-bottom: 56px;
        }

        .stat-card {
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 28px 32px;
            background: #fff;
            border-radius: 16px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
            transition: all 300ms ease;
            animation: cardFade 0.5s ease forwards;
            opacity: 0;
        }

        @keyframes cardFade {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .stat-card:nth-child(1) { animation-delay: 0.1s; }
        .stat-card:nth-child(2) { animation-delay: 0.2s; }
        .stat-card:nth-child(3) { animation-delay: 0.3s; }
        .stat-card:nth-child(4) { animation-delay: 0.4s; }

        .stat-card:hover {
            transform: translateY(-4px);
            box-shadow: var(--shadow-card-hover);
        }

        .stat-icon {
            flex-shrink: 0;
            width: 64px;
            height: 64px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, var(--clr-cream), rgba(212, 97, 58, 0.1));
            border-radius: 16px;
        }

        .stat-icon svg {
            width: 28px;
            height: 28px;
            color: var(--clr-terracotta);
        }

        .stat-content {
            flex: 1;
        }

        .stat-label {
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--clr-text-soft);
            margin-bottom: 6px;
        }

        .stat-value {
            font-family: var(--ff-display);
            font-size: 32px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.02em;
        }

        /* ========== TABS ========== */
        .admin-tabs {
            display: flex;
            gap: 12px;
            margin-bottom: 40px;
            padding-bottom: 4px;
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
            scrollbar-width: none;
        }

        .admin-tabs::-webkit-scrollbar {
            display: none;
        }

        .admin-tab {
            flex-shrink: 0;
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 14px 28px;
            font-family: inherit;
            font-size: 15px;
            font-weight: 600;
            color: var(--clr-text-soft);
            background: var(--clr-cream);
            border: 2px solid transparent;
            border-radius: 12px;
            cursor: pointer;
            transition: all 200ms ease;
            white-space: nowrap;
        }

        .admin-tab:hover {
            color: var(--clr-dark);
            background: var(--clr-stone);
        }

        .admin-tab.active {
            color: var(--clr-terracotta);
            background: rgba(212, 97, 58, 0.08);
            border-color: rgba(212, 97, 58, 0.2);
        }

        .admin-tab svg {
            width: 18px;
            height: 18px;
        }

        .tab-content {
            display: none;
            animation: fadeUp 0.4s ease;
        }

        .tab-content.active {
            display: block;
        }

        /* ========== CARDS ========== */
        .admin-card {
            background: #fff;
            border-radius: 18px;
            padding: 40px;
            margin-bottom: 32px;
            border: 1px solid rgba(0, 0, 0, 0.06);
            box-shadow: var(--shadow-card);
        }

        .card-title {
            font-family: var(--ff-display);
            font-size: 26px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
            margin-bottom: 32px;
            padding-bottom: 20px;
            border-bottom: 2px solid var(--clr-cream);
        }

        /* ========== FORMS ========== */
        .admin-form {
            max-width: 100%;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 24px;
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-text);
            margin-bottom: 10px;
            letter-spacing: 0.2px;
        }

        .required {
            color: var(--clr-terracotta);
            margin-left: 2px;
        }

        .form-control {
            width: 100%;
            padding: 14px 18px;
            font-family: inherit;
            font-size: 15px;
            color: var(--clr-text);
            background: var(--clr-warm-white);
            border: 2px solid var(--clr-stone);
            border-radius: 12px;
            outline: none;
            transition: all 200ms ease;
        }

        .form-control::placeholder {
            color: var(--clr-text-lighter);
        }

        .form-control:focus {
            border-color: var(--clr-terracotta);
            background: #fff;
            box-shadow: 0 0 0 4px rgba(212, 97, 58, 0.08);
        }

        textarea.form-control {
            min-height: 120px;
            resize: vertical;
        }

        select.form-control {
            cursor: pointer;
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg width='12' height='8' viewBox='0 0 12 8' fill='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M1 1.5L6 6.5L11 1.5' stroke='%236b6b6b' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 18px center;
            padding-right: 48px;
        }

        .form-helper {
            display: block;
            font-size: 13px;
            color: var(--clr-text-lighter);
            margin-top: 8px;
        }

        /* ========== BUTTONS ========== */
        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            padding: 14px 28px;
            font-family: inherit;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
            border: none;
            border-radius: 12px;
            cursor: pointer;
            transition: all 200ms ease;
            white-space: nowrap;
        }

        .btn svg {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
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

        .btn-secondary {
            color: var(--clr-text);
            background: var(--clr-cream);
            border: 1px solid var(--clr-stone);
        }

        .btn-secondary:hover {
            background: var(--clr-stone);
            transform: translateY(-1px);
        }

        .btn-danger {
            color: #fff;
            background: var(--clr-clay);
        }

        .btn-danger:hover {
            background: #6d2e19;
            transform: translateY(-1px);
        }

        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
        }

        .btn-sm svg {
            width: 14px;
            height: 14px;
        }

        /* ========== TABLE ========== */
        .table-responsive {
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
        }

        .admin-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }

        .admin-table thead tr {
            background: var(--clr-cream);
        }

        .admin-table th {
            padding: 16px 20px;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--clr-text-soft);
            text-align: left;
            white-space: nowrap;
        }

        .admin-table th:first-child {
            border-radius: 12px 0 0 0;
        }

        .admin-table th:last-child {
            border-radius: 0 12px 0 0;
        }

        .admin-table tbody tr {
            border-bottom: 1px solid var(--clr-stone);
            transition: background 150ms ease;
        }

        .admin-table tbody tr:hover {
            background: var(--clr-warm-white);
        }

        .admin-table tbody tr:last-child {
            border-bottom: none;
        }

        .admin-table td {
            padding: 20px;
            font-size: 14px;
            color: var(--clr-text);
            vertical-align: middle;
        }

        .table-image {
            width: 64px;
            height: 64px;
            object-fit: cover;
            border-radius: 10px;
            border: 2px solid var(--clr-stone);
        }

        .id-badge {
            display: inline-block;
            padding: 6px 12px;
            font-size: 12px;
            font-weight: 700;
            color: var(--clr-terracotta);
            background: rgba(212, 97, 58, 0.08);
            border-radius: 8px;
        }

        .category-badge {
            display: inline-block;
            padding: 6px 14px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--clr-dark);
            background: var(--clr-cream);
            border-radius: 8px;
        }

        .status-badge {
            display: inline-block;
            padding: 6px 14px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            border-radius: 8px;
        }

        .status-badge.pending {
            color: var(--clr-terracotta);
            background: rgba(212, 97, 58, 0.1);
        }

        .status-badge.dispatched {
            color: #2563eb;
            background: rgba(37, 99, 235, 0.1);
        }

        .status-badge.cancelled {
            color: var(--clr-clay);
            background: rgba(139, 58, 33, 0.1);
        }

        .status-select {
            padding: 8px 36px 8px 12px;
            font-size: 13px;
            font-weight: 600;
            color: var(--clr-text);
            background: var(--clr-warm-white);
            border: 2px solid var(--clr-stone);
            border-radius: 8px;
            cursor: pointer;
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg width='12' height='8' viewBox='0 0 12 8' fill='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M1 1.5L6 6.5L11 1.5' stroke='%236b6b6b' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 10px center;
            transition: all 200ms ease;
        }

        .status-select:hover {
            border-color: var(--clr-terracotta);
        }

        .status-select:focus {
            border-color: var(--clr-terracotta);
            background: #fff;
            box-shadow: 0 0 0 3px rgba(212, 97, 58, 0.08);
            outline: none;
        }

        .order-actions {
            display: flex;
            gap: 8px;
            align-items: center;
        }

        .description-cell {
            max-width: 300px;
            line-height: 1.5;
        }

        .address-cell {
            max-width: 250px;
            line-height: 1.5;
        }

        .action-cell {
            white-space: nowrap;
        }

        .action-cell .btn {
            margin-right: 8px;
        }

        .action-cell .btn:last-child {
            margin-right: 0;
        }

        .empty-row {
            text-align: center;
            padding: 60px 20px !important;
            color: var(--clr-text-lighter);
            font-style: italic;
        }

        /* ========== MODAL ========== */
        .modal {
            display: none;
            position: fixed;
            inset: 0;
            z-index: 9999;
            align-items: center;
            justify-content: center;
            padding: 20px;
            animation: fadeIn 0.2s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        .modal-overlay {
            position: absolute;
            inset: 0;
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(4px);
        }

        .modal-content {
            position: relative;
            width: 100%;
            max-width: 700px;
            max-height: 90vh;
            overflow-y: auto;
            background: #fff;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            animation: slideUp 0.3s ease;
        }

        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .modal-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 32px;
            padding-bottom: 20px;
            border-bottom: 2px solid var(--clr-cream);
        }

        .modal-header h2 {
            font-family: var(--ff-display);
            font-size: 28px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.01em;
        }

        .modal-close {
            flex-shrink: 0;
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--clr-cream);
            border: none;
            border-radius: 10px;
            cursor: pointer;
            transition: all 180ms ease;
        }

        .modal-close:hover {
            background: var(--clr-stone);
            transform: rotate(90deg);
        }

        .modal-close svg {
            width: 20px;
            height: 20px;
            color: var(--clr-text);
        }

        .modal-actions {
            display: flex;
            gap: 12px;
            justify-content: flex-end;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid var(--clr-stone);
        }

        /* ========== FOOTER ========== */
        .footer {
            padding: 48px 0 32px;
            background: var(--clr-dark);
            color: rgba(255, 255, 255, 0.7);
        }

        .footer-content {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            flex-wrap: wrap;
            gap: 32px;
            margin-bottom: 32px;
            padding-bottom: 32px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
        }

        .footer-brand h3 {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 8px;
        }

        .footer-brand p {
            font-size: 15px;
        }

        .footer-bottom {
            text-align: center;
        }

        .footer-bottom p {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.4);
        }

        /* ========== RESPONSIVE ========== */
        @media (max-width: 968px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 640px) {
            .container {
                padding: 0 20px;
            }

            .navbar .container {
                height: 64px;
            }

            .nav-brand h2 {
                font-size: 19px;
            }

            .admin-badge {
                display: none !important;
            }

            .nav-link span {
                display: none;
            }

            .nav-link {
                padding: 10px 14px;
            }

            .admin-user span {
                display: none;
            }

            main {
                padding: 96px 0 60px;
            }

            .page-title {
                font-size: 32px;
            }

            .admin-card {
                padding: 24px 20px;
                border-radius: 14px;
            }

            .card-title {
                font-size: 22px;
                margin-bottom: 24px;
            }

            .admin-tab {
                padding: 12px 20px;
            }

            .modal-content {
                padding: 28px 24px;
            }

            .modal-header h2 {
                font-size: 24px;
            }

            .table-responsive {
                margin: 0 -20px;
            }

            .admin-table {
                font-size: 13px;
            }

            .admin-table th,
            .admin-table td {
                padding: 12px 16px;
            }

            .action-cell .btn {
                display: flex;
                width: 100%;
                margin-bottom: 8px;
                margin-right: 0;
            }
        }
    </style>
</head>
<body>

<!-- ==================== NAVIGATION ==================== -->
<nav class="navbar" role="navigation" aria-label="Admin navigation">
    <div class="container">
        <div class="nav-brand">
            <a href="<%= request.getContextPath() %>/adminDashboard.jsp" aria-label="Admin Dashboard">
                <h2>FoodExpress <span class="admin-badge">Admin</span></h2>
            </a>
        </div>

        <ul class="nav-menu">
            <li class="admin-user">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                    <circle cx="12" cy="7" r="4"></circle>
                </svg>
                <span><%= adminUsername %></span>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/" class="nav-link">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                        <polyline points="9 22 9 12 15 12 15 22"></polyline>
                    </svg>
                    <span>View Site</span>
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/adminLogout" class="nav-link">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
                        <polyline points="16 17 21 12 16 7"></polyline>
                        <line x1="21" y1="12" x2="9" y2="12"></line>
                    </svg>
                    <span>Logout</span>
                </a>
            </li>
        </ul>
    </div>
</nav>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <div class="container">
        <div class="page-header">
            <h1 class="page-title">Dashboard</h1>
            <p class="page-subtitle">Manage your food delivery platform</p>
        </div>

        <!-- Alerts -->
        <% String success = (String) request.getAttribute("success"); %>
        <% if (success != null) { %>
        <div class="alert alert-success" role="alert">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <polyline points="20 6 9 17 4 12"></polyline>
            </svg>
            <span><%= success %></span>
        </div>
        <% } %>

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

        <!-- Statistics Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10"></circle>
                        <path d="M8 14s1.5 2 4 2 4-2 4-2"></path>
                        <line x1="9" y1="9" x2="9.01" y2="9"></line>
                        <line x1="15" y1="9" x2="15.01" y2="9"></line>
                    </svg>
                </div>
                <div class="stat-content">
                    <div class="stat-label">Total Items</div>
                    <div class="stat-value"><%= foodItems.size() %></div>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="3" width="7" height="7"></rect>
                        <rect x="14" y="3" width="7" height="7"></rect>
                        <rect x="14" y="14" width="7" height="7"></rect>
                        <rect x="3" y="14" width="7" height="7"></rect>
                    </svg>
                </div>
                <div class="stat-content">
                    <div class="stat-label">Total Orders</div>
                    <div class="stat-value"><%= orders.size() %></div>
                </div>
            </div>
        </div>

        <!-- Tab Navigation -->
        <div class="admin-tabs">
            <button class="admin-tab active" onclick="showTab('foodItems', this)" role="tab" aria-selected="true">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <circle cx="12" cy="12" r="10"></circle>
                    <path d="M8 14s1.5 2 4 2 4-2 4-2"></path>
                    <line x1="9" y1="9" x2="9.01" y2="9"></line>
                    <line x1="15" y1="9" x2="15.01" y2="9"></line>
                </svg>
                <span>Food Items (<%= foodItems.size() %>)</span>
            </button>
            <button class="admin-tab" onclick="showTab('orders', this)" role="tab" aria-selected="false">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <rect x="3" y="3" width="7" height="7"></rect>
                    <rect x="14" y="3" width="7" height="7"></rect>
                    <rect x="14" y="14" width="7" height="7"></rect>
                    <rect x="3" y="14" width="7" height="7"></rect>
                </svg>
                <span>Orders (<%= orders.size() %>)</span>
            </button>
            <button class="admin-tab" onclick="showTab('deliveryPricing', this)" role="tab" aria-selected="false">
                <span>Delivery Charges</span>
            </button>
        </div>

        <!-- Food Items Tab -->
        <div id="foodItems" class="tab-content active" role="tabpanel">
            <!-- Add Food Item Form -->
            <div class="admin-card">
                <h2 class="card-title">Add New Food Item</h2>
                <form action="<%= request.getContextPath() %>/addFood" method="post" enctype="multipart/form-data" class="admin-form">
                    <div class="form-grid">
                        <div class="form-group">
                            <label for="name" class="form-label">
                                Food Name
                                <span class="required">*</span>
                            </label>
                            <input type="text"
                                   id="name"
                                   name="name"
                                   class="form-control"
                                   required
                                   placeholder="e.g., Chicken Momo">
                        </div>

                        <div class="form-group">
                            <label for="price" class="form-label">
                                Price (NPR)
                                <span class="required">*</span>
                            </label>
                            <input type="number"
                                   id="price"
                                   name="price"
                                   class="form-control"
                                   step="0.01"
                                   min="0"
                                   required
                                   placeholder="250">
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="description" class="form-label">
                            Description
                            <span class="required">*</span>
                        </label>
                        <textarea id="description"
                                  name="description"
                                  class="form-control"
                                  rows="3"
                                  required
                                  placeholder="Describe the food item in detail..."></textarea>
                    </div>

                    <div class="form-grid">
                        <div class="form-group">
                            <label for="category" class="form-label">
                                Category
                                <span class="required">*</span>
                            </label>
                            <select id="category" name="category" class="form-control" required>
                                <option value="">Select Category</option>
                                <option value="Nepali">Nepali</option>
                                <option value="Indian">Indian</option>
                                <option value="Beverages">Beverages</option>
                                <option value="Desserts">Desserts</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label for="image" class="form-label">
                                Image
                            </label>
                            <input type="file"
                                   id="image"
                                   name="image"
                                   class="form-control"
                                   accept="image/*">
                            <small class="form-helper">Leave empty to use placeholder image</small>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <line x1="12" y1="5" x2="12" y2="19"></line>
                            <line x1="5" y1="12" x2="19" y2="12"></line>
                        </svg>
                        <span>Add Food Item</span>
                    </button>
                </form>
            </div>

            <!-- Food Items List -->
            <div class="admin-card">
                <h2 class="card-title">All Food Items</h2>
                <div class="table-responsive">
                    <table class="admin-table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>Image</th>
                            <th>Name</th>
                            <th>Description</th>
                            <th>Price</th>
                            <th>Category</th>
                            <th>Actions</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% if (foodItems.isEmpty()) { %>
                        <tr>
                            <td colspan="7" class="empty-row">No food items found. Add some items above.</td>
                        </tr>
                        <% } else { %>
                        <% for (FoodItem item : foodItems) {
                            String desc = item.getDescription();
                            String shortDesc = desc.length() > 50 ? desc.substring(0, 50) + "..." : desc;
                            String escapedName = item.getName().replace("'", "\\'").replace("\"", "&quot;");
                            String escapedDesc = desc.replace("'", "\\'").replace("\"", "&quot;").replace("\n", " ").replace("\r", "");
                        %>
                        <tr>
                            <td><span class="id-badge">#<%= item.getItemId() %></span></td>
                            <td>
                                <img src="<%= request.getContextPath() %>/uploads/<%= item.getImage() %>"
                                     alt="<%= item.getName() %>"
                                     class="table-image"
                                     onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=100&h=100&fit=crop'">
                            </td>
                            <td><strong><%= item.getName() %></strong></td>
                            <td class="description-cell"><%= shortDesc %></td>
                            <td><strong>NPR <%= item.getPrice() %></strong></td>
                            <td><span class="category-badge"><%= item.getCategory() %></span></td>
                            <td class="action-cell">
                                <button onclick="editItem(<%= item.getItemId() %>, '<%= escapedName %>', '<%= escapedDesc %>', <%= item.getPrice() %>, '<%= item.getCategory() %>', '<%= item.getImage() %>')"
                                        class="btn btn-sm btn-secondary">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path>
                                        <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path>
                                    </svg>
                                    <span>Edit</span>
                                </button>
                                <a href="<%= request.getContextPath() %>/deleteFood?id=<%= item.getItemId() %>"
                                   class="btn btn-sm btn-danger"
                                   onclick="return confirm('Are you sure you want to delete <%= escapedName %>?')">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <polyline points="3 6 5 6 21 6"></polyline>
                                        <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
                                    </svg>
                                    <span>Delete</span>
                                </a>
                            </td>
                        </tr>
                        <% } %>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Orders Tab -->
        <div id="orders" class="tab-content" role="tabpanel">
            <div class="admin-card">
                <h2 class="card-title">All Orders</h2>
                <div class="table-responsive">
                    <table class="admin-table">
                        <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Customer</th>
                            <th>Phone</th>
                            <th>Address</th>
                            <th>Distance</th>
                            <th>Delivery Fee</th>
                            <th>Total</th>
                            <th>Payment</th>
                            <th>Date</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% if (orders.isEmpty()) { %>
                        <tr>
                            <td colspan="11" class="empty-row">No orders found yet.</td>
                        </tr>
                        <% } else { %>
                        <% for (Order order : orders) {
                            String currentStatus = order.getStatus();
                            String statusClass = currentStatus.toLowerCase().replace(" ", "-");
                        %>
                        <tr>
                            <td>
                                <span class="id-badge">#<%= order.getOrderId() %></span>
                                <details>
                                    <summary>View items</summary>
                                    <ul>
                                        <% for (OrderDetail detail : orderDAO.getOrderDetails(order.getOrderId())) { %>
                                        <li><%= detail.getQuantity() %> × <%= detail.getItemName() %>
                                            — NPR <%= detail.getPrice().multiply(java.math.BigDecimal.valueOf(detail.getQuantity())) %></li>
                                        <% } %>
                                    </ul>
                                </details>
                            </td>
                            <td><strong><%= order.getCustomerName() %></strong></td>
                            <td><%= order.getPhone() %></td>
                            <td class="address-cell"><%= order.getAddress() %></td>
                            <td><%= order.getDeliveryDistanceKm() == null ? "N/A" : order.getDeliveryDistanceKm() + " km" %></td>
                            <td>NPR <%= order.getDeliveryFee() == null ? "0.00" : order.getDeliveryFee() %></td>
                            <td><strong>NPR <%= order.getTotalPrice() %></strong></td>
                            <td><%= order.getPaymentMethod() %></td>
                            <td><%= order.getOrderDate() %></td>
                            <td><span class="status-badge <%= statusClass %>"><%= currentStatus %></span></td>
                            <td class="action-cell">
                                <form action="<%= request.getContextPath() %>/updateOrderStatus.jsp" method="post" class="order-actions" style="margin: 0;">
                                    <input type="hidden" name="orderId" value="<%= order.getOrderId() %>">
                                    <select name="status" class="status-select" required>
                                        <option value="Pending" <%= currentStatus.equals("Pending") ? "selected" : "" %>>Pending</option>
                                        <option value="Dispatched" <%= currentStatus.equals("Dispatched") ? "selected" : "" %>>Dispatched</option>
                                        <option value="Cancelled" <%= currentStatus.equals("Cancelled") ? "selected" : "" %>>Cancelled</option>
                                    </select>
                                    <button type="submit" class="btn btn-sm btn-primary">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                            <polyline points="20 6 9 17 4 12"></polyline>
                                        </svg>
                                        <span>Update</span>
                                    </button>
                                </form>
                            </td>
                        </tr>
                        <% } %>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
            <div id="deliveryPricing" class="tab-content" role="tabpanel">
                <div class="admin-card">
                    <h2 class="card-title">Delivery Charge Management</h2>
                    <% if (deliveryPricingError != null || deliveryPricingLoadError != null) { %>
                    <div class="alert alert-error" role="alert"><%= deliveryPricingError != null ? deliveryPricingError : deliveryPricingLoadError %></div>
                    <% } else if (deliveryPricingSuccess != null) { %>
                    <div class="alert alert-success" role="status"><%= deliveryPricingSuccess %></div>
                    <% } %>
                    <% if (deliveryPricing != null) { %>
                    <form action="<%= request.getContextPath() %>/deliveryPricing" method="post" class="admin-form">
                        <div class="form-grid">
                            <div class="form-group">
                                <label for="baseFee" class="form-label">Base delivery fee (NPR, optional)</label>
                                <input type="number" id="baseFee" name="baseFee" class="form-control"
                                       min="0" max="100000" step="0.01" value="<%= deliveryPricing.getBaseFee() %>">
                            </div>
                            <div class="form-group">
                                <label for="perKmRate" class="form-label">Delivery charge per kilometer (NPR/km)</label>
                                <input type="number" id="perKmRate" name="perKmRate" class="form-control"
                                       min="0" max="100000" step="0.01" value="<%= deliveryPricing.getPerKmRate() %>" required>
                            </div>
                            <div class="form-group">
                                <label for="minimumFee" class="form-label">Minimum delivery charge (NPR)</label>
                                <input type="number" id="minimumFee" name="minimumFee" class="form-control"
                                       min="0" max="100000" step="0.01" value="<%= deliveryPricing.getMinimumFee() %>" required>
                            </div>
                            <div class="form-group">
                                <label for="maxDistanceKm" class="form-label">Maximum delivery distance (km)</label>
                                <input type="number" id="maxDistanceKm" name="maxDistanceKm" class="form-control"
                                       min="0.01" max="500" step="0.01" value="<%= deliveryPricing.getMaxDistanceKm() %>" required>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">
                                <input type="checkbox" name="enabled" <%= deliveryPricing.isEnabled() ? "checked" : "" %>>
                                Accept delivery orders
                            </label>
                        </div>
                        <button type="submit" class="btn btn-primary">Save Delivery Pricing</button>
                    </form>
                    <% } %>
                </div>
            </div>
    </div>
</main>

<!-- ==================== EDIT MODAL ==================== -->
<div id="editModal" class="modal" role="dialog" aria-labelledby="editModalTitle" aria-hidden="true">
    <div class="modal-overlay" onclick="closeEditModal()"></div>
    <div class="modal-content">
        <div class="modal-header">
            <h2 id="editModalTitle">Edit Food Item</h2>
            <button class="modal-close" onclick="closeEditModal()" aria-label="Close modal">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="18" y1="6" x2="6" y2="18"></line>
                    <line x1="6" y1="6" x2="18" y2="18"></line>
                </svg>
            </button>
        </div>

        <form action="<%= request.getContextPath() %>/updateFood" method="post" enctype="multipart/form-data" class="admin-form">
            <input type="hidden" id="editItemId" name="itemId">
            <input type="hidden" id="editCurrentImage" name="currentImage">

            <div class="form-grid">
                <div class="form-group">
                    <label for="editName" class="form-label">
                        Food Name
                        <span class="required">*</span>
                    </label>
                    <input type="text" id="editName" name="name" class="form-control" required>
                </div>

                <div class="form-group">
                    <label for="editPrice" class="form-label">
                        Price (NPR)
                        <span class="required">*</span>
                    </label>
                    <input type="number"
                           id="editPrice"
                           name="price"
                           class="form-control"
                           step="0.01"
                           min="0"
                           required>
                </div>
            </div>

            <div class="form-group">
                <label for="editDescription" class="form-label">
                    Description
                    <span class="required">*</span>
                </label>
                <textarea id="editDescription"
                          name="description"
                          class="form-control"
                          rows="3"
                          required></textarea>
            </div>

            <div class="form-grid">
                <div class="form-group">
                    <label for="editCategory" class="form-label">
                        Category
                        <span class="required">*</span>
                    </label>
                    <select id="editCategory" name="category" class="form-control" required>
                        <option value="Nepali">Nepali</option>
                        <option value="Indian">Indian</option>
                        <option value="Beverages">Beverages</option>
                        <option value="Desserts">Desserts</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="editImage" class="form-label">
                        New Image
                    </label>
                    <input type="file"
                           id="editImage"
                           name="image"
                           class="form-control"
                           accept="image/*">
                    <small class="form-helper">Leave empty to keep current image</small>
                </div>
            </div>

            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="closeEditModal()">
                    <span>Cancel</span>
                </button>
                <button type="submit" class="btn btn-primary">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <polyline points="20 6 9 17 4 12"></polyline>
                    </svg>
                    <span>Update Item</span>
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ==================== FOOTER ==================== -->
<footer class="footer" role="contentinfo">
    <div class="container">
        <div class="footer-content">
            <div class="footer-brand">
                <h3>FoodExpress Admin</h3>
                <p>Management Dashboard</p>
            </div>
        </div>
        <div class="footer-bottom">
            <p>&copy; 2024 FoodExpress. All rights reserved.</p>
        </div>
    </div>
</footer>

<script>
    function showTab(tabName, btn) {
        // Hide all tabs
        var tabs = document.getElementsByClassName('tab-content');
        for (var i = 0; i < tabs.length; i++) {
            tabs[i].classList.remove('active');
        }

        // Remove active from all buttons
        var buttons = document.getElementsByClassName('admin-tab');
        for (var i = 0; i < buttons.length; i++) {
            buttons[i].classList.remove('active');
            buttons[i].setAttribute('aria-selected', 'false');
        }

        // Show selected tab and activate button
        document.getElementById(tabName).classList.add('active');
        btn.classList.add('active');
        btn.setAttribute('aria-selected', 'true');
    }

    <% if ("deliveryPricing".equals(activeAdminTab)) { %>
    showTab('deliveryPricing', document.querySelector('.admin-tab[onclick*="deliveryPricing"]'));
    <% } %>

    function editItem(itemId, name, description, price, category, image) {
        document.getElementById('editItemId').value = itemId;
        document.getElementById('editName').value = name;
        document.getElementById('editDescription').value = description;
        document.getElementById('editPrice').value = price;
        document.getElementById('editCategory').value = category;
        document.getElementById('editCurrentImage').value = image;

        var modal = document.getElementById('editModal');
        modal.style.display = 'flex';
        modal.setAttribute('aria-hidden', 'false');

        // Focus first input
        document.getElementById('editName').focus();
    }

    function closeEditModal() {
        var modal = document.getElementById('editModal');
        modal.style.display = 'none';
        modal.setAttribute('aria-hidden', 'true');
    }

    // Close modal on ESC key
    document.addEventListener('keydown', function(event) {
        if (event.key === 'Escape') {
            closeEditModal();
        }
    });
</script>

</body>
</html>
