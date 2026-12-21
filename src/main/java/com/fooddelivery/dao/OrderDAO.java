package com.fooddelivery.dao;

import com.fooddelivery.model.Order;
import com.fooddelivery.model.OrderDetail;
import com.fooddelivery.model.DeliveryPricing;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class OrderDAO {

    private static final Logger LOGGER = Logger.getLogger(OrderDAO.class.getName());

    public int createOrder(Order order, List<OrderDetail> orderDetails) {
        return createOrder(order, orderDetails, null);
    }

    public int createOrder(Order order, List<OrderDetail> orderDetails, Integer userId) {
        if (userId == null) {
            return createOrderRaw(order, orderDetails, null, null);
        }
        return createOrderRaw(order, orderDetails, userId, null);
    }

    public int createOrderWithDelivery(Order order, List<OrderDetail> orderDetails,
                                       Integer userId, DeliveryPricing expectedPricing) {
        return createOrderRaw(order, orderDetails, userId, expectedPricing);
    }

    private int createOrderRaw(Order order, List<OrderDetail> orderDetails, Integer userId,
                               DeliveryPricing expectedPricing) {
        String orderQuery = expectedPricing == null
                ? "INSERT INTO Orders (customer_name, address, phone, total_price, payment_method, user_id) VALUES (?, ?, ?, ?, ?, ?)"
                : "INSERT INTO Orders (customer_name, address, phone, total_price, payment_method, user_id, "
                + "delivery_fee, delivery_distance_km, delivery_latitude, delivery_longitude) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String detailQuery = "INSERT INTO OrderDetails (order_id, item_id, quantity, price) VALUES (?, ?, ?, ?)";

        if (expectedPricing != null
                && (order.getDeliveryLatitude() == null || order.getDeliveryLongitude() == null)) {
            LOGGER.warning("Refusing to create an order without validated delivery coordinates");
            return -1;
        }

        Connection conn = null;
        PreparedStatement orderStmt = null;
        PreparedStatement detailStmt = null;
        int orderId = -1;

        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            if (expectedPricing != null) {
                DeliveryPricing currentPricing = new DeliveryPricingDAO().getCurrentForUpdate(conn);
                if (!expectedPricing.hasSameRates(currentPricing) || !currentPricing.isEnabled()
                        || order.getDeliveryDistanceKm() == null
                        || order.getDeliveryDistanceKm().compareTo(currentPricing.getMaxDistanceKm()) > 0) {
                    conn.rollback();
                    return -2;
                }
            }

            // Insert order
            orderStmt = conn.prepareStatement(orderQuery, Statement.RETURN_GENERATED_KEYS);
            orderStmt.setString(1, order.getCustomerName());
            orderStmt.setString(2, order.getAddress());
            orderStmt.setString(3, order.getPhone());
            orderStmt.setBigDecimal(4, order.getTotalPrice());
            orderStmt.setString(5, order.getPaymentMethod());
            if (userId == null) orderStmt.setNull(6, Types.INTEGER);
            else orderStmt.setInt(6, userId);
            if (expectedPricing != null) {
                orderStmt.setBigDecimal(7, order.getDeliveryFee());
                orderStmt.setBigDecimal(8, order.getDeliveryDistanceKm());
                orderStmt.setBigDecimal(9, order.getDeliveryLatitude());
                orderStmt.setBigDecimal(10, order.getDeliveryLongitude());
            }

            int rowsAffected = orderStmt.executeUpdate();

            if (rowsAffected > 0) {
                try (ResultSet rs = orderStmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        orderId = rs.getInt(1);
                    }
                }

                // Insert order details
                detailStmt = conn.prepareStatement(detailQuery);
                for (OrderDetail detail : orderDetails) {
                    detailStmt.setInt(1, orderId);
                    detailStmt.setInt(2, detail.getItemId());
                    detailStmt.setInt(3, detail.getQuantity());
                    detailStmt.setBigDecimal(4, detail.getPrice());
                    detailStmt.addBatch();
                }
                detailStmt.executeBatch();

                conn.commit();
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error creating order", e);
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Error rolling back transaction", ex);
                }
            }
            orderId = -1;
        } finally {
            closeResources(orderStmt, detailStmt, conn);
        }

        return orderId;
    }

    public List<Order> getAllOrders() {
        List<Order> orders = new ArrayList<>();
        String query = "SELECT * FROM Orders ORDER BY order_date DESC";

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {

            while (rs.next()) {
                orders.add(mapResultSetToOrder(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching all orders", e);
        }

        return orders;
    }

    public List<Order> getOrdersByUser(int userId) {
        List<Order> orders = new ArrayList<>();
        String query = "SELECT * FROM Orders WHERE user_id = ? ORDER BY order_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) orders.add(mapResultSetToOrder(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching customer orders", e);
        }
        return orders;
    }

    public Order getOrderById(int orderId) {
        String query = "SELECT * FROM Orders WHERE order_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setInt(1, orderId);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToOrder(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching order by ID", e);
        }

        return null;
    }

    public List<OrderDetail> getOrderDetails(int orderId) {
        String query = "SELECT od.*, f.name, f.image FROM OrderDetails od " +
                "JOIN FoodItem f ON od.item_id = f.item_id " +
                "WHERE od.order_id = ?";
        return loadOrderDetails(query, orderId, null);
    }

    public List<OrderDetail> getOrderDetailsForUser(int orderId, int userId) {
        String query = "SELECT od.*, f.name, f.image FROM OrderDetails od " +
                "JOIN FoodItem f ON od.item_id = f.item_id " +
                "JOIN Orders o ON o.order_id = od.order_id " +
                "WHERE od.order_id = ? AND o.user_id = ?";
        return loadOrderDetails(query, orderId, userId);
    }

    private List<OrderDetail> loadOrderDetails(String query, int orderId, Integer userId) {
        List<OrderDetail> orderDetails = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setInt(1, orderId);
            if (userId != null) stmt.setInt(2, userId);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    orderDetails.add(mapResultSetToOrderDetail(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching order details", e);
        }

        return orderDetails;
    }

    private OrderDetail mapResultSetToOrderDetail(ResultSet rs) throws SQLException {
        OrderDetail detail = new OrderDetail();
        detail.setOrderDetailId(rs.getInt("order_detail_id"));
        detail.setOrderId(rs.getInt("order_id"));
        detail.setItemId(rs.getInt("item_id"));
        detail.setQuantity(rs.getInt("quantity"));
        detail.setPrice(rs.getBigDecimal("price"));
        detail.setItemName(rs.getString("name"));
        detail.setItemImage(rs.getString("image"));
        return detail;
    }

    public boolean updateOrderStatus(int orderId, String status) {
        String query = "UPDATE Orders SET status = ? WHERE order_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, status);
            stmt.setInt(2, orderId);

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating order status", e);
            return false;
        }
    }

    private Order mapResultSetToOrder(ResultSet rs) throws SQLException {
        Order order = new Order();
        order.setOrderId(rs.getInt("order_id"));
        order.setCustomerName(rs.getString("customer_name"));
        order.setAddress(rs.getString("address"));
        order.setPhone(rs.getString("phone"));
        order.setTotalPrice(rs.getBigDecimal("total_price"));
        order.setDeliveryFee(rs.getBigDecimal("delivery_fee"));
        order.setDeliveryDistanceKm(rs.getBigDecimal("delivery_distance_km"));
        order.setDeliveryLatitude(rs.getBigDecimal("delivery_latitude"));
        order.setDeliveryLongitude(rs.getBigDecimal("delivery_longitude"));
        order.setPaymentMethod(rs.getString("payment_method"));
        order.setOrderDate(rs.getTimestamp("order_date"));
        order.setStatus(rs.getString("status"));
        return order;
    }

    private void closeResources(PreparedStatement stmt1, PreparedStatement stmt2, Connection conn) {
        try {
            if (stmt1 != null) stmt1.close();
            if (stmt2 != null) stmt2.close();
            if (conn != null) {
                conn.setAutoCommit(true);
                conn.close();
            }
        } catch (SQLException e) {
            LOGGER.log(Level.WARNING, "Error closing resources", e);
        }
    }
}