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
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="description" content="FoodExpress Admin Dashboard - Manage food items and orders">
    <title>Admin Dashboard - FoodExpress</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

<!-- ==================== ADMIN NAVIGATION ==================== -->
<nav class="navbar admin-navbar" role="navigation" aria-label="Admin navigation">
    <div class="container">
        <div class="nav-brand">
            <a href="<%= request.getContextPath() %>/adminDashboard.jsp" aria-label="Admin Dashboard">
                <h2>FoodExpress Admin</h2>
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
<main class="admin-main">
    <section class="admin-section">
        <div class="container">
            <h1 class="admin-title">Dashboard</h1>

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
                        <div class="stat-label">Total Food Items</div>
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
                                      placeholder="Describe the food item..."></textarea>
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
                                <th>Total</th>
                                <th>Payment</th>
                                <th>Date</th>
                                <th>Status</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% if (orders.isEmpty()) { %>
                            <tr>
                                <td colspan="8" class="empty-row">No orders found yet.</td>
                            </tr>
                            <% } else { %>
                            <% for (Order order : orders) { %>
                            <tr>
                                <td><span class="id-badge">#<%= order.getOrderId() %></span></td>
                                <td><strong><%= order.getCustomerName() %></strong></td>
                                <td><%= order.getPhone() %></td>
                                <td class="address-cell"><%= order.getAddress() %></td>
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
<footer class="footer admin-footer" role="contentinfo">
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

    // Close modal on overlay click
    window.onclick = function(event) {
        var modal = document.getElementById('editModal');
        if (event.target == modal) {
            closeEditModal();
        }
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