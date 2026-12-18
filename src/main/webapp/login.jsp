<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.fooddelivery.model.User" %>
<%
    User customer = (User) session.getAttribute("customer");
    if (customer != null) { response.sendRedirect(request.getContextPath() + "/profile.jsp"); return; }
    String mode = request.getAttribute("authMode") != null ? (String) request.getAttribute("authMode")
            : ("register".equals(request.getParameter("mode")) ? "register" : "login");
    String redirect = request.getParameter("redirect");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= "register".equals(mode) ? "Register" : "Login" %> - FoodExpress</title>
    <style>
        body{margin:0;font-family:system-ui,-apple-system,sans-serif;background:#fefdfb;color:#252525}
        .wrap{min-height:100vh;display:grid;place-items:center;padding:24px}.card{width:min(440px,100%);background:#fff;border:1px solid #eee;border-radius:18px;padding:32px;box-shadow:0 12px 40px rgba(0,0,0,.08)}
        h1{margin-top:0;font-family:Georgia,serif}.tabs{display:flex;gap:8px;margin-bottom:20px}.tabs button{flex:1;border:0;border-radius:8px;padding:10px;background:#eee;cursor:pointer}.tabs button.active{background:#d4613a;color:white}
        form{display:grid;gap:12px}.field{display:grid;gap:6px}label{font-size:14px;font-weight:600}input{padding:12px;border:1px solid #ddd;border-radius:8px;font-size:15px}.submit{border:0;border-radius:8px;background:#d4613a;color:white;padding:13px;font-weight:700;cursor:pointer}.error{background:#fee2e2;color:#991b1b;padding:10px;border-radius:8px}.hidden{display:none}.back{display:block;margin-top:18px;text-align:center;color:#6b6b6b}
    </style>
</head>
<body>
<main class="wrap"><section class="card">
    <h1>Welcome to FoodExpress</h1>
    <div class="tabs"><button id="loginTab" class="<%= "login".equals(mode) ? "active" : "" %>" type="button">Login</button><button id="registerTab" class="<%= "register".equals(mode) ? "active" : "" %>" type="button">Register</button></div>
    <% if (request.getAttribute("error") != null) { %><div class="error"><%= request.getAttribute("error") %></div><% } %>
    <form id="loginForm" class="<%= "register".equals(mode) ? "hidden" : "" %>" action="<%= request.getContextPath() %>/auth" method="post">
        <input type="hidden" name="action" value="login"><input type="hidden" name="redirect" value="<%= redirect == null ? "/" : redirect.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;").replace(">", "&gt;").replace("'", "&#39;") %>">
        <div class="field"><label>Email</label><input type="email" name="email" required autocomplete="email"></div>
        <div class="field"><label>Password</label><input type="password" name="password" required autocomplete="current-password"></div>
        <button class="submit" type="submit">Login</button>
    </form>
    <form id="registerForm" class="<%= "register".equals(mode) ? "" : "hidden" %>" action="<%= request.getContextPath() %>/auth" method="post">
        <input type="hidden" name="action" value="register">
        <div class="field"><label>Full name</label><input name="fullName" required></div>
        <div class="field"><label>Email</label><input type="email" name="email" required></div>
        <div class="field"><label>Phone number</label><input name="phone" required></div>
        <div class="field"><label>Password</label><input type="password" name="password" minlength="8" required></div>
        <div class="field"><label>Confirm password</label><input type="password" name="confirmPassword" minlength="8" required></div>
        <button class="submit" type="submit">Create account</button>
    </form>
    <a class="back" href="<%= request.getContextPath() %>/">Back to menu</a>
</section></main>
<script>
const loginTab=document.getElementById('loginTab'), registerTab=document.getElementById('registerTab');
const loginForm=document.getElementById('loginForm'), registerForm=document.getElementById('registerForm');
function show(mode){loginTab.classList.toggle('active',mode==='login');registerTab.classList.toggle('active',mode==='register');loginForm.classList.toggle('hidden',mode!== 'login');registerForm.classList.toggle('hidden',mode!== 'register')}
loginTab.onclick=()=>show('login');registerTab.onclick=()=>show('register');
</script>
</body>
</html>
