package com.fooddelivery.dao;

import com.fooddelivery.model.Cart;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class CartDAO {

    private static final Logger LOGGER = Logger.getLogger(CartDAO.class.getName());

    public boolean addToCart(Cart cart) {
        // Check if item already exists in cart
        if (isItemInCart(cart.getSessionId(), cart.getItemId())) {
            return incrementCartQuantity(cart.getSessionId(), cart.getItemId(), cart.getQuantity());
        }

        String query = "INSERT INTO Cart (session_id, item_id, quantity) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, cart.getSessionId());
            stmt.setInt(2, cart.getItemId());
            stmt.setInt(3, cart.getQuantity());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error adding to cart", e);
            return false;
        }
    }

    private boolean isItemInCart(String sessionId, int itemId) {
        String query = "SELECT COUNT(*) FROM Cart WHERE session_id = ? AND item_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, sessionId);
            stmt.setInt(2, itemId);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error checking item in cart", e);
        }

        return false;
    }

    private boolean incrementCartQuantity(String sessionId, int itemId, int additionalQuantity) {
        String query = "UPDATE Cart SET quantity = quantity + ? WHERE session_id = ? AND item_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setInt(1, additionalQuantity);
            stmt.setString(2, sessionId);
            stmt.setInt(3, itemId);

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating cart quantity", e);
            return false;
        }
    }

    public boolean setCartQuantity(String cartKey, int cartId, int quantity) {
        String query = "UPDATE Cart SET quantity = ? WHERE cart_id = ? AND session_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, quantity);
            stmt.setInt(2, cartId);
            stmt.setString(3, cartKey);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error setting cart item quantity", e);
            return false;
        }
    }

    public List<Cart> getCartItems(String sessionId) {
        List<Cart> cartItems = new ArrayList<>();
        String query = "SELECT c.cart_id, c.session_id, c.item_id, c.quantity, c.created_at, " +
                "f.name, f.price, f.image, (c.quantity * f.price) AS subtotal " +
                "FROM Cart c " +
                "JOIN FoodItem f ON c.item_id = f.item_id " +
                "WHERE c.session_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, sessionId);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Cart cart = new Cart();
                    cart.setCartId(rs.getInt("cart_id"));
                    cart.setSessionId(rs.getString("session_id"));
                    cart.setItemId(rs.getInt("item_id"));
                    cart.setQuantity(rs.getInt("quantity"));
                    cart.setCreatedAt(rs.getTimestamp("created_at"));
                    cart.setItemName(rs.getString("name"));
                    cart.setItemPrice(rs.getBigDecimal("price"));
                    cart.setItemImage(rs.getString("image"));
                    cart.setSubtotal(rs.getBigDecimal("subtotal"));
                    cartItems.add(cart);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching cart items", e);
        }

        return cartItems;
    }

    public boolean moveGuestCartToAccount(String guestCartKey, String accountCartKey, int userId) {
        String query = "UPDATE Cart SET session_id = ?, user_id = ? WHERE session_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, accountCartKey);
            stmt.setInt(2, userId);
            stmt.setString(3, guestCartKey);
            stmt.executeUpdate();
            return true;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Unable to preserve guest cart during sign-in", e);
            return false;
        }
    }

    public boolean removeFromCart(int cartId) {
        String query = "DELETE FROM Cart WHERE cart_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setInt(1, cartId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error removing from cart", e);
            return false;
        }
    }

        public boolean removeFromCart(int cartId, String cartKey) {
            String query = "DELETE FROM Cart WHERE cart_id = ? AND session_id = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, cartId);
                stmt.setString(2, cartKey);
                return stmt.executeUpdate() > 0;
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error removing owned cart item", e);
                return false;
            }
        }

        public boolean removeCartItem(String cartKey, int itemId) {
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(
                         "DELETE FROM Cart WHERE session_id = ? AND item_id = ?")) {
                stmt.setString(1, cartKey);
                stmt.setInt(2, itemId);
                return stmt.executeUpdate() > 0;
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error removing cart item", e);
                return false;
            }
        }

    public boolean clearCart(String sessionId) {
        String query = "DELETE FROM Cart WHERE session_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, sessionId);
            stmt.executeUpdate();
            return true;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error clearing cart", e);
            return false;
        }
    }

    public int getCartItemCount(String sessionId) {
        String query = "SELECT COUNT(*) FROM Cart WHERE session_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, sessionId);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting cart count", e);
        }

        return 0;
    }
}