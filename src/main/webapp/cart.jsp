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
                <a href="<%= request.getContextPath() %>/">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                        <polyline points="9 22 9 12 15 12 15 22"></polyline>
                    </svg>
                    <span>Home</span>
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/cart.jsp" class="active" aria-current="page">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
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
                <a href="<%= request.getContextPath() %>/adminLogin.jsp">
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
    <section class="cart-section">
        <div class="container">
            <h1>Shopping Cart</h1>

            <% if (cartItems.isEmpty()) { %>
            <!-- Empty Cart State -->
            <div class="empty-cart">
                <svg width="120" height="120" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" style="color: #DEE2E6; margin: 0 auto 24px;" aria-hidden="true">
                    <circle cx="9" cy="21" r="1"></circle>
                    <circle cx="20" cy="21" r="1"></circle>
                    <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                </svg>
                <p>Your cart is empty</p>
                <p style="font-size: 14px; color: #6C757D; margin-bottom: 32px;">Start adding delicious items to your cart</p>
                <a href="<%= request.getContextPath() %>/" class="btn btn-primary">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                        <polyline points="9 22 9 12 15 12 15 22"></polyline>
                    </svg>
                    <span>Browse Menu</span>
                </a>
            </div>
            <% } else { %>
            <!-- Cart Items Table -->
            <div class="cart-container">
                <table class="cart-table" aria-label="Shopping cart items">
                    <thead>
                    <tr>
                        <th scope="col">Item</th>
                        <th scope="col">Price</th>
                        <th scope="col">Quantity</th>
                        <th scope="col">Subtotal</th>
                        <th scope="col">Action</th>
                    </tr>
                    </thead>
                    <tbody>
                    <% for (Cart item : cartItems) { %>
                    <tr>
                        <td>
                            <div style="display: flex; align-items: center; gap: 16px;">
                                <img src="<%= request.getContextPath() %>/uploads/<%= item.getItemImage() %>"
                                     alt=""
                                     class="cart-item-image"
                                     loading="lazy"
                                     onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=100&h=100&fit=crop&q=80'">
                                <div>
                                    <strong style="font-size: 16px; color: #1A1A1A;"><%= item.getItemName() %></strong>
                                </div>
                            </div>
                        </td>
                        <td><span style="font-weight: 500;">NPR <%= item.getItemPrice() %></span></td>
                        <td><span style="font-weight: 600;"><%= item.getQuantity() %></span></td>
                        <td><strong style="color: #FF6B35;">NPR <%= item.getSubtotal() %></strong></td>
                        <td>
                            <a href="<%= request.getContextPath() %>/cart?action=remove&cartId=<%= item.getCartId() %>"
                               class="btn btn-danger btn-sm"
                               onclick="return confirm('Remove <%= item.getItemName() %> from cart?')"
                               aria-label="Remove <%= item.getItemName() %> from cart">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <polyline points="3 6 5 6 21 6"></polyline>
                                    <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
                                </svg>
                                <span>Remove</span>
                            </a>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                    <tfoot>
                    <tr>
                        <td colspan="3" class="text-right"><strong>Total:</strong></td>
                        <td><strong style="color: #FF6B35; font-size: 20px;">NPR <%= totalPrice %></strong></td>
                        <td></td>
                    </tr>
                    </tfoot>
                </table>

                <div class="cart-actions">
                    <div style="display: flex; gap: 12px;">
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
                    <a href="<%= request.getContextPath() %>/checkout.jsp" class="btn btn-primary btn-lg">
                        <span>Proceed to Checkout</span>
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <line x1="5" y1="12" x2="19" y2="12"></line>
                            <polyline points="12 5 19 12 12 19"></polyline>
                        </svg>
                    </a>
                </div>
            </div>
            <% } %>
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

<script src="<%= request.getContextPath() %>/js/app.js"></script>
</body>
</html>