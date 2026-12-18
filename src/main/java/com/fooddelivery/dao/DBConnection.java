package com.fooddelivery.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final com.fooddelivery.util.Environment ENVIRONMENT =
            com.fooddelivery.util.Environment.getInstance();
    private static final String DB_URL = ENVIRONMENT.getOrDefault(
            "DB_URL",
            "jdbc:mysql://localhost:3306/food_delivery_db?useSSL=false&serverTimezone=UTC");
    private static final String DB_USER = ENVIRONMENT.getOrDefault("DB_USER", "root");
    private static final String DB_PASSWORD = ENVIRONMENT.getOrDefault("DB_PASSWORD", "MANISH@S1");
    private static final String DB_DRIVER = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            Class.forName(DB_DRIVER);
            System.out.println("✓ MySQL JDBC Driver loaded successfully");
        } catch (ClassNotFoundException e) {
            System.err.println("✗ MySQL JDBC Driver not found!");
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        try {
            Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            System.out.println("✓ Database connection successful");
            return conn;
        } catch (SQLException e) {
            System.err.println("✗ Database connection failed!");
            System.err.println("URL: " + DB_URL);
            System.err.println("User: " + DB_USER);
            throw e;
        }
    }

    public static void closeConnection(Connection connection) {
        if (connection != null) {
            try {
                connection.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}