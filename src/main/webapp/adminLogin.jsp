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
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .login-section {
            padding: 96px 0;
            min-height: calc(100vh - 200px);
            display: flex;
            align-items: center;
            background: #F8F9FA;
        }
        .login-box {
            max-width: 450px;
            margin: 0 auto;
            background: #FFFFFF;
            padding: 48px;
            border-radius: 12px;
            border: 1px solid #E9ECEF;
        }
        .login-box h1 {
            font-size: 28px;
            font-weight: 600;
            text-align: center;
            margin-bottom: 8px;
        }
        .login-box > p {
            text-align: center;
            color: #6C757D;
            margin-bottom: 32px;
        }
        .demo-credentials {
            margin-top: 24px;
            padding: 16px;
            background: #F8F9FA;
            border-radius: 8px;
            border: 1px solid #E9ECEF;
        }
        .demo-credentials p {
            font-size: 14px;
            color: #4A4A4A;
            margin: 4px 0;
        }
        .demo-credentials strong {
            color: #1A1A1A;
        }
        .back-link {
            text-align: center;
            margin-top: 16px;
        }
        .back-link a {
            color: #FF6B35;
            font-weight: 500;
            text-decoration: none;
        }
        .back-link a:hover {
            text-decoration: underline;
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
            <li>
                <a href="<%= request.getContextPath() %>/adminLogin.jsp" class="active" aria-current="page">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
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
    <section class="login-section">
        <div class="container">
            <div class="login-box">
                <h1>Admin Login</h1>
                <p>Enter your credentials to access the admin dashboard</p>

                <% String error = (String) request.getAttribute("error"); %>
                <% if (error != null) { %>
                <div class="alert alert-error" role="alert">
                    <%= error %>
                </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/adminLogin" method="post">
                    <div class="form-group">
                        <label for="username">Username</label>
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
                        <label for="password">Password</label>
                        <input type="password"
                               id="password"
                               name="password"
                               class="form-control"
                               required
                               placeholder="Enter your password"
                               autocomplete="current-password">
                    </div>

                    <button type="submit" class="btn btn-primary btn-block btn-lg">
                        <span>Login</span>
                    </button>
                </form>

                <div class="demo-credentials">
                    <p style="font-weight: 600; margin-bottom: 8px;">Demo Credentials:</p>
                    <p>Username: <strong>admin</strong></p>
                    <p>Password: <strong>admin123</strong></p>
                </div>

                <div class="back-link">
                    <a href="<%= request.getContextPath() %>/">Back to Home</a>
                </div>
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