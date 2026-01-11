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
        cartCount = cartDAO.getCartItemCount(session.getId());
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
    <title>FoodExpress - Order Food Online | Fresh &amp; Fast Delivery</title>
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
                <a href="<%= request.getContextPath() %>/" class="active" aria-current="page">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                        <polyline points="9 22 9 12 15 12 15 22"></polyline>
                    </svg>
                    <span>Home</span>
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/cart.jsp">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="9" cy="21" r="1"></circle>
                        <circle cx="20" cy="21" r="1"></circle>
                        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path>
                    </svg>
                    <span>Cart</span>
                    <% if (cartCount > 0) { %>
                    <span class="cart-badge" aria-label="<%= cartCount %> items in cart"><%= cartCount %></span>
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

<!-- ==================== HERO SECTION ==================== -->
<section class="hero">
    <div class="container">
        <div class="hero-content">
            <h1>Order Food Online from Your Favorite Restaurants</h1>
            <p>Fresh ingredients delivered to your door. Fast, reliable, and delicious.</p>

            <form action="<%= request.getContextPath() %>/" method="get" class="search-form" role="search">
                <label for="search" class="sr-only">Search for dishes or restaurants</label>
                <input
                        type="search"
                        id="search"
                        name="search"
                        placeholder="Search for dishes, restaurants, or cuisines..."
                        value="<%= searchQuery != null ? searchQuery : "" %>"
                        class="search-input"
                        aria-label="Search food items">
                <button type="submit" class="btn btn-primary">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="11" cy="11" r="8"></circle>
                        <path d="m21 21-4.35-4.35"></path>
                    </svg>
                    <span>Search</span>
                </button>
            </form>
        </div>
    </div>
</section>

<!-- ==================== CATEGORY FILTER ==================== -->
<section class="categories" aria-label="Food categories">
    <div class="container">
        <div class="category-filter" role="tablist">
            <a href="<%= request.getContextPath() %>/"
               class="category-btn <%= category == null ? "active" : "" %>"
               role="tab"
               aria-selected="<%= category == null ? "true" : "false" %>">
                All Items
            </a>
            <% for (String cat : categories) { %>
            <a href="<%= request.getContextPath() %>/?category=<%= cat %>"
               class="category-btn <%= cat.equals(category) ? "active" : "" %>"
               role="tab"
               aria-selected="<%= cat.equals(category) ? "true" : "false" %>">
                <%= cat %>
            </a>
            <% } %>
        </div>
    </div>
</section>

<!-- ==================== MAIN CONTENT ==================== -->
<main>
    <section class="food-items">
        <div class="container">
            <h2 class="section-title">
                <% if (searchQuery != null && !searchQuery.trim().isEmpty()) { %>
                Search Results for "<%= searchQuery %>"
                <% } else if (category != null) { %>
                <%= category %> Cuisine
                <% } else { %>
                Popular Dishes
                <% } %>
            </h2>

            <% if (foodItems == null || foodItems.isEmpty()) { %>
            <!-- Empty State -->
            <div class="empty-cart">
                <svg width="120" height="120" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" style="color: #DEE2E6; margin-bottom: 24px;" aria-hidden="true">
                    <circle cx="12" cy="12" r="10"></circle>
                    <path d="M8 15h8"></path>
                    <path d="M9 9h.01"></path>
                    <path d="M15 9h.01"></path>
                </svg>
                <p>No food items found matching your search.</p>
                <a href="<%= request.getContextPath() %>/" class="btn btn-primary">Browse All Items</a>
            </div>
            <% } else { %>
            <!-- Food Grid -->
            <div class="food-grid">
                <% for (FoodItem item : foodItems) { %>
                <article class="food-card">
                    <div class="food-image">
                        <img src="<%= request.getContextPath() %>/uploads/<%= item.getImage() %>"
                             alt="<%= item.getName() %>"
                             loading="lazy"
                             onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=300&fit=crop&q=80'">
                    </div>
                    <div class="food-info">
                        <h3><%= item.getName() %></h3>
                        <p class="description"><%= item.getDescription() %></p>

                        <div class="food-footer">
                            <div class="price">
                                <span class="currency">NPR</span><%= item.getPrice() %>
                            </div>
                            <span class="category-badge"><%= item.getCategory() %></span>
                        </div>

                        <form action="<%= request.getContextPath() %>/cart" method="post">
                            <input type="hidden" name="action" value="add">
                            <input type="hidden" name="itemId" value="<%= item.getItemId() %>">

                            <div class="quantity-selector">
                                <label for="qty-<%= item.getItemId() %>">Quantity</label>
                                <input type="number"
                                       id="qty-<%= item.getItemId() %>"
                                       name="quantity"
                                       value="1"
                                       min="1"
                                       max="10"
                                       class="quantity-input"
                                       aria-label="Quantity for <%= item.getName() %>">
                            </div>

                            <button type="submit" class="btn btn-primary btn-block">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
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
    </section>
</main>

<!-- ==================== FOOTER ==================== -->
<footer class="footer" role="contentinfo">
    <div class="container">
        <p>&copy; 2024 FoodExpress. All rights reserved.</p>
        <p>Fresh food, delivered with care YYY</p>
    </div>
</footer>

<script src="<%= request.getContextPath() %>/js/app.js"></script>
</body>
</html>