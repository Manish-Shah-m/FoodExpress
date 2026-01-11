<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.fooddelivery.dao.FoodItemDAO" %>
<%@ page import="com.fooddelivery.dao.OrderDAO" %>
<%@ page import="com.fooddelivery.model.FoodItem" %>
<%@ page import="com.fooddelivery.model.Order" %>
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

    try {
        foodItems = foodItemDAO.getAllFoodItems();
        orders = orderDAO.getAllOrders();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - FoodExpress</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<!-- Navigation -->
<nav class="navbar">
    <div class="container">
        <div class="nav-brand">
            <h2>🍽️ FoodExpress - Admin</h2>
        </div>
        <ul class="nav-menu">
            <li><span>👤 <%= adminUsername %></span></li>
            <li><a href="index.jsp">View Site</a></li>
            <li><a href="adminLogout">Logout</a></li>
        </ul>
    </div>
</nav>

<!-- Dashboard Section -->
<section class="dashboard-section">
    <div class="container">
        <h1>📊 Dashboard</h1>

        <% String success = (String) request.getAttribute("success"); %>
        <% if (success != null) { %>
        <div class="alert alert-success">✓ <%= success %></div>
        <% } %>

        <% String error = (String) request.getAttribute("error"); %>
        <% if (error != null) { %>
        <div class="alert alert-error">✗ <%= error %></div>
        <% } %>

        <!-- Tab Buttons -->
        <div class="tab-buttons">
            <button class="tab-button active" onclick="showTab('foodItems', this)">
                🍕 Food Items (<%= foodItems.size() %>)
            </button>
            <button class="tab-button" onclick="showTab('orders', this)">
                📦 Orders (<%= orders.size() %>)
            </button>
        </div>

        <!-- Food Items Tab -->
        <div id="foodItems" class="tab-content active">
            <div class="admin-card">
                <h2>➕ Add New Food Item</h2>
                <form action="addFood" method="post" enctype="multipart/form-data" class="admin-form">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="name">Food Name *</label>
                            <input type="text" id="name" name="name" class="form-control" required
                                   placeholder="e.g., Chicken Momo">
                        </div>
                        <div class="form-group">
                            <label for="price">Price (NPR) *</label>
                            <input type="number" id="price" name="price" class="form-control"
                                   step="0.01" min="0" required placeholder="e.g., 250">
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="description">Description *</label>
                        <textarea id="description" name="description" class="form-control"
                                  rows="3" required placeholder="Describe the food item..."></textarea>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="category">Category *</label>
                            <select id="category" name="category" class="form-control" required>
                                <option value="">Select Category</option>
                                <option value="Nepali">Nepali</option>
                                <option value="Indian">Indian</option>
                                <option value="Beverages">Beverages</option>
                                <option value="Desserts">Desserts</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="image">Image (JPG/PNG)</label>
                            <input type="file" id="image" name="image" class="form-control" accept="image/*">
                            <small>Leave empty to use placeholder image</small>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary">✓ Add Food Item</button>
                </form>
            </div>

            <div class="admin-card">
                <h2>📋 All Food Items</h2>
                <div style="overflow-x: auto;">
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
                            <td colspan="7" class="text-center">No food items found. Add some items above.</td>
                        </tr>
                        <% } else { %>
                        <% for (FoodItem item : foodItems) {
                            String desc = item.getDescription();
                            String shortDesc = desc.length() > 50 ? desc.substring(0, 50) + "..." : desc;
                            String escapedName = item.getName().replace("'", "\\'").replace("\"", "&quot;");
                            String escapedDesc = desc.replace("'", "\\'").replace("\"", "&quot;").replace("\n", " ").replace("\r", "");
                        %>
                        <tr>
                            <td>#<%= item.getItemId() %></td>
                            <td>
                                <img src="<%= request.getContextPath() %>/uploads/<%= item.getImage() %>"
                                     alt="<%= item.getName() %>"
                                     class="table-image"
                                     onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=100'">
                            </td>
                            <td><strong><%= item.getName() %></strong></td>
                            <td><%= shortDesc %></td>
                            <td><strong>NPR <%= item.getPrice() %></strong></td>
                            <td><span class="category-badge"><%= item.getCategory() %></span></td>
                            <td class="action-buttons">
                                <button onclick="editItem(<%= item.getItemId() %>, '<%= escapedName %>', '<%= escapedDesc %>', <%= item.getPrice() %>, '<%= item.getCategory() %>', '<%= item.getImage() %>')"
                                        class="btn btn-sm btn-warning">✏️ Edit</button>
                                <a href="deleteFood?id=<%= item.getItemId() %>"
                                   class="btn btn-sm btn-danger"
                                   onclick="return confirm('Are you sure you want to delete <%= escapedName %>?')">🗑️ Delete</a>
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
        <div id="orders" class="tab-content">
            <div class="admin-card">
                <h2>📦 All Orders</h2>
                <div style="overflow-x: auto;">
                    <table class="admin-table">
                        <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Customer</th>
                            <th>Phone</th>
                            <th>Address</th>
                            <th>Total</th>
                            <th>Payment</th>
                            <th>Date</th>
                            <th>Status</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% if (orders.isEmpty()) { %>
                        <tr>
                            <td colspan="8" class="text-center">No orders found yet.</td>
                        </tr>
                        <% } else { %>
                        <% for (Order order : orders) { %>
                        <tr>
                            <td><strong>#<%= order.getOrderId() %></strong></td>
                            <td><%= order.getCustomerName() %></td>
                            <td><%= order.getPhone() %></td>
                            <td><%= order.getAddress() %></td>
                            <td><strong>NPR <%= order.getTotalPrice() %></strong></td>
                            <td><%= order.getPaymentMethod() %></td>
                            <td><%= order.getOrderDate() %></td>
                            <td><span class="status-badge"><%= order.getStatus() %></span></td>
                        </tr>
                        <% } %>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Edit Modal -->
<div id="editModal" class="modal">
    <div class="modal-content">
        <span class="close" onclick="closeEditModal()">&times;</span>
        <h2>✏️ Edit Food Item</h2>
        <form action="updateFood" method="post" enctype="multipart/form-data" class="admin-form">
            <input type="hidden" id="editItemId" name="itemId">
            <input type="hidden" id="editCurrentImage" name="currentImage">

            <div class="form-row">
                <div class="form-group">
                    <label for="editName">Food Name *</label>
                    <input type="text" id="editName" name="name" class="form-control" required>
                </div>
                <div class="form-group">
                    <label for="editPrice">Price (NPR) *</label>
                    <input type="number" id="editPrice" name="price" class="form-control"
                           step="0.01" min="0" required>
                </div>
            </div>

            <div class="form-group">
                <label for="editDescription">Description *</label>
                <textarea id="editDescription" name="description" class="form-control"
                          rows="3" required></textarea>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="editCategory">Category *</label>
                    <select id="editCategory" name="category" class="form-control" required>
                        <option value="Nepali">Nepali</option>
                        <option value="Indian">Indian</option>
                        <option value="Beverages">Beverages</option>
                        <option value="Desserts">Desserts</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="editImage">New Image (optional)</label>
                    <input type="file" id="editImage" name="image" class="form-control" accept="image/*">
                </div>
            </div>

            <div class="form-actions">
                <button type="button" class="btn btn-secondary" onclick="closeEditModal()">Cancel</button>
                <button type="submit" class="btn btn-primary">✓ Update Item</button>
            </div>
        </form>
    </div>
</div>

<!-- Footer -->
<footer class="footer">
    <div class="container">
        <p>&copy; 2024 FoodExpress - Admin Panel</p>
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
        var buttons = document.getElementsByClassName('tab-button');
        for (var i = 0; i < buttons.length; i++) {
            buttons[i].classList.remove('active');
        }
        // Show selected tab and activate button
        document.getElementById(tabName).classList.add('active');
        btn.classList.add('active');
    }

    function editItem(itemId, name, description, price, category, image) {
        document.getElementById('editItemId').value = itemId;
        document.getElementById('editName').value = name;
        document.getElementById('editDescription').value = description;
        document.getElementById('editPrice').value = price;
        document.getElementById('editCategory').value = category;
        document.getElementById('editCurrentImage').value = image;
        document.getElementById('editModal').style.display = 'block';
    }

    function closeEditModal() {
        document.getElementById('editModal').style.display = 'none';
    }

    window.onclick = function(event) {
        var modal = document.getElementById('editModal');
        if (event.target == modal) {
            modal.style.display = 'none';
        }
    }
</script>
</body>
</html>