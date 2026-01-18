<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, java.math.BigDecimal" %>
<%@ page import="com.fooddelivery.dao.CartDAO" %>
<%@ page import="com.fooddelivery.model.Cart" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    CartDAO cartDAO = new CartDAO();
    String sessionId = session.getId();
    List<Cart> cartItems = new ArrayList<>();
    BigDecimal totalPrice = BigDecimal.ZERO;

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
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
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
        </ul>
    </div>
</nav>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <section class="checkout-section">
        <div class="container">
            <h1 class="page-title">Checkout</h1>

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
                                      placeholder="Enter your complete delivery address"
                                      autocomplete="street-address"
                                      aria-required="true"></textarea>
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
                                <option value="Cash on Delivery">Cash on Delivery</option>
                                <option value="eSewa">eSewa</option>
                                <option value="Bank Transfer">Bank Transfer</option>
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
                            <button type="submit" class="btn btn-primary" id="placeOrderBtn">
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
                                <span class="summary-item-qty">× <%= item.getQuantity() %></span>
                            </div>
                            <span class="summary-item-price">NPR <%= item.getSubtotal() %></span>
                        </div>
                        <% } %>
                    </div>

                    <div class="summary-divider"></div>

                    <div class="summary-total">
                        <span class="total-label">Total</span>
                        <span class="total-amount">NPR <%= totalPrice %></span>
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
                <p>Fresh food, delivered with care</p>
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

<script src="<%= request.getContextPath() %>/js/app.js"></script>
<script>
    // Phone number input validation
    document.getElementById('phone').addEventListener('input', function(e) {
        this.value = this.value.replace(/[^0-9]/g, '').slice(0, 10);
    });

    // Form submission handling
    document.getElementById('checkoutForm').addEventListener('submit', function(e) {
        const btn = document.getElementById('placeOrderBtn');
        btn.disabled = true;
        btn.innerHTML = '<span>Processing order...</span>';
    });
</script>
</body>
</html>