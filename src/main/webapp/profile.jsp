<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.fooddelivery.model.User,com.fooddelivery.dao.OrderDAO,com.fooddelivery.model.Order,com.fooddelivery.model.OrderDetail,java.util.*" %>
<%
    User customer=(User)session.getAttribute("customer");
    if(customer==null){response.sendRedirect(request.getContextPath()+"/login.jsp");return;}
    List<Order> orders=new OrderDAO().getOrdersByUser(customer.getUserId());
%>
<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>My Account - FoodExpress</title><style>
body{margin:0;font-family:system-ui,sans-serif;background:#fefdfb;color:#252525}.top{height:72px;border-bottom:1px solid #eee;display:flex;align-items:center;justify-content:space-between;padding:0 max(24px,calc((100vw - 1100px)/2));background:#fff}.top a{color:#252525;text-decoration:none}.wrap{max-width:1100px;margin:40px auto;padding:0 24px;display:grid;grid-template-columns:340px 1fr;gap:24px}.card{background:#fff;border:1px solid #eee;border-radius:14px;padding:24px}.card h2{margin-top:0;font-family:Georgia,serif}form{display:grid;gap:12px}label{font-size:13px;font-weight:700}input{padding:11px;border:1px solid #ddd;border-radius:8px}.btn{border:0;border-radius:8px;background:#d4613a;color:white;padding:11px;font-weight:700}.success{color:#166534}.error{color:#991b1b}.order{border-top:1px solid #eee;padding:14px 0}.order:first-child{border-top:0}@media(max-width:760px){.wrap{grid-template-columns:1fr}}
</style></head><body>
<header class="top"><a href="<%=request.getContextPath()%>/"><strong>FoodExpress</strong></a><a href="<%=request.getContextPath()%>/auth?action=logout">Logout</a></header>
<main class="wrap">
<section class="card"><h2>Personal information</h2>
<% if(request.getParameter("updated")!=null){%><p class="success">Profile updated.</p><%}%>
<form action="<%=request.getContextPath()%>/auth" method="post"><input type="hidden" name="action" value="profile">
<label>Full name</label><input name="fullName" value="<%=customer.getFullName()%>" required>
<label>Email</label><input value="<%=customer.getEmail()%>" disabled>
<label>Phone</label><input name="phone" value="<%=customer.getPhone()==null?"":customer.getPhone()%>">
<button class="btn">Save profile</button></form>
</section>
<section class="card"><h2>Change password</h2>
<% if(request.getAttribute("error")!=null){%><p class="error"><%=request.getAttribute("error")%></p><%}%><% if(request.getAttribute("success")!=null){%><p class="success"><%=request.getAttribute("success")%></p><%}%>
<form action="<%=request.getContextPath()%>/auth" method="post"><input type="hidden" name="action" value="password">
<label>Current password</label><input type="password" name="currentPassword" required>
<label>New password</label><input type="password" name="newPassword" required>
<label>Confirm new password</label><input type="password" name="confirmPassword" required>
<button class="btn">Change password</button></form>
</section>
<section class="card" style="grid-column:1/-1"><h2>Previous orders</h2>
<% if(orders.isEmpty()){ %><p>You have no previous orders.</p><% } else { for(Order o:orders){%>
<div class="order"><strong>Order #<%=o.getOrderId()%></strong> - Rs. <%=o.getTotalPrice()%> - <%=o.getStatus()%><br><small><%=o.getOrderDate()%></small>
<ul><% for(OrderDetail detail:new OrderDAO().getOrderDetailsForUser(o.getOrderId(),customer.getUserId())){%>
<li><%=detail.getQuantity()%> × <%=detail.getItemName()%> — Rs. <%=detail.getPrice().multiply(java.math.BigDecimal.valueOf(detail.getQuantity()))%></li>
<% } %></ul></div>
<% }} %></section>
</main></body></html>
