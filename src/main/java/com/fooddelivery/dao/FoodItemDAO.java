package com.fooddelivery.dao;

import com.fooddelivery.model.FoodItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class FoodItemDAO {

    private static final Logger LOGGER = Logger.getLogger(FoodItemDAO.class.getName());

    public List<FoodItem> getAllFoodItems() {
        List<FoodItem> foodItems = new ArrayList<>();
        String query = "SELECT * FROM FoodItem ORDER BY created_at DESC";

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {

            while (rs.next()) {
                foodItems.add(mapResultSetToFoodItem(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching all food items", e);
        }

        return foodItems;
    }

    public FoodItem getFoodItemById(int itemId) {
        String query = "SELECT * FROM FoodItem WHERE item_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setInt(1, itemId);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToFoodItem(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching food item by ID", e);
        }

        return null;
    }

    public List<FoodItem> searchFoodItems(String keyword) {
        List<FoodItem> foodItems = new ArrayList<>();
        String query = "SELECT * FROM FoodItem WHERE name LIKE ? OR description LIKE ? OR category LIKE ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            String searchPattern = "%" + keyword + "%";
            stmt.setString(1, searchPattern);
            stmt.setString(2, searchPattern);
            stmt.setString(3, searchPattern);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    foodItems.add(mapResultSetToFoodItem(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error searching food items", e);
        }

        return foodItems;
    }

    public List<FoodItem> getFoodItemsByCategory(String category) {
        List<FoodItem> foodItems = new ArrayList<>();
        String query = "SELECT * FROM FoodItem WHERE category = ? ORDER BY name";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, category);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    foodItems.add(mapResultSetToFoodItem(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching food items by category", e);
        }

        return foodItems;
    }

    public boolean addFoodItem(FoodItem item) {
        String query = "INSERT INTO FoodItem (name, description, price, category, image) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, item.getName());
            stmt.setString(2, item.getDescription());
            stmt.setBigDecimal(3, item.getPrice());
            stmt.setString(4, item.getCategory());
            stmt.setString(5, item.getImage());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error adding food item", e);
            return false;
        }
    }

    public boolean updateFoodItem(FoodItem item) {
        String query = "UPDATE FoodItem SET name = ?, description = ?, price = ?, category = ?, image = ? WHERE item_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, item.getName());
            stmt.setString(2, item.getDescription());
            stmt.setBigDecimal(3, item.getPrice());
            stmt.setString(4, item.getCategory());
            stmt.setString(5, item.getImage());
            stmt.setInt(6, item.getItemId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating food item", e);
            return false;
        }
    }

    public boolean deleteFoodItem(int itemId) {
        String query = "DELETE FROM FoodItem WHERE item_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setInt(1, itemId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting food item", e);
            return false;
        }
    }

    public List<String> getAllCategories() {
        List<String> categories = new ArrayList<>();
        String query = "SELECT DISTINCT category FROM FoodItem ORDER BY category";

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {

            while (rs.next()) {
                categories.add(rs.getString("category"));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching categories", e);
        }

        return categories;
    }

    private FoodItem mapResultSetToFoodItem(ResultSet rs) throws SQLException {
        FoodItem item = new FoodItem();
        item.setItemId(rs.getInt("item_id"));
        item.setName(rs.getString("name"));
        item.setDescription(rs.getString("description"));
        item.setPrice(rs.getBigDecimal("price"));
        item.setCategory(rs.getString("category"));
        item.setImage(rs.getString("image"));
        item.setCreatedAt(rs.getTimestamp("created_at"));
        item.setUpdatedAt(rs.getTimestamp("updated_at"));
        try { item.setIngredients(rs.getString("ingredients")); } catch (SQLException ignored) {}
        try { item.setDietaryClassification(rs.getString("dietary_classification")); } catch (SQLException ignored) {}
        try { item.setSpiceLevel(rs.getString("spice_level")); } catch (SQLException ignored) {}
        try { item.setAvailable(rs.getBoolean("available")); } catch (SQLException ignored) {}
        try { item.setCustomizations(rs.getString("customizations")); } catch (SQLException ignored) {}
        return item;
    }
}