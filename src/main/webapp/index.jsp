<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList" %>
<%@ page import="com.fooddelivery.dao.FoodItemDAO, com.fooddelivery.dao.CartDAO" %>
<%@ page import="com.fooddelivery.model.FoodItem" %>
<%
    // Prevent page caching
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // Initialize DAOs
    FoodItemDAO foodItemDAO = new FoodItemDAO();
    CartDAO cartDAO = new CartDAO();

    // Get parameters
    String searchQuery = request.getParameter("search");
    String category = request.getParameter("category");

    // Fetch data
    List<FoodItem> foodItems = new ArrayList<>();
    List<String> categories = new ArrayList<>();
    int cartCount = 0;

    try {
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            foodItems = foodItemDAO.searchFoodItems(searchQuery);
        } else if (category != null && !category.trim().isEmpty()) {
            foodItems = foodItemDAO.getFoodItemsByCategory(category);
        } else {
            foodItems = foodItemDAO.getAllFoodItems();
        }

        categories = foodItemDAO.getAllCategories();
        Object cartKeyValue = session.getAttribute("cartKey");
        String cartKey = cartKeyValue instanceof String ? (String) cartKeyValue : session.getId();
        cartCount = cartDAO.getCartItemCount(cartKey);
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
    <meta name="description" content="Order delicious food online from FoodExpress. Fresh ingredients, fast delivery.">
    <title>FoodExpress - Order Food Online</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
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
            --ff-numbers: 'DM Sans', -apple-system, BlinkMacSystemFont, sans-serif;

            --shadow-soft: 0 2px 8px rgba(0, 0, 0, 0.06);
            --shadow-medium: 0 4px 16px rgba(0, 0, 0, 0.08);
            --shadow-strong: 0 8px 32px rgba(0, 0, 0, 0.12);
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
            overflow-x: hidden;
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
            font-family: var(--ff-numbers);
            font-size: 12px;
            font-weight: 600;
            font-variant-numeric: tabular-nums;
            color: #fff;
            background: var(--clr-terracotta);
            border-radius: 11px;
        }

        /* ========== HERO ========== */
        .hero {
            position: relative;
            height: 100vh;
            min-height: 700px;
            display: flex;
            align-items: center;
            background: var(--clr-warm-white);
            overflow: hidden;
        }

        .hero-parallax-bg {
            position: absolute;
            inset: 0;
            z-index: 0;
            overflow: hidden;
        }

        .parallax-layer {
            position: absolute;
            will-change: transform;
            transition: transform 0.1s ease-out;
        }

        .parallax-orb-1 {
            top: 10%;
            left: 15%;
            width: 400px;
            height: 400px;
            background: radial-gradient(circle, rgba(212, 97, 58, 0.08) 0%, transparent 70%);
            border-radius: 50%;
            filter: blur(40px);
        }

        .parallax-orb-2 {
            bottom: 10%;
            right: 10%;
            width: 500px;
            height: 500px;
            background: radial-gradient(circle, rgba(122, 139, 116, 0.08) 0%, transparent 70%);
            border-radius: 50%;
            filter: blur(50px);
        }

        .parallax-orb-3 {
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 600px;
            height: 600px;
            background: radial-gradient(circle, rgba(232, 227, 218, 0.5) 0%, transparent 70%);
            border-radius: 50%;
            filter: blur(60px);
        }

        .parallax-shape {
            position: absolute;
            opacity: 0.15;
        }

        .parallax-shape-1 {
            top: 15%;
            right: 20%;
            width: 60px;
            height: 60px;
            border: 3px solid var(--clr-terracotta);
            border-radius: 50%;
        }

        .parallax-shape-2 {
            bottom: 25%;
            left: 8%;
            width: 40px;
            height: 40px;
            background: var(--clr-sage);
            border-radius: 8px;
            transform: rotate(45deg);
        }

        .parallax-shape-3 {
            top: 40%;
            left: 5%;
            width: 80px;
            height: 3px;
            background: linear-gradient(90deg, var(--clr-terracotta), transparent);
            border-radius: 2px;
        }

        .parallax-shape-4 {
            bottom: 15%;
            right: 5%;
            width: 50px;
            height: 50px;
            border: 2px solid var(--clr-sage);
            border-radius: 12px;
        }

        .hero-grid {
            position: relative;
            z-index: 2;
            display: grid;
            grid-template-columns: 1.1fr 0.9fr;
            gap: 80px;
            align-items: center;
            padding-top: 72px;
        }

        .hero-content {
            position: relative;
            z-index: 2;
        }

        .hero-content::before {
            content: '';
            position: absolute;
            top: -40px;
            left: -32px;
            width: 120px;
            height: 6px;
            background: linear-gradient(90deg, var(--clr-terracotta), transparent);
            border-radius: 3px;
            opacity: 0;
            animation: slideIn 0.6s cubic-bezier(0.34, 1.56, 0.64, 1) 0.3s forwards;
        }

        @keyframes slideIn {
            to {
                opacity: 1;
                transform: translateX(0);
            }
            from {
                opacity: 0;
                transform: translateX(-20px);
            }
        }

        .hero-label {
            display: inline-block;
            margin-bottom: 24px;
            padding: 0;
            font-size: 13px;
            font-weight: 700;
            color: var(--clr-terracotta);
            text-transform: uppercase;
            letter-spacing: 3px;
            opacity: 0;
            animation: fadeUp 0.5s ease 0.4s forwards;
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(12px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .hero h1 {
            font-family: var(--ff-display);
            font-size: clamp(48px, 6vw, 76px);
            font-weight: 600;
            line-height: 1.08;
            letter-spacing: -0.03em;
            color: var(--clr-dark);
            margin-bottom: 28px;
            opacity: 0;
            animation: fadeUp 0.6s ease 0.5s forwards;
        }

        .hero h1 em {
            font-style: italic;
            font-weight: 400;
            color: var(--clr-terracotta);
            position: relative;
        }

        .hero-subtitle {
            font-size: 18px;
            font-weight: 400;
            color: var(--clr-text-soft);
            line-height: 1.75;
            max-width: 520px;
            margin-bottom: 44px;
            opacity: 0;
            animation: fadeUp 0.6s ease 0.6s forwards;
        }

        .search-form {
            display: flex;
            gap: 12px;
            max-width: 540px;
            margin-bottom: 52px;
            opacity: 0;
            animation: fadeUp 0.6s ease 0.7s forwards;
        }

        .search-wrapper {
            flex: 1;
            position: relative;
        }

        .search-wrapper svg {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
            width: 20px;
            height: 20px;
            color: var(--clr-text-lighter);
            pointer-events: none;
        }

        .search-input {
            width: 100%;
            height: 58px;
            padding: 0 22px 0 52px;
            font-family: inherit;
            font-size: 16px;
            color: var(--clr-text);
            background: #fff;
            border: 2px solid var(--clr-stone);
            border-radius: 14px;
            outline: none;
            transition: all 200ms ease;
        }

        .search-input::placeholder {
            color: var(--clr-text-lighter);
        }

        .search-input:focus {
            border-color: var(--clr-terracotta);
            background: var(--clr-warm-white);
            box-shadow: 0 0 0 4px rgba(212, 97, 58, 0.08);
        }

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

        .btn-search {
            height: 58px;
            padding: 0 32px;
        }

        .btn-search svg {
            width: 18px;
            height: 18px;
        }

        .btn-search span {
            display: none;
        }

        @media (min-width: 480px) {
            .btn-search span {
                display: inline;
            }
        }

        .hero-info {
            display: flex;
            gap: 48px;
            opacity: 0;
            animation: fadeUp 0.6s ease 0.8s forwards;
        }

        .hero-info-item {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .hero-info-value {
            font-family: var(--ff-numbers);
            font-size: 32px;
            font-weight: 700;
            font-variant-numeric: tabular-nums;
            color: var(--clr-dark);
            letter-spacing: -0.02em;
        }

        .hero-info-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--clr-text-soft);
            text-transform: uppercase;
            letter-spacing: 1.5px;
        }

        .hero-visual {
            position: relative;
            height: 560px;
            opacity: 0;
            animation: fadeScale 0.8s cubic-bezier(0.34, 1.56, 0.64, 1) 0.5s forwards;
        }

        @keyframes fadeScale {
            from {
                opacity: 0;
                transform: scale(0.92);
            }
            to {
                opacity: 1;
                transform: scale(1);
            }
        }

        .hero-image-main {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 480px;
            height: 480px;
            border-radius: 50%;
            overflow: hidden;
            border: 10px solid var(--clr-cream);
            box-shadow:
                    0 8px 24px rgba(0, 0, 0, 0.08),
                    0 24px 64px rgba(0, 0, 0, 0.12),
                    0 0 0 1px rgba(212, 97, 58, 0.05);
            will-change: transform;
        }

        .hero-image-main img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .hero-card {
            position: absolute;
            padding: 18px 22px;
            background: rgba(255, 255, 255, 0.98);
            border-radius: 18px;
            box-shadow:
                    0 2px 8px rgba(0, 0, 0, 0.04),
                    0 12px 32px rgba(0, 0, 0, 0.08);
            backdrop-filter: blur(20px);
            animation: float 6s ease-in-out infinite;
            will-change: transform;
        }

        @keyframes float {
            0%, 100% { transform: translateY(0) rotate(0deg); }
            50% { transform: translateY(-12px) rotate(1deg); }
        }

        .hero-card-1 {
            top: 50px;
            right: 30px;
            animation-delay: 0s;
        }

        .hero-card-2 {
            bottom: 70px;
            left: 10px;
            animation-delay: 2s;
        }

        .hero-card-icon {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 8px;
        }

        .hero-card-icon-circle {
            width: 42px;
            height: 42px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, var(--clr-cream), rgba(212, 97, 58, 0.1));
            border-radius: 12px;
        }

        .hero-card-icon svg {
            width: 20px;
            height: 20px;
            color: var(--clr-terracotta);
        }

        .hero-card-title {
            font-family: var(--ff-display);
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-dark);
            margin-bottom: 2px;
        }

        .hero-card-text {
            font-size: 12px;
            color: var(--clr-text-soft);
            line-height: 1.5;
        }

        .hero-card-rating {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-top: 8px;
        }

        .stars {
            display: flex;
            gap: 1px;
        }

        .star {
            width: 14px;
            height: 14px;
            color: #fbbf24;
        }

        .hero-card-rating span {
            font-family: var(--ff-numbers);
            font-size: 13px;
            font-weight: 700;
            font-variant-numeric: tabular-nums;
            color: var(--clr-dark);
        }

        /* ========== CATEGORIES ========== */
        .categories {
            padding: 24px 0;
            background: var(--clr-warm-white);
            border-top: 1px solid rgba(212, 97, 58, 0.08);
            border-bottom: 1px solid rgba(212, 97, 58, 0.08);
            position: sticky;
            top: 72px;
            z-index: 100;
            backdrop-filter: blur(20px) saturate(180%);
            -webkit-backdrop-filter: blur(20px) saturate(180%);
        }

        .category-filter {
            display: flex;
            gap: 12px;
            overflow-x: auto;
            padding-bottom: 4px;
            -webkit-overflow-scrolling: touch;
            scrollbar-width: none;
        }

        .category-filter::-webkit-scrollbar {
            display: none;
        }

        .category-btn {
            flex-shrink: 0;
            padding: 12px 26px;
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-text-soft);
            text-decoration: none;
            background: var(--clr-cream);
            border: 2px solid transparent;
            border-radius: 12px;
            transition: all 180ms ease;
            white-space: nowrap;
            cursor: pointer;
        }

        .category-btn:hover {
            color: var(--clr-dark);
            background: var(--clr-stone);
        }

        .category-btn.active {
            color: var(--clr-terracotta);
            background: rgba(212, 97, 58, 0.08);
            border-color: rgba(212, 97, 58, 0.2);
        }

        /* ========== MAIN CONTENT ========== */
        main {
            padding: 64px 0 100px;
            min-height: 60vh;
            background: var(--clr-warm-white);
        }

        .section-header {
            margin-bottom: 48px;
        }

        .section-title {
            font-family: var(--ff-display);
            font-size: 36px;
            font-weight: 600;
            letter-spacing: -0.02em;
            color: var(--clr-dark);
        }

        /* ========== PREMIUM FOOD CARD REDESIGN ========== */
        .food-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 32px;
            opacity: 1;
            transition: opacity 0.3s ease;
        }

        .food-grid.loading {
            opacity: 0.5;
            pointer-events: none;
        }

        /* Premium Food Card */
        .food-card {
            position: relative;
            display: flex;
            flex-direction: column;
            background: #fff;
            border-radius: 20px;
            overflow: hidden;
            border: 1px solid rgba(0, 0, 0, 0.04);
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.02), 0 12px 24px rgba(0, 0, 0, 0.04);
            transition: all 350ms cubic-bezier(0.4, 0, 0.2, 1);
            opacity: 0;
            animation: cardFade 0.5s ease forwards;
        }

        .food-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--clr-terracotta), var(--clr-rust));
            opacity: 0;
            transition: opacity 350ms ease;
        }

        .food-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 12px 24px rgba(0, 0, 0, 0.08), 0 24px 48px rgba(0, 0, 0, 0.12);
            border-color: rgba(212, 97, 58, 0.1);
        }

        .food-card:hover::before {
            opacity: 1;
        }

        @keyframes cardFade {
            from {
                opacity: 0;
                transform: translateY(24px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .food-card:nth-child(1) { animation-delay: 0.05s; }
        .food-card:nth-child(2) { animation-delay: 0.1s; }
        .food-card:nth-child(3) { animation-delay: 0.15s; }
        .food-card:nth-child(4) { animation-delay: 0.2s; }
        .food-card:nth-child(5) { animation-delay: 0.25s; }
        .food-card:nth-child(6) { animation-delay: 0.3s; }

        .food-image {
            position: relative;
            aspect-ratio: 4 / 3;
            overflow: hidden;
            background: linear-gradient(135deg, #f9f9f9 0%, #efefef 100%);
        }

        .food-image::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(180deg, transparent 0%, rgba(0,0,0,0.02) 100%);
            pointer-events: none;
        }

        .food-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 650ms cubic-bezier(0.4, 0, 0.2, 1);
        }

        .food-card:hover .food-image img {
            transform: scale(1.1);
        }

        .category-badge {
            position: absolute;
            top: 16px;
            left: 16px;
            padding: 8px 16px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1.2px;
            color: var(--clr-dark);
            background: rgba(255, 255, 255, 0.98);
            border-radius: 8px;
            backdrop-filter: blur(12px);
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            z-index: 2;
        }

        .food-info {
            flex: 1;
            display: flex;
            flex-direction: column;
            padding: 24px;
            gap: 16px;
        }

        .food-header {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .food-name {
            font-family: var(--ff-display);
            font-size: 22px;
            font-weight: 600;
            color: var(--clr-dark);
            line-height: 1.3;
            letter-spacing: -0.02em;
            transition: color 200ms ease;
        }

        .food-card:hover .food-name {
            color: var(--clr-terracotta);
        }

        .food-meta {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .food-rating {
            display: flex;
            align-items: center;
            gap: 5px;
            padding: 6px 12px;
            font-family: var(--ff-numbers);
            font-size: 13px;
            font-weight: 600;
            font-variant-numeric: tabular-nums;
            color: var(--clr-dark);
            background: linear-gradient(135deg, #fef3c7, #fde68a);
            border-radius: 8px;
        }

        .food-rating svg {
            width: 14px;
            height: 14px;
            color: #f59e0b;
        }

        .food-time {
            display: flex;
            align-items: center;
            gap: 5px;
            padding: 6px 12px;
            font-size: 13px;
            font-weight: 500;
            color: var(--clr-text-soft);
            background: var(--clr-cream);
            border-radius: 8px;
        }

        .food-time svg {
            width: 14px;
            height: 14px;
            color: var(--clr-terracotta);
        }

        .food-description {
            flex: 1;
            font-size: 14px;
            color: var(--clr-text-soft);
            line-height: 1.7;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .food-divider {
            height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0,0,0,0.06), transparent);
        }

        .food-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .price-container {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .price-label {
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--clr-text-lighter);
        }

        .price {
            display: flex;
            align-items: baseline;
            gap: 4px;
        }

        .price-currency {
            font-family: var(--ff-numbers);
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-text-soft);
        }

        .price-amount {
            font-family: var(--ff-numbers);
            font-size: 28px;
            font-weight: 700;
            font-variant-numeric: tabular-nums;
            color: var(--clr-dark);
            letter-spacing: -0.03em;
            line-height: 1;
        }

        .price-decimal {
            font-size: 18px;
            color: var(--clr-text-soft);
        }

        .add-to-cart-form {
            display: grid;
            grid-template-columns: auto 1fr;
            gap: 10px;
            margin-top: 20px;
        }

        .quantity-selector {
            position: relative;
        }

        .quantity-label {
            position: absolute;
            top: -8px;
            left: 12px;
            padding: 0 6px;
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--clr-terracotta);
            background: #fff;
            z-index: 1;
        }

        .quantity-input {
            width: 80px;
            height: 52px;
            padding: 0 12px;
            font-family: var(--ff-numbers);
            font-size: 16px;
            font-weight: 700;
            font-variant-numeric: tabular-nums;
            text-align: center;
            color: var(--clr-text);
            background: #fff;
            border: 2px solid var(--clr-stone);
            border-radius: 12px;
            outline: none;
            transition: all 200ms ease;
        }

        .quantity-input:focus {
            border-color: var(--clr-terracotta);
            box-shadow: 0 0 0 4px rgba(212, 97, 58, 0.08);
        }

        .btn-add-to-cart {
            height: 52px;
            padding: 0 24px;
            font-size: 14px;
            font-weight: 700;
            position: relative;
            overflow: hidden;
            border-radius: 12px;
            background: linear-gradient(135deg, var(--clr-terracotta), var(--clr-rust));
        }

        .btn-add-to-cart::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(135deg, var(--clr-rust), var(--clr-clay));
            opacity: 0;
            /*transition: opacity 200ms ease;*/
        }

        .btn-add-to-cart:hover::before {
            opacity: 1;
        }

        .btn-add-to-cart span,
        .btn-add-to-cart svg {
            position: relative;
            z-index: 1;
        }

        .btn-add-to-cart svg {
            width: 18px;
            height: 18px;
        }

        /* ========== EMPTY STATE ========== */
        .empty-state {
            text-align: center;
            padding: 100px 24px;
            animation: cardFade 0.5s ease forwards;
        }

        .empty-state-icon {
            width: 88px;
            height: 88px;
            margin: 0 auto 28px;
            background: var(--clr-cream);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .empty-state-icon svg {
            width: 44px;
            height: 44px;
            color: var(--clr-text-lighter);
        }

        .empty-state h3 {
            font-family: var(--ff-display);
            font-size: 24px;
            font-weight: 600;
            color: var(--clr-dark);
            margin-bottom: 10px;
        }

        .empty-state p {
            font-size: 16px;
            color: var(--clr-text-soft);
            margin-bottom: 32px;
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
            cursor: pointer;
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

        /* ========== ENHANCED ABOUT MODAL ========== */
        .modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, 0.75);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            z-index: 10000;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            opacity: 0;
            visibility: hidden;
            transition: all 400ms cubic-bezier(0.4, 0, 0.2, 1);
        }

        .modal-overlay.active {
            opacity: 1;
            visibility: visible;
        }

        .modal-content {
            background: #fff;
            border-radius: 24px;
            max-width: 680px;
            width: 100%;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 24px 64px rgba(0, 0, 0, 0.24);
            transform: scale(0.9) translateY(40px);
            transition: transform 400ms cubic-bezier(0.4, 0, 0.2, 1);
        }

        .modal-overlay.active .modal-content {
            transform: scale(1) translateY(0);
        }

        .modal-header {
            position: relative;
            padding: 48px 40px 32px;
            background: linear-gradient(135deg, var(--clr-terracotta), var(--clr-rust));
            color: #fff;
        }

        .modal-header::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            height: 80px;
            background: linear-gradient(180deg, transparent, rgba(255,255,255,0.1));
            pointer-events: none;
        }

        .modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.2);
            border: none;
            border-radius: 50%;
            cursor: pointer;
            transition: all 250ms ease;
            z-index: 1;
        }

        .modal-close:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: rotate(90deg) scale(1.1);
        }

        .modal-close svg {
            width: 20px;
            height: 20px;
            color: #fff;
        }

        .modal-icon {
            width: 64px;
            height: 64px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 16px;
            backdrop-filter: blur(10px);
        }

        .modal-icon svg {
            width: 32px;
            height: 32px;
            color: #fff;
        }

        .modal-title {
            font-family: var(--ff-display);
            font-size: 32px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 8px;
            line-height: 1.2;
        }

        .modal-subtitle {
            font-size: 16px;
            color: rgba(255, 255, 255, 0.9);
            font-weight: 500;
        }

        .modal-body {
            padding: 40px;
        }

        .project-info {
            margin-bottom: 40px;
            padding: 28px;
            background: linear-gradient(135deg, #fff9f5, #fff5ef);
            border-radius: 16px;
            border-left: 4px solid var(--clr-terracotta);
        }

        .info-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
        }

        .info-icon {
            width: 44px;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--clr-terracotta);
            border-radius: 12px;
            color: #fff;
        }

        .info-icon svg {
            width: 22px;
            height: 22px;
        }

        .project-info h3 {
            font-family: var(--ff-display);
            font-size: 18px;
            font-weight: 600;
            color: var(--clr-dark);
        }

        .project-info p {
            font-size: 15px;
            color: var(--clr-text-soft);
            line-height: 1.7;
        }

        .tech-stack {
            margin-bottom: 40px;
        }

        .tech-stack h3 {
            font-family: var(--ff-display);
            font-size: 20px;
            font-weight: 600;
            color: var(--clr-dark);
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .tech-stack h3::before {
            content: '⚙️';
            font-size: 24px;
        }

        .tech-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }

        .tech-tag {
            padding: 8px 16px;
            font-size: 13px;
            font-weight: 600;
            color: var(--clr-dark);
            background: var(--clr-cream);
            border: 1px solid var(--clr-stone);
            border-radius: 8px;
            transition: all 200ms ease;
        }

        .tech-tag:hover {
            background: var(--clr-stone);
            border-color: var(--clr-terracotta);
            transform: translateY(-2px);
        }

        .team-section h3 {
            font-family: var(--ff-display);
            font-size: 22px;
            font-weight: 600;
            color: var(--clr-dark);
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .team-section h3::before {
            content: '👥';
            font-size: 26px;
        }

        .team-members {
            display: grid;
            gap: 16px;
        }

        .team-member {
            position: relative;
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 20px;
            background: #fff;
            border: 2px solid var(--clr-stone);
            border-radius: 16px;
            transition: all 300ms cubic-bezier(0.4, 0, 0.2, 1);
            overflow: hidden;
        }

        .team-member::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            bottom: 0;
            width: 4px;
            background: linear-gradient(180deg, var(--clr-terracotta), var(--clr-rust));
            transform: scaleY(0);
            transform-origin: bottom;
            transition: transform 300ms ease;
        }

        .team-member:hover {
            border-color: var(--clr-terracotta);
            box-shadow: 0 8px 24px rgba(212, 97, 58, 0.12);
            transform: translateX(8px);
        }

        .team-member:hover::before {
            transform: scaleY(1);
            transform-origin: top;
        }

        .member-avatar {
            width: 64px;
            height: 64px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, var(--clr-terracotta), var(--clr-rust));
            color: #fff;
            font-family: var(--ff-display);
            font-size: 26px;
            font-weight: 600;
            border-radius: 16px;
            flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(212, 97, 58, 0.3);
        }

        .member-info {
            flex: 1;
        }

        .member-name {
            font-size: 18px;
            font-weight: 700;
            color: var(--clr-dark);
            margin-bottom: 6px;
        }

        .member-role {
            font-size: 13px;
            font-weight: 600;
            color: var(--clr-terracotta);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 6px;
        }

        .member-symbol {
            font-family: var(--ff-numbers);
            font-size: 14px;
            font-weight: 500;
            font-variant-numeric: tabular-nums;
            color: var(--clr-text-soft);
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .member-symbol::before {
            content: '🎓';
            font-size: 16px;
        }

        .modal-footer {
            padding: 28px 40px;
            background: var(--clr-cream);
            border-top: 1px solid var(--clr-stone);
            text-align: center;
        }

        .modal-footer p {
            font-size: 14px;
            color: var(--clr-text-soft);
            line-height: 1.6;
        }

        /* ========== TOAST NOTIFICATION ========== */
        .toast-container {
            position: fixed;
            top: 90px;
            left: 50%;
            transform: translateX(-50%);
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 12px;
            align-items: center;
            pointer-events: none;
        }

        .toast {
            padding: 16px 32px;
            background: var(--clr-dark);
            color: #fff;
            font-size: 15px;
            font-weight: 500;
            border-radius: 14px;
            box-shadow:
                    0 4px 12px rgba(0, 0, 0, 0.15),
                    0 12px 32px rgba(0, 0, 0, 0.2);
            opacity: 0;
            transform: translateY(-20px) scale(0.95);
            transition: all 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
            pointer-events: auto;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .toast.show {
            opacity: 1;
            transform: translateY(0) scale(1);
        }

        .toast.hide {
            opacity: 0;
            transform: translateY(-20px) scale(0.95);
        }

        .toast-success {
            background: linear-gradient(135deg, var(--clr-sage) 0%, var(--clr-olive) 100%);
        }

        .toast-success::before {
            content: '✓';
            display: flex;
            align-items: center;
            justify-content: center;
            width: 22px;
            height: 22px;
            background: rgba(255,255,255,0.2);
            border-radius: 50%;
            font-size: 12px;
        }

        .toast-error {
            background: linear-gradient(135deg, var(--clr-terracotta) 0%, var(--clr-clay) 100%);
        }

        .toast-error::before {
            content: '✕';
            display: flex;
            align-items: center;
            justify-content: center;
            width: 22px;
            height: 22px;
            background: rgba(255,255,255,0.2);
            border-radius: 50%;
            font-size: 12px;
        }

        /* ========== LOADING STATE ========== */
        .btn.loading {
            pointer-events: none;
            opacity: 0.7;
        }

        .btn.loading span,
        .btn.loading svg {
            visibility: hidden;
        }

        .btn.loading::after {
            content: '';
            position: absolute;
            width: 20px;
            height: 20px;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-top-color: #fff;
            border-radius: 50%;
            animation: spin 600ms linear infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* ========== RESPONSIVE ========== */
        @media (max-width: 968px) {
            .hero {
                height: auto;
                min-height: 100vh;
            }

            .hero-grid {
                grid-template-columns: 1fr;
                gap: 60px;
                padding: 100px 0 80px;
            }

            .hero-visual {
                height: 440px;
            }

            .hero-image-main {
                width: 380px;
                height: 380px;
            }

            .hero-card-1 {
                right: 20px;
            }

            .food-grid {
                grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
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

            .nav-link span {
                display: none;
            }

            .nav-link {
                padding: 10px 14px;
            }

            .hero-grid {
                padding: 80px 0 60px;
            }

            .hero-content::before {
                width: 80px;
                height: 4px;
                top: -28px;
                left: 0;
            }

            .hero h1 {
                font-size: 40px;
            }

            .hero-subtitle {
                font-size: 16px;
                margin-bottom: 32px;
            }

            .search-form {
                flex-direction: column;
                margin-bottom: 40px;
            }

            .btn-search {
                width: 100%;
            }

            .btn-search span {
                display: inline;
            }

            .hero-info {
                gap: 28px;
            }

            .hero-info-value {
                font-size: 26px;
            }

            .hero-visual {
                height: 360px;
            }

            .hero-image-main {
                width: 300px;
                height: 300px;
                border-width: 8px;
            }

            .hero-card {
                padding: 14px 16px;
            }

            .hero-card-1 {
                top: 30px;
                right: 10px;
            }

            .hero-card-2 {
                bottom: 50px;
                left: 10px;
            }

            .categories {
                top: 64px;
                padding: 18px 0;
            }

            .food-grid {
                grid-template-columns: 1fr;
                gap: 24px;
            }

            .food-card {
                border-radius: 16px;
            }

            .food-info {
                padding: 20px;
            }

            .food-name {
                font-size: 20px;
            }

            .toast-container {
                top: 80px;
                left: 20px;
                right: 20px;
                transform: none;
            }

            .toast {
                width: 100%;
                justify-content: center;
            }

            .parallax-orb-1,
            .parallax-orb-2 {
                opacity: 0.5;
            }

            .modal-header {
                padding: 32px 24px 24px;
            }

            .modal-title {
                font-size: 26px;
            }

            .modal-body {
                padding: 28px 24px;
            }

            .modal-footer {
                padding: 20px 24px;
            }
        }
    </style>
</head>
<body>

<nav class="navbar" role="navigation" aria-label="Main navigation">
    <div class="container">
        <div class="nav-brand">
            <a href="<%= request.getContextPath() %>/" aria-label="FoodExpress Home">
                <h2>FoodExpress</h2>
            </a>
        </div>

        <ul class="nav-menu">
            <li>
                <a href="<%= request.getContextPath() %>/" class="nav-link active" aria-current="page">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                        <polyline points="9 22 9 12 15 12 15 22"></polyline>
                    </svg>
                    <span>Home</span>
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/cart.jsp" class="nav-link" id="cart-link">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="9" cy="21" r="1"></circle>
                        <circle cx="20" cy="21" r="1"></circle>
                        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                    </svg>
                    <span>Cart</span>
                    <span class="cart-badge" id="cart-badge" style="<%= cartCount > 0 ? "" : "display:none" %>"><%= cartCount %></span>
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

<section class="hero">
    <div class="hero-parallax-bg">
        <div class="parallax-layer parallax-orb-1" data-speed="0.05"></div>
        <div class="parallax-layer parallax-orb-2" data-speed="0.08"></div>
        <div class="parallax-layer parallax-orb-3" data-speed="0.03"></div>
        <div class="parallax-layer parallax-shape parallax-shape-1" data-speed="0.12"></div>
        <div class="parallax-layer parallax-shape parallax-shape-2" data-speed="0.1"></div>
        <div class="parallax-layer parallax-shape parallax-shape-3" data-speed="0.15"></div>
        <div class="parallax-layer parallax-shape parallax-shape-4" data-speed="0.08"></div>
    </div>

    <div class="container">
        <div class="hero-grid">
            <div class="hero-content">
                <div class="hero-label">Authentic Cuisine</div>
                <h1>Food that feels<br>like <em>home</em></h1>
                <p class="hero-subtitle">
                    Handpicked ingredients. Traditional recipes. Crafted with care and delivered fresh to your door—because great food shouldn't be complicated.
                </p>

                <form action="<%= request.getContextPath() %>/" method="get" class="search-form" role="search" id="search-form">
                    <div class="search-wrapper">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <circle cx="11" cy="11" r="8"></circle>
                            <path d="m21 21-4.35-4.35"></path>
                        </svg>
                        <input
                                type="search"
                                id="search"
                                name="search"
                                placeholder="What are you craving today?"
                                value="<%= searchQuery != null ? searchQuery : "" %>"
                                class="search-input"
                                aria-label="Search food items">
                    </div>
                    <button type="submit" class="btn btn-primary btn-search">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <circle cx="11" cy="11" r="8"></circle>
                            <path d="m21 21-4.35-4.35"></path>
                        </svg>
                        <span>Search</span>
                    </button>
                </form>

                <div class="hero-info">
                    <div class="hero-info-item">
                        <div class="hero-info-value">30min</div>
                        <div class="hero-info-label">Delivery</div>
                    </div>
                    <div class="hero-info-item">
                        <div class="hero-info-value">2.5k+</div>
                        <div class="hero-info-label">Orders</div>
                    </div>
                    <div class="hero-info-item">
                        <div class="hero-info-value">4.8★</div>
                        <div class="hero-info-label">Rating</div>
                    </div>
                </div>
            </div>

            <div class="hero-visual" data-parallax-container>
                <div class="hero-image-main" data-parallax-element data-speed="0.02">
                    <img src="https://plus.unsplash.com/premium_photo-1699293238732-c2fde08b4923?q=80&w=1190&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D" alt="Delicious food">
                </div>

                <div class="hero-card hero-card-1" data-parallax-element data-speed="0.06">
                    <div class="hero-card-icon">
                        <div class="hero-card-icon-circle">
                            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                                <circle cx="9" cy="7" r="4"></circle>
                                <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                                <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                            </svg>
                        </div>
                    </div>
                    <div class="hero-card-title">2.5k+ Happy Customers</div>
                    <div class="hero-card-rating">
                        <div class="stars">
                            <svg class="star" fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                            <svg class="star" fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                            <svg class="star" fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                            <svg class="star" fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                            <svg class="star" fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                        </div>
                        <span>4.8</span>
                    </div>
                </div>

                <div class="hero-card hero-card-2" data-parallax-element data-speed="0.04">
                    <div class="hero-card-icon">
                        <div class="hero-card-icon-circle">
                            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="12" r="10"></circle>
                                <polyline points="12 6 12 12 16 14"></polyline>
                            </svg>
                        </div>
                    </div>
                    <div class="hero-card-title">Fast Delivery</div>
                    <div class="hero-card-text">Average 30 minutes</div>
                </div>
            </div>
        </div>
    </div>
</section>

<section class="categories" aria-label="Food categories">
    <div class="container">
        <div class="category-filter" role="tablist" id="category-filter">
            <a href="<%= request.getContextPath() %>/"
               class="category-btn <%= category == null && searchQuery == null ? "active" : "" %>"
               data-category=""
               role="tab"
               aria-selected="<%= category == null && searchQuery == null ? "true" : "false" %>">
                All Items
            </a>
            <% for (String cat : categories) { %>
            <a href="<%= request.getContextPath() %>/?category=<%= cat %>"
               class="category-btn <%= cat.equals(category) ? "active" : "" %>"
               data-category="<%= cat %>"
               role="tab"
               aria-selected="<%= cat.equals(category) ? "true" : "false" %>">
                <%= cat %>
            </a>
            <% } %>
        </div>
    </div>
</section>

<main id="menu-section">
    <section class="food-items">
        <div class="container">
            <div class="section-header">
                <h2 class="section-title" id="section-title">
                    <% if (searchQuery != null && !searchQuery.trim().isEmpty()) { %>
                    Search Results for "<%= searchQuery %>"
                    <% } else if (category != null) { %>
                    <%= category %> Cuisine
                    <% } else { %>
                    What We're Serving
                    <% } %>
                </h2>
            </div>

            <div id="food-content">
                <% if (foodItems == null || foodItems.isEmpty()) { %>
                <div class="empty-state">
                    <div class="empty-state-icon">
                        <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true">
                            <circle cx="11" cy="11" r="8"></circle>
                            <path d="m21 21-4.35-4.35"></path>
                        </svg>
                    </div>
                    <h3>Nothing found</h3>
                    <p>Try adjusting your search or browse all our dishes</p>
                    <a href="<%= request.getContextPath() %>/" class="btn btn-primary">Browse Menu</a>
                </div>
                <% } else { %>
                <div class="food-grid" id="food-grid">
                    <% for (FoodItem item : foodItems) { %>
                    <article class="food-card" id="food-item-<%= item.getItemId() %>" style="scroll-margin-top: 100px;">
                        <div class="food-image">
                            <img src="<%= request.getContextPath() %>/uploads/<%= item.getImage() %>"
                                 alt="<%= item.getName() %>"
                                 loading="lazy"
                                 onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=300&fit=crop&q=80'">
                            <span class="category-badge"><%= item.getCategory() %></span>
                        </div>
                        <div class="food-info">
                            <div class="food-header">
                                <h3 class="food-name"><%= item.getName() %></h3>
                                <div class="food-meta">
                                    <span class="food-rating">
                                        <svg fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                                        4.8
                                    </span>
                                    <span class="food-time">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><polyline points="12 6 12 12 16 14"></polyline></svg>
                                        25 min
                                    </span>
                                </div>
                            </div>

                            <p class="food-description"><%= item.getDescription() %></p>

                            <div class="food-divider"></div>

                            <div class="food-footer">
                                <div class="price-container">
                                    <span class="price-label">Price</span>
                                    <div class="price">
                                        <span class="price-currency">NPR</span>
                                        <span class="price-amount"><%= item.getPrice() %></span>
                                    </div>
                                </div>
                            </div>

                            <form action="<%= request.getContextPath() %>/cart" method="post" class="add-to-cart-form">
                                <input type="hidden" name="action" value="add">
                                <input type="hidden" name="itemId" value="<%= item.getItemId() %>">

                                <div class="quantity-selector">
                                    <label for="qty-<%= item.getItemId() %>" class="quantity-label">Qty</label>
                                    <input type="number"
                                           id="qty-<%= item.getItemId() %>"
                                           name="quantity"
                                           value="1"
                                           min="1"
                                           max="10"
                                           class="quantity-input">
                                </div>

                                <button type="submit" class="btn btn-primary btn-add-to-cart">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                        <circle cx="9" cy="21" r="1"></circle>
                                        <circle cx="20" cy="21" r="1"></circle>
                                        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                                    </svg>
                                    <span>Add to Cart</span>
                                </button>
                            </form>
                        </div>
                    </article>
                    <% } %>
                </div>
                <% } %>
            </div>
        </div>
    </section>
</main>

<footer class="footer" role="contentinfo">
    <div class="container">
        <div class="footer-content">
            <div class="footer-brand">
                <h3>FoodExpress</h3>
                <p>Food that feels like home</p>
            </div>
            <div class="footer-links">
                <a href="#" id="about-link">About</a>
                <a href="#">Contact</a>
                <a href="#">Privacy</a>
                <a href="#">Terms</a>
            </div>
        </div>
        <div class="footer-bottom">
            <p>2024 FoodExpress. All rights reserved.</p>
        </div>
    </div>
</footer>

<!-- Enhanced About Modal -->
<div class="modal-overlay" id="about-modal">
    <div class="modal-content">
        <div class="modal-header">
            <button class="modal-close" id="modal-close" aria-label="Close modal">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="18" y1="6" x2="6" y2="18"></line>
                    <line x1="6" y1="6" x2="18" y2="18"></line>
                </svg>
            </button>
            <div class="modal-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 2L2 7l10 5 10-5-10-5z"></path>
                    <path d="M2 17l10 5 10-5"></path>
                    <path d="M2 12l10 5 10-5"></path>
                </svg>
            </div>
            <h2 class="modal-title">About FoodExpress</h2>
            <p class="modal-subtitle">Academic Project - Java Programming Course</p>
        </div>
        <div class="modal-body">
            <div class="project-info">
                <div class="info-header">
                    <div class="info-icon">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
                            <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
                        </svg>
                    </div>
                    <h3>Semester Project</h3>
                </div>
                <p>
                    FoodExpress is a comprehensive online food ordering system developed as a semester project for our Java Programming course.
                    The application demonstrates full-stack web development capabilities, featuring user cart management, dynamic food catalog,
                    admin panel with CRUD operations, and modern responsive UI design.
                </p>
            </div>

            <div class="tech-stack">
                <h3>Tech Stack</h3>
                <div class="tech-tags">
                    <span class="tech-tag">Java</span>
                    <span class="tech-tag">JSP</span>
                    <span class="tech-tag">Servlets</span>
                    <span class="tech-tag">MySQL</span>
                    <span class="tech-tag">JDBC</span>
                    <span class="tech-tag">HTML5</span>
                    <span class="tech-tag">CSS3</span>
                    <span class="tech-tag">JavaScript</span>
                </div>
            </div>

            <div class="team-section">
                <h3>Development Team</h3>
                <div class="team-members">
                    <div class="team-member">
                        <div class="member-avatar">M</div>
                        <div class="member-info">
                            <div class="member-name">Manish</div>
                            <div class="member-role">Full Stack Developer</div>
                            <div class="member-symbol">Symbol No: 12345</div>
                        </div>
                    </div>

                    <div class="team-member">
                        <div class="member-avatar">P</div>
                        <div class="member-info">
                            <div class="member-name">Priyanshu</div>
                            <div class="member-role">Backend Developer</div>
                            <div class="member-symbol">Symbol No: 23456</div>
                        </div>
                    </div>

                    <div class="team-member">
                        <div class="member-avatar">A</div>
                        <div class="member-info">
                            <div class="member-name">Aaditya</div>
                            <div class="member-role">Frontend Developer</div>
                            <div class="member-symbol">Symbol No: 34567</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal-footer">
            <p>Developed with ❤️ as part of our academic curriculum<br>© 2024 All Rights Reserved</p>
        </div>
    </div>
</div>

<div class="toast-container" id="toast-container" aria-live="polite"></div>

<style>
.ai-launcher{position:fixed;right:24px;bottom:24px;width:60px;height:60px;border-radius:50%;border:0;background:linear-gradient(145deg,#e8784e,#b94a2c);box-shadow:0 10px 28px rgba(180,74,44,.34);cursor:pointer;z-index:1200;display:grid;place-items:center}
.ai-launcher svg{width:39px;height:39px}
.ai-panel{position:fixed;right:24px;bottom:96px;width:min(390px,calc(100vw - 32px));height:min(580px,calc(100vh - 130px));background:#fff;border:1px solid #e8e3da;border-radius:18px;box-shadow:0 18px 50px rgba(0,0,0,.18);display:none;flex-direction:column;overflow:hidden;z-index:1200}
.ai-panel.open{display:flex}
.ai-header{padding:14px 16px;background:#2d2d2d;color:#fff;display:flex;justify-content:space-between;align-items:center}
.ai-brand{display:flex;align-items:center;gap:10px}
.ai-brand-mark{width:38px;height:38px;display:grid;place-items:center;border-radius:12px;background:#d4613a}
.ai-brand-mark svg{width:30px;height:30px}
.ai-brand strong{display:block}.ai-header button{border:0;background:transparent;color:#fff;cursor:pointer}
.ai-messages{flex:1;overflow:auto;padding:14px;background:#fefdfb}
.ai-msg{max-width:96%;margin:8px 0;padding:10px 12px;border-radius:12px;white-space:pre-wrap;font-size:14px}
.ai-msg.user{margin-left:auto;background:#d4613a;color:#fff}
.ai-msg.assistant{background:#f1ede6}
.ai-msg.assistant a{color:#9e3f27;text-decoration:underline;text-underline-offset:2px}
.ai-prompts{display:flex;gap:6px;padding:8px;overflow-x:auto}
.ai-prompts button{border:1px solid #ddd;background:#fff;border-radius:999px;padding:7px 10px;white-space:nowrap;cursor:pointer}
.ai-input{display:flex;border-top:1px solid #eee;padding:10px}
.ai-input input{flex:1;border:1px solid #ddd;border-radius:999px;padding:10px 12px;outline:none}
.ai-input button{border:0;background:#d4613a;color:#fff;border-radius:50%;width:42px;margin-left:8px;cursor:pointer}
.ai-typing{font-size:12px;color:#777;padding:0 14px 8px}
.ai-retry{color:#b34828;text-decoration:underline;background:none;border:0;padding:0;cursor:pointer}
.ai-item-actions{display:grid;gap:8px;margin-top:10px}
.ai-item-action{display:grid;grid-template-columns:minmax(0,1fr) 58px auto;align-items:center;gap:7px}
.ai-item-name{min-width:0;overflow-wrap:anywhere;font-weight:700}
.ai-item-quantity{width:58px;padding:7px 4px;border:1px solid #d8d0c7;border-radius:7px}
.ai-item-add{border:0;border-radius:7px;background:#d4613a;color:#fff;padding:8px 10px;font-weight:700;cursor:pointer}
.ai-item-add:disabled{opacity:.6;cursor:wait}
.ai-item-status{grid-column:1/-1;min-height:0;color:#6b6b6b;font-size:12px}
@media(max-width:600px){.ai-launcher{right:16px;bottom:16px}.ai-panel{right:16px;bottom:86px}.ai-item-action{grid-template-columns:minmax(0,1fr) 54px auto;gap:5px}.ai-item-add{padding:8px 7px}}
</style>
<section class="ai-panel" id="aiPanel" aria-label="FoodExpress AI chatbot">
    <header class="ai-header"><div class="ai-brand"><span class="ai-brand-mark" aria-hidden="true"><svg viewBox="0 0 48 48"><circle cx="25" cy="26" r="13" fill="none" stroke="#fff8f0" stroke-width="2.5"/><circle cx="25" cy="26" r="7" fill="none" stroke="#f6c36a" stroke-width="2"/><path d="M8 8v9m-4-9v5a4 4 0 0 0 8 0V8m-4 9v22M39 11c0-4-2-7-4-7s-4 3-4 7c0 3 2 5 4 5s4-2 4-5Zm-4 5v23" fill="none" stroke="#fff8f0" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/><path d="M24 3c.8 4.7 2.3 6.2 7 7-4.7.8-6.2 2.3-7 7-.8-4.7-2.3-6.2-7-7 4.7-.8 6.2-2.3 7-7Z" fill="#f6c36a"/></svg></span><div><strong>FoodExpress AI</strong><small>Your ordering assistant</small></div></div><div><button id="aiClear" title="New chat">New chat</button><button id="aiClose" title="Close">×</button></div></header>
    <div class="ai-messages" id="aiMessages"><div class="ai-msg assistant">Hi! I'm FoodExpress AI. I can help you discover delicious meals and manage your cart. What are you craving today?</div></div>
    <div class="ai-prompts"><button>Find something spicy</button><button>Vegetarian options</button><button>Meals under Rs. 400</button><button>Popular dishes</button></div>
    <div class="ai-typing" id="aiTyping"></div>
    <div class="ai-input"><input id="aiInput" maxlength="500" placeholder="Ask FoodExpress AI..." aria-label="Chat message"><button id="aiSend" aria-label="Send">→</button></div>
</section>
<button class="ai-launcher" id="aiLauncher" aria-label="Open FoodExpress AI">
    <svg viewBox="0 0 48 48" role="img" aria-hidden="true">
        <circle cx="25" cy="26" r="13" fill="none" stroke="#fff8f0" stroke-width="2.5"/>
        <circle cx="25" cy="26" r="7" fill="none" stroke="#f6c36a" stroke-width="2"/>
        <path d="M8 8v9m-4-9v5a4 4 0 0 0 8 0V8m-4 9v22M39 11c0-4-2-7-4-7s-4 3-4 7c0 3 2 5 4 5s4-2 4-5Zm-4 5v23" fill="none" stroke="#fff8f0" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
        <path d="M24 3c.8 4.7 2.3 6.2 7 7-4.7.8-6.2 2.3-7 7-.8-4.7-2.3-6.2-7-7 4.7-.8 6.2-2.3 7-7Z" fill="#f6c36a"/>
    </svg>
</button>
<script>
(function(){
 const panel=document.getElementById('aiPanel'), launcher=document.getElementById('aiLauncher'), close=document.getElementById('aiClose');
 const messages=document.getElementById('aiMessages'), input=document.getElementById('aiInput'), send=document.getElementById('aiSend'), typing=document.getElementById('aiTyping');
 const chatContext='<%= request.getContextPath() %>';
 launcher.onclick=()=>panel.classList.toggle('open'); close.onclick=()=>panel.classList.remove('open');
 function appendMenuNames(parent,text,recommendations){
   const lower=text.toLowerCase(),matches=[];
   (recommendations||[]).forEach(item=>{
     const name=item.name.toLowerCase();
     let from=0,at;
     while((at=lower.indexOf(name,from))!==-1){
       matches.push({start:at,end:at+name.length,item:item});
       from=at+name.length;
     }
   });
   matches.sort((a,b)=>a.start-b.start||(b.end-b.start)-(a.end-a.start));
   let cursor=0;
   matches.forEach(match=>{
     if(match.start<cursor)return;
     parent.appendChild(document.createTextNode(text.slice(cursor,match.start)));
     const strong=document.createElement('strong');
     const link=document.createElement('a');link.textContent=text.slice(match.start,match.end);
     link.href=chatContext+'/#food-item-'+encodeURIComponent(match.item.itemId);
     strong.appendChild(link);parent.appendChild(strong);cursor=match.end;
   });
   if(cursor<text.length)parent.appendChild(document.createTextNode(text.slice(cursor)));
 }
 function addItemActions(parent,items){
   const unique=Array.from(new Map((items||[]).filter(item=>item&&item.itemId&&item.name).map(item=>[item.itemId,item])).values());
   if(!unique.length)return;
   const actions=document.createElement('div');actions.className='ai-item-actions';
   unique.forEach(item=>{
     const row=document.createElement('div');row.className='ai-item-action';
     const name=document.createElement('a');name.className='ai-item-name';name.textContent=item.name;
     name.href=chatContext+'/#food-item-'+encodeURIComponent(item.itemId);
     const quantity=document.createElement('input');quantity.className='ai-item-quantity';
     quantity.type='number';quantity.min='1';quantity.max='10';
     quantity.value=String(Math.min(10,Math.max(1,Number(item.quantity)||1)));
     quantity.setAttribute('aria-label','Quantity for '+item.name);
     const button=document.createElement('button');button.className='ai-item-add';button.type='button';button.textContent='Add to cart';
     const status=document.createElement('span');status.className='ai-item-status';status.setAttribute('role','status');
     button.addEventListener('click',async()=>{
       const count=parseInt(quantity.value,10);
       if(!Number.isInteger(count)||count<1||count>10){status.textContent='Choose a quantity from 1 to 10.';return;}
       button.disabled=true;button.textContent='Adding...';status.textContent='';
       try{
         const body=new URLSearchParams({action:'add',itemId:String(item.itemId),quantity:String(count)});
         const response=await fetch(chatContext+'/cart',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded','X-Requested-With':'XMLHttpRequest'},body:body.toString()});
         const result=await response.json();
         if(!response.ok||!result.success)throw new Error(result.message||'Could not add that item.');
         const badge=document.getElementById('cart-badge');
         if(badge&&result.count!==undefined){badge.textContent=result.count;badge.style.display=result.count>0?'':'none';}
         button.textContent='Added';
         status.textContent=item.name+' added to your cart.';
         setTimeout(()=>{button.textContent='Add to cart';},1200);
       }catch(error){button.textContent='Add to cart';status.textContent=error.message||'Could not add that item. Please try again.';}
       finally{button.disabled=false;}
     });
     row.appendChild(name);row.appendChild(quantity);row.appendChild(button);row.appendChild(status);actions.appendChild(row);
   });
   parent.appendChild(actions);
 }
 function add(text,who,recommendations,actionItems){
   const el=document.createElement('div');el.className='ai-msg '+who;
   if(who!=='assistant'){el.textContent=text;}
   else{
     const parts=String(text).split(/(\*\*[\s\S]+?\*\*)/g);
     parts.forEach(part=>{
       if(part.startsWith('**')&&part.endsWith('**')){
         const strong=document.createElement('strong');
         appendMenuNames(strong,part.slice(2,-2),recommendations);
         el.appendChild(strong);
       }else appendMenuNames(el,part,recommendations);
     });
     addItemActions(el,actionItems);
   }
   messages.appendChild(el);messages.scrollTop=messages.scrollHeight;
 }
 async function sendMessage(text){
   if(!text.trim())return; add(text,'user');input.value='';typing.textContent='FoodExpress AI is typing...';send.disabled=true;
   try{
     const body=new URLSearchParams();body.set('message',text);
     const res=await fetch(chatContext+'/chat',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:body.toString()});
     const data=await res.json();typing.textContent='';
     const actionItems=data.data&&!data.data.cartAdded
       ?(data.data.requiresConfirmation?data.data.items:data.data.recommendations):[];
     const recommendations=data.data&&(data.data.recommendations||actionItems);
     add(data.message||'I could not process that request.','assistant',recommendations,actionItems);
     if(data.data&&data.data.loginRequired){
       const link=document.createElement('a');link.href=chatContext+'/login.jsp';link.textContent='Sign in';messages.lastChild.appendChild(document.createTextNode(' '));messages.lastChild.appendChild(link);
     }
     if(data.data&&data.data.cartAdded){
       const badge=document.getElementById('cart-badge');
       if(badge){badge.textContent=data.data.cartCount;badge.style.display=data.data.cartCount>0?'':'none';}
       document.dispatchEvent(new CustomEvent('cartUpdated'));
     }
   }catch(e){typing.textContent='';const el=document.createElement('div');el.className='ai-msg assistant';el.innerHTML='The AI service is temporarily unavailable. <button class="ai-retry" type="button">Retry</button>';el.querySelector('button').onclick=()=>sendMessage(text);messages.appendChild(el);}
   finally{send.disabled=false;}
 }
 send.onclick=()=>sendMessage(input.value);input.onkeydown=e=>{if(e.key==='Enter')sendMessage(input.value)};
 document.querySelectorAll('.ai-prompts button').forEach(b=>b.onclick=()=>sendMessage(b.textContent));
 document.getElementById('aiClear').onclick=()=>{
   fetch(chatContext+'/chat?action=clear',{method:'POST'}).catch(()=>{});
   messages.innerHTML='<div class="ai-msg assistant">New chat started. What are you craving today?</div>';
 };
})();
</script>

<script>
    (function() {
        'use strict';

        var contextPath = '<%= request.getContextPath() %>';

        // ========== ABOUT MODAL ==========
        var aboutLink = document.getElementById('about-link');
        var aboutModal = document.getElementById('about-modal');
        var modalClose = document.getElementById('modal-close');

        function openModal() {
            aboutModal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }

        function closeModal() {
            aboutModal.classList.remove('active');
            document.body.style.overflow = '';
        }

        if (aboutLink) {
            aboutLink.addEventListener('click', function(e) {
                e.preventDefault();
                openModal();
            });
        }

        if (modalClose) {
            modalClose.addEventListener('click', closeModal);
        }

        aboutModal.addEventListener('click', function(e) {
            if (e.target === aboutModal) {
                closeModal();
            }
        });

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape' && aboutModal.classList.contains('active')) {
                closeModal();
            }
        });

        // ========== PARALLAX EFFECT ==========
        function initParallax() {
            var hero = document.querySelector('.hero');
            var parallaxLayers = document.querySelectorAll('.parallax-layer');
            var parallaxElements = document.querySelectorAll('[data-parallax-element]');

            var ticking = false;

            function updateParallax() {
                var scrollY = window.pageYOffset;
                var heroHeight = hero.offsetHeight;

                if (scrollY < heroHeight) {
                    parallaxLayers.forEach(function(layer) {
                        var speed = parseFloat(layer.getAttribute('data-speed')) || 0.05;
                        var yPos = scrollY * speed;
                        layer.style.transform = 'translate3d(0, ' + yPos + 'px, 0)';
                    });

                    parallaxElements.forEach(function(element) {
                        var speed = parseFloat(element.getAttribute('data-speed')) || 0.03;
                        var yPos = scrollY * speed;
                        element.style.transform = 'translate(-50%, calc(-50% + ' + yPos + 'px))';
                    });

                    var heroCards = document.querySelectorAll('.hero-card');
                    heroCards.forEach(function(card, index) {
                        var speed = 0.04 + (index * 0.02);
                        var yPos = scrollY * speed;
                        card.style.transform = 'translateY(' + yPos + 'px)';
                    });
                }

                ticking = false;
            }

            function onScroll() {
                if (!ticking) {
                    window.requestAnimationFrame(function() {
                        updateParallax();
                        ticking = false;
                    });
                    ticking = true;
                }
            }

            var prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

            if (!prefersReducedMotion) {
                window.addEventListener('scroll', onScroll, { passive: true });
            }
        }

        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', initParallax);
        } else {
            initParallax();
        }

        // ========== TOAST NOTIFICATIONS ==========
        function showToast(message, type) {
            type = type || 'success';
            var toastContainer = document.getElementById('toast-container');
            var toast = document.createElement('div');
            toast.className = 'toast toast-' + type;
            toast.innerHTML = '<span>' + message + '</span>';

            toastContainer.insertBefore(toast, toastContainer.firstChild);
            toast.offsetHeight;

            requestAnimationFrame(function() {
                toast.classList.add('show');
            });

            setTimeout(function() {
                toast.classList.remove('show');
                toast.classList.add('hide');
                setTimeout(function() {
                    if (toast.parentNode) toast.parentNode.removeChild(toast);
                }, 400);
            }, 3000);
        }

        function checkUrlParams() {
            var urlParams = new URLSearchParams(window.location.search);

            if (urlParams.get('success') === 'added') {
                showToast('Item successfully added to cart', 'success');
                window.history.replaceState({}, document.title, window.location.pathname);
            } else if (urlParams.get('error') === 'failed') {
                showToast('Failed to add item to cart', 'error');
                window.history.replaceState({}, document.title, window.location.pathname);
            } else if (urlParams.get('error') === 'invalid') {
                showToast('Invalid item or quantity', 'error');
                window.history.replaceState({}, document.title, window.location.pathname);
            }
        }

        checkUrlParams();

        // ========== CATEGORY FILTER ==========
        var categoryFilter = document.getElementById('category-filter');
        if (categoryFilter) {
            categoryFilter.addEventListener('click', function(e) {
                var btn = e.target.closest('.category-btn');
                if (!btn) return;

                e.preventDefault();

                var category = btn.getAttribute('data-category');
                var url = contextPath + '/';
                if (category) {
                    url += '?category=' + encodeURIComponent(category);
                }

                window.location.href = url;
            });
        }

        // ========== SEARCH FORM ==========
        var searchForm = document.getElementById('search-form');
        if (searchForm) {
            searchForm.addEventListener('submit', function() {
                sessionStorage.setItem('scrollToMenu', 'true');
            });
        }

        if (sessionStorage.getItem('scrollToMenu') === 'true') {
            sessionStorage.removeItem('scrollToMenu');
            setTimeout(function() {
                var menuSection = document.getElementById('menu-section');
                if (menuSection) {
                    menuSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
                }
            }, 100);
        }

        // ========== SMOOTH REVEAL ON SCROLL ==========
        function initScrollReveal() {
            var foodCards = document.querySelectorAll('.food-card');

            var observer = new IntersectionObserver(function(entries) {
                entries.forEach(function(entry) {
                    if (entry.isIntersecting) {
                        entry.target.style.animationPlayState = 'running';
                        observer.unobserve(entry.target);
                    }
                });
            }, {
                threshold: 0.1,
                rootMargin: '50px'
            });

            foodCards.forEach(function(card) {
                card.style.animationPlayState = 'paused';
                observer.observe(card);
            });
        }

        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', initScrollReveal);
        } else {
            initScrollReveal();
        }

    })();
</script>

<script>
(function(){
    function showCartToast(message,type){
        var container=document.getElementById('toast-container');
        if(!container)return;
        var toast=document.createElement('div');
        toast.className='toast toast-'+type;
        var text=document.createElement('span');
        text.textContent=message;
        toast.appendChild(text);
        container.insertBefore(toast,container.firstChild);
        toast.offsetHeight;
        requestAnimationFrame(function(){toast.classList.add('show');});
        setTimeout(function(){
            toast.classList.remove('show');
            toast.classList.add('hide');
            setTimeout(function(){if(toast.parentNode)toast.parentNode.removeChild(toast);},400);
        },3000);
    }

    document.addEventListener('submit',async function(event){
        var form=event.target;
        if(!form.matches||!form.matches('.add-to-cart-form'))return;
        event.preventDefault();
        var button=form.querySelector('button[type="submit"]');
        var buttonText=button.querySelector('span');
        button.disabled=true;
        if(buttonText)buttonText.textContent='Adding...';
        try{
            var body=new URLSearchParams();
            new FormData(form).forEach(function(value,key){body.append(key,String(value));});
            var response=await fetch(form.getAttribute('action'),{
                method:'POST',
                body:body.toString(),
                headers:{
                    'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8',
                    'X-Requested-With':'XMLHttpRequest'
                }
            });
            var contentType=response.headers.get('content-type')||'';
            if(contentType.indexOf('application/json')===-1){
                throw new Error('The cart returned an unexpected page. Refresh and try again.');
            }
            var result=await response.json();
            if(!response.ok||!result.success)throw new Error(result.message||'Could not add item.');
            var badge=document.getElementById('cart-badge');
            if(badge&&result.count!==undefined){
                badge.textContent=result.count;
                badge.style.display=result.count>0?'':'none';
            }
            showCartToast(result.message,'success');
            var quantity=form.querySelector('input[name="quantity"]');
            if(quantity)quantity.value='1';
        }catch(error){
            showCartToast(error.message||'Could not add item. Please try again.','error');
        }finally{
            button.disabled=false;
            if(buttonText)buttonText.textContent='Add to Cart';
        }
    },true);
})();
</script>

</body>
</html>