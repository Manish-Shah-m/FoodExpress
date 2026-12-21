-- =====================================================
-- Online Food Delivery System - Database Schema
-- =====================================================

DROP DATABASE IF EXISTS food_delivery_db;
CREATE DATABASE food_delivery_db;
USE food_delivery_db;

-- Table: Admin
CREATE TABLE Admin (
                       admin_id INT AUTO_INCREMENT PRIMARY KEY,
                       username VARCHAR(50) NOT NULL UNIQUE,
                       password VARCHAR(100) NOT NULL,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
                       user_id INT AUTO_INCREMENT PRIMARY KEY,
                       full_name VARCHAR(100) NOT NULL,
                       email VARCHAR(150) NOT NULL UNIQUE,
                       phone VARCHAR(20),
                       password_hash VARCHAR(255) NOT NULL,
                       role VARCHAR(20) NOT NULL DEFAULT 'CUSTOMER',
                       account_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Table: FoodItem
CREATE TABLE FoodItem (
                          item_id INT AUTO_INCREMENT PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          description TEXT,
                          price DECIMAL(10, 2) NOT NULL,
                          category VARCHAR(50) NOT NULL,
                          image VARCHAR(255) DEFAULT 'placeholder.jpg',
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

ALTER TABLE FoodItem ADD COLUMN ingredients TEXT NULL,
                     ADD COLUMN dietary_classification VARCHAR(50) DEFAULT 'VEGETARIAN',
                     ADD COLUMN spice_level VARCHAR(30) DEFAULT 'Mild',
                     ADD COLUMN available BOOLEAN DEFAULT TRUE,
                     ADD COLUMN customizations TEXT NULL;

-- Table: Cart
CREATE TABLE Cart (
                      cart_id INT AUTO_INCREMENT PRIMARY KEY,
                      session_id VARCHAR(100) NOT NULL,
                      item_id INT NOT NULL,
                      quantity INT NOT NULL DEFAULT 1,
                      user_id INT NULL,
                      customization VARCHAR(100) NULL,
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                      FOREIGN KEY (item_id) REFERENCES FoodItem(item_id) ON DELETE CASCADE,
                      FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Table: Orders
CREATE TABLE Orders (
                        order_id INT AUTO_INCREMENT PRIMARY KEY,
                        user_id INT NULL,
                        customer_name VARCHAR(100) NOT NULL,
                        address VARCHAR(255) NOT NULL,
                        phone VARCHAR(15) NOT NULL,
                        total_price DECIMAL(10, 2) NOT NULL,
                        delivery_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
                        delivery_distance_km DECIMAL(8, 3) NULL,
                        delivery_latitude DECIMAL(10, 7) NULL,
                        delivery_longitude DECIMAL(10, 7) NULL,
                        payment_method VARCHAR(50) NOT NULL,
                        order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
                        status VARCHAR(20) DEFAULT 'Pending',
                        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);

CREATE TABLE delivery_pricing (
    config_id TINYINT PRIMARY KEY,
    base_fee DECIMAL(10, 2) NOT NULL DEFAULT 20.00,
    per_km_rate DECIMAL(10, 2) NOT NULL DEFAULT 15.00,
    minimum_fee DECIMAL(10, 2) NOT NULL DEFAULT 30.00,
    max_distance_km DECIMAL(8, 2) NOT NULL DEFAULT 15.00,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO delivery_pricing (config_id, base_fee, per_km_rate, minimum_fee, max_distance_km, enabled)
VALUES (1, 20.00, 15.00, 30.00, 15.00, TRUE);

-- Table: OrderDetails
CREATE TABLE OrderDetails (
                              order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
                              order_id INT NOT NULL,
                              item_id INT NOT NULL,
                              quantity INT NOT NULL,
                              price DECIMAL(10, 2) NOT NULL,
                              FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
                              FOREIGN KEY (item_id) REFERENCES FoodItem(item_id) ON DELETE CASCADE
);

-- Insert Demo Admin Account
INSERT INTO Admin (username, password) VALUES ('admin', 'admin123');

-- Insert Sample Food Items (Nepali & Indian Cuisine)
INSERT INTO FoodItem (name, description, price, category, image) VALUES
                                                                     ('Dal Bhat', 'Traditional Nepali meal with lentil soup, rice, vegetables, and pickle', 250.00, 'Nepali', 'dalbhat.jpg'),
                                                                     ('Momo (Veg)', 'Steamed dumplings filled with mixed vegetables served with tomato chutney', 150.00, 'Nepali', 'momo-veg.jpg'),
                                                                     ('Momo (Chicken)', 'Steamed dumplings filled with minced chicken served with spicy sauce', 180.00, 'Nepali', 'momo-chicken.jpg'),
                                                                     ('Chow Mein', 'Stir-fried noodles with vegetables and soy sauce', 120.00, 'Nepali', 'chowmein.jpg'),
                                                                     ('Thukpa', 'Tibetan noodle soup with vegetables and spices', 160.00, 'Nepali', 'thukpa.jpg'),
                                                                     ('Sel Roti', 'Traditional Nepali sweet rice bread', 80.00, 'Nepali', 'selroti.jpg'),
                                                                     ('Samosa', 'Deep-fried pastry with spiced potato filling', 60.00, 'Indian', 'samosa.jpg'),
                                                                     ('Biryani (Veg)', 'Fragrant basmati rice with mixed vegetables and aromatic spices', 220.00, 'Indian', 'biryani-veg.jpg'),
                                                                     ('Biryani (Chicken)', 'Fragrant basmati rice with tender chicken and aromatic spices', 280.00, 'Indian', 'biryani-chicken.jpg'),
                                                                     ('Paneer Tikka', 'Grilled cottage cheese marinated in spiced yogurt', 240.00, 'Indian', 'paneer-tikka.jpg'),
                                                                     ('Butter Chicken', 'Creamy tomato-based curry with tender chicken pieces', 320.00, 'Indian', 'butter-chicken.jpg'),
                                                                     ('Naan', 'Soft leavened flatbread baked in tandoor', 40.00, 'Indian', 'naan.jpg'),
                                                                     ('Chole Bhature', 'Spicy chickpea curry served with deep-fried bread', 180.00, 'Indian', 'chole-bhature.jpg'),
                                                                     ('Lassi', 'Traditional yogurt-based drink (sweet or salted)', 80.00, 'Beverages', 'lassi.jpg'),
                                                                     ('Masala Tea', 'Indian spiced tea with milk', 30.00, 'Beverages', 'masala-tea.jpg');

INSERT INTO FoodItem
(name, description, price, category, image, ingredients, dietary_classification, spice_level, available, customizations)
VALUES
('Spicy Chicken Momo', 'Steamed chicken dumplings with a spicy tomato dipping sauce', 280.00, 'Nepali',
 'momo-chicken.jpg', 'Flour, chicken, onion, garlic, ginger, chilli', 'NON_VEG', 'Spicy', TRUE,
 'Less spicy, Extra spicy, Sauce on side'),
('Coke', 'Chilled carbonated cola drink', 60.00, 'Beverages',
 'coke.jpg', 'Carbonated water, sugar, cola flavouring', 'VEGAN', 'Not spicy', TRUE,
 'No customization listed');

-- Verify data
SELECT * FROM Admin;
SELECT * FROM FoodItem;

-- =====================================================
-- Sample Queries for Testing
-- =====================================================

-- Get all food items by category
SELECT * FROM FoodItem WHERE category = 'Nepali' ORDER BY name;

-- Search food items
SELECT * FROM FoodItem WHERE name LIKE '%momo%' OR description LIKE '%momo%';

-- Get cart items with food details
SELECT c.cart_id, c.quantity, f.name, f.price, (c.quantity * f.price) AS subtotal
FROM Cart c
         JOIN FoodItem f ON c.item_id = f.item_id
WHERE c.session_id = 'demo-session';

-- Get order with details
SELECT o.order_id, o.customer_name, o.total_price, o.order_date,
       od.quantity, f.name, od.price
FROM Orders o
         JOIN OrderDetails od ON o.order_id = od.order_id
         JOIN FoodItem f ON od.item_id = f.item_id
WHERE o.order_id = 1;

-- Get all orders (for admin dashboard)
SELECT order_id, customer_name, phone, total_price, payment_method,
       order_date, status
FROM Orders
ORDER BY order_date DESC;