<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Redirect if already logged in
    if (session.getAttribute("admin") != null) {
        response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="description" content="Admin login for FoodExpress management system.">
    <title>Admin Login - FoodExpress</title>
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
            --shadow-strong: 0 8px 32px rgba(0, 0, 0, 0.12);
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
            min-height: 100vh;
            display: flex;
            flex-direction: column;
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

        /* ========== LOGIN SECTION ========== */
        main {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 120px 0 80px;
            position: relative;
            overflow: hidden;
        }

        /* Background Decorations */
        .login-bg {
            position: absolute;
            inset: 0;
            z-index: 0;
            overflow: hidden;
        }

        .bg-orb {
            position: absolute;
            border-radius: 50%;
            filter: blur(60px);
            opacity: 0.4;
        }

        .bg-orb-1 {
            top: 10%;
            left: 10%;
            width: 400px;
            height: 400px;
            background: radial-gradient(circle, rgba(212, 97, 58, 0.15) 0%, transparent 70%);
        }

        .bg-orb-2 {
            bottom: 10%;
            right: 10%;
            width: 500px;
            height: 500px;
            background: radial-gradient(circle, rgba(122, 139, 116, 0.12) 0%, transparent 70%);
        }

        .login-section {
            position: relative;
            z-index: 1;
            width: 100%;
        }

        .login-container {
            max-width: 480px;
            margin: 0 auto;
            background: #fff;
            border-radius: 20px;
            padding: 48px;
            box-shadow:
                    0 1px 3px rgba(0, 0, 0, 0.04),
                    0 8px 24px rgba(0, 0, 0, 0.06),
                    0 24px 60px rgba(0, 0, 0, 0.08);
            border: 1px solid rgba(212, 97, 58, 0.08);
            animation: fadeUp 0.6s ease forwards;
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(32px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .login-header {
            text-align: center;
            margin-bottom: 40px;
            position: relative;
        }

        .login-header::before {
            content: '';
            position: absolute;
            top: -24px;
            left: 50%;
            transform: translateX(-50%);
            width: 60px;
            height: 4px;
            background: linear-gradient(90deg, transparent, var(--clr-terracotta), transparent);
            border-radius: 2px;
        }

        .login-header h1 {
            font-family: var(--ff-display);
            font-size: 36px;
            font-weight: 600;
            color: var(--clr-dark);
            letter-spacing: -0.02em;
            margin-bottom: 12px;
        }

        .login-header p {
            font-size: 15px;
            color: var(--clr-text-soft);
            font-weight: 400;
        }

        /* ========== ALERT ========== */
        .alert {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 28px;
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

        .alert-error {
            background: rgba(212, 97, 58, 0.08);
            color: var(--clr-clay);
            border: 1px solid rgba(212, 97, 58, 0.2);
        }

        .alert-error svg {
            color: var(--clr-terracotta);
        }

        /* ========== FORM ========== */
        .login-form {
            margin-bottom: 32px;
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
            height: 52px;
            padding: 0 18px;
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

        /* ========== BUTTON ========== */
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
            border-radius: 12px;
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

        .btn-block {
            width: 100%;
        }

        .btn-lg {
            height: 56px;
            font-size: 16px;
        }

        /* ========== DEMO CREDENTIALS ========== */
        .demo-credentials {
            background: var(--clr-cream);
            border-radius: 14px;
            padding: 20px 24px;
            margin-bottom: 28px;
            border: 1px solid rgba(212, 97, 58, 0.08);
        }

        .demo-title {
            font-size: 13px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            color: var(--clr-text-soft);
            margin-bottom: 14px;
        }

        .demo-item {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 8px;
        }

        .demo-item:last-child {
            margin-bottom: 0;
        }

        .demo-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-text-soft);
            min-width: 90px;
        }

        .demo-value {
            font-family: 'Courier New', monospace;
            font-size: 14px;
            font-weight: 600;
            color: var(--clr-terracotta);
            background: rgba(212, 97, 58, 0.08);
            padding: 6px 12px;
            border-radius: 6px;
        }

        /* ========== FOOTER LINK ========== */
        .login-footer {
            text-align: center;
            padding-top: 24px;
            border-top: 1px solid var(--clr-stone);
        }

        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--clr-text-soft);
            text-decoration: none;
            transition: all 180ms ease;
        }

        .back-link:hover {
            color: var(--clr-terracotta);
            gap: 12px;
        }

        .back-link svg {
            width: 16px;
            height: 16px;
            transition: transform 180ms ease;
        }

        .back-link:hover svg {
            transform: translateX(-3px);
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

        .footer-links {
            display: flex;
            gap: 24px;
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

            main {
                padding: 100px 0 60px;
            }

            .login-container {
                padding: 36px 24px;
                border-radius: 16px;
            }

            .login-header h1 {
                font-size: 30px;
            }

            .demo-credentials {
                padding: 16px 20px;
            }

            .demo-item {
                flex-direction: column;
                align-items: flex-start;
                gap: 6px;
            }

            .demo-label {
                min-width: auto;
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
            <li>
                <a href="<%= request.getContextPath() %>/adminLogin.jsp" class="nav-link active" aria-current="page">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                        <circle cx="12" cy="7" r="4"></circle>
                    </svg>
                    <span>Admin</span>
                </a>
            </li>
        </ul>
    </div>
</nav>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <!-- Background Decorations -->
    <div class="login-bg">
        <div class="bg-orb bg-orb-1"></div>
        <div class="bg-orb bg-orb-2"></div>
    </div>

    <section class="login-section">
        <div class="container">
            <div class="login-container">
                <div class="login-header">
                    <h1>Admin Portal</h1>
                    <p>Enter your credentials to access the dashboard</p>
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

                <form action="<%= request.getContextPath() %>/adminLogin" method="post" class="login-form">
                    <div class="form-group">
                        <label for="username" class="form-label">
                            Username
                            <span class="required">*</span>
                        </label>
                        <input type="text"
                               id="username"
                               name="username"
                               class="form-control"
                               required
                               autofocus
                               placeholder="Enter your username"
                               autocomplete="username">
                    </div>

                    <div class="form-group">
                        <label for="password" class="form-label">
                            Password
                            <span class="required">*</span>
                        </label>
                        <input type="password"
                               id="password"
                               name="password"
                               class="form-control"
                               required
                               placeholder="Enter your password"
                               autocomplete="current-password">
                    </div>

                    <button type="submit" class="btn btn-primary btn-block btn-lg">
                        <span>Login to Dashboard</span>
                    </button>
                </form>

                <div class="demo-credentials">
                    <p class="demo-title">Demo Credentials</p>
                    <div class="demo-item">
                        <span class="demo-label">Username:</span>
                        <span class="demo-value">admin</span>
                    </div>
                    <div class="demo-item">
                        <span class="demo-label">Password:</span>
                        <span class="demo-value">admin123</span>
                    </div>
                </div>

                <div class="login-footer">
                    <a href="<%= request.getContextPath() %>/" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <line x1="19" y1="12" x2="5" y2="12"></line>
                            <polyline points="12 19 5 12 12 5"></polyline>
                        </svg>
                        <span>Back to Home</span>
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
