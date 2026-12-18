package com.fooddelivery.dao;

import com.fooddelivery.model.DeliveryPricing;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DeliveryPricingDAO {
    public DeliveryPricing getCurrent() throws SQLException {
        String query = "SELECT base_fee, per_km_rate, minimum_fee, max_distance_km, enabled "
                + "FROM delivery_pricing WHERE config_id = 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(query);
             ResultSet resultSet = statement.executeQuery()) {
            if (!resultSet.next()) {
                throw new SQLException("Delivery pricing is not configured. Apply the delivery pricing database migration.");
            }
            return map(resultSet);
        }
    }

    public void save(DeliveryPricing pricing) throws SQLException {
        String query = "INSERT INTO delivery_pricing "
                + "(config_id, base_fee, per_km_rate, minimum_fee, max_distance_km, enabled) "
                + "VALUES (1, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE "
                + "base_fee = VALUES(base_fee), per_km_rate = VALUES(per_km_rate), "
                + "minimum_fee = VALUES(minimum_fee), max_distance_km = VALUES(max_distance_km), "
                + "enabled = VALUES(enabled)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(query)) {
            statement.setBigDecimal(1, pricing.getBaseFee());
            statement.setBigDecimal(2, pricing.getPerKmRate());
            statement.setBigDecimal(3, pricing.getMinimumFee());
            statement.setBigDecimal(4, pricing.getMaxDistanceKm());
            statement.setBoolean(5, pricing.isEnabled());
            statement.executeUpdate();
        }
    }

    public DeliveryPricing getCurrentForUpdate(Connection connection) throws SQLException {
        String query = "SELECT base_fee, per_km_rate, minimum_fee, max_distance_km, enabled "
                + "FROM delivery_pricing WHERE config_id = 1 FOR UPDATE";
        try (PreparedStatement statement = connection.prepareStatement(query);
             ResultSet resultSet = statement.executeQuery()) {
            if (!resultSet.next()) {
                throw new SQLException("Delivery pricing is not configured");
            }
            return map(resultSet);
        }
    }

    private DeliveryPricing map(ResultSet resultSet) throws SQLException {
        return new DeliveryPricing(
                resultSet.getBigDecimal("base_fee"),
                resultSet.getBigDecimal("per_km_rate"),
                resultSet.getBigDecimal("minimum_fee"),
                resultSet.getBigDecimal("max_distance_km"),
                resultSet.getBoolean("enabled"));
    }
}
