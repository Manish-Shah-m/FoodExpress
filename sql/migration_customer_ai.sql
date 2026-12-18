-- phpMyAdmin: import this once into the existing food_delivery_db.
-- This migration is additive and preserves existing records.
USE food_delivery_db;

CREATE TABLE IF NOT EXISTS users (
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

DROP PROCEDURE IF EXISTS add_column_if_missing;
DELIMITER //
CREATE PROCEDURE add_column_if_missing()
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='Cart' AND COLUMN_NAME='user_id') THEN
        ALTER TABLE Cart ADD COLUMN user_id INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='Cart' AND COLUMN_NAME='customization') THEN
        ALTER TABLE Cart ADD COLUMN customization VARCHAR(100) NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='Orders' AND COLUMN_NAME='user_id') THEN
        ALTER TABLE Orders ADD COLUMN user_id INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='FoodItem' AND COLUMN_NAME='ingredients') THEN
        ALTER TABLE FoodItem ADD COLUMN ingredients TEXT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='FoodItem' AND COLUMN_NAME='dietary_classification') THEN
        ALTER TABLE FoodItem ADD COLUMN dietary_classification VARCHAR(50) DEFAULT 'VEGETARIAN';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='FoodItem' AND COLUMN_NAME='spice_level') THEN
        ALTER TABLE FoodItem ADD COLUMN spice_level VARCHAR(30) DEFAULT 'Mild';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='FoodItem' AND COLUMN_NAME='available') THEN
        ALTER TABLE FoodItem ADD COLUMN available BOOLEAN DEFAULT TRUE;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='food_delivery_db' AND TABLE_NAME='FoodItem' AND COLUMN_NAME='customizations') THEN
        ALTER TABLE FoodItem ADD COLUMN customizations TEXT NULL;
    END IF;
END//
DELIMITER ;
CALL add_column_if_missing();
DROP PROCEDURE add_column_if_missing;

UPDATE FoodItem SET dietary_classification = 'NON_VEG'
WHERE LOWER(name) LIKE '%chicken%' OR LOWER(description) LIKE '%chicken%';
UPDATE FoodItem SET dietary_classification = 'VEGAN'
WHERE LOWER(name) LIKE '%chow%' OR LOWER(name) LIKE '%thukpa%' OR LOWER(name) LIKE '%samosa%'
   OR LOWER(name) LIKE '%biryani (veg)%' OR LOWER(name) LIKE '%dal%'
   OR LOWER(description) LIKE '%vegetable%';
UPDATE FoodItem SET ingredients =
CASE
    WHEN LOWER(name) LIKE '%momo%' THEN 'Flour, vegetables or chicken, onion, garlic, ginger, spices'
    WHEN LOWER(name) LIKE '%coke%' THEN 'Carbonated water, sugar, flavouring'
    ELSE COALESCE(description, 'Ingredients available at the restaurant')
END
WHERE ingredients IS NULL;
UPDATE FoodItem SET spice_level =
CASE
    WHEN LOWER(name) LIKE '%chicken momo%' OR LOWER(name) LIKE '%chole%' OR LOWER(name) LIKE '%biryani (chicken)%'
        THEN 'Spicy'
    ELSE 'Medium'
END
WHERE spice_level IS NULL OR spice_level = 'Mild';
UPDATE FoodItem SET customizations =
CASE
    WHEN LOWER(name) LIKE '%momo%' THEN 'Less spicy, Extra spicy, Sauce on side'
    WHEN LOWER(name) LIKE '%biryani%' THEN 'Less spicy, Extra spicy'
    ELSE 'No customization listed'
END
WHERE customizations IS NULL;

INSERT IGNORE INTO FoodItem
(name, description, price, category, image, ingredients, dietary_classification, spice_level, available, customizations)
VALUES
('Spicy Chicken Momo', 'Steamed chicken dumplings with a spicy tomato dipping sauce', 280.00, 'Nepali',
 'momo-chicken.jpg', 'Flour, chicken, onion, garlic, ginger, chilli', 'NON_VEG', 'Spicy', TRUE,
 'Less spicy, Extra spicy, Sauce on side'),
('Coke', 'Chilled carbonated cola drink', 60.00, 'Beverages',
 'coke.jpg', 'Carbonated water, sugar, cola flavouring', 'VEGAN', 'Not spicy', TRUE,
 'No customization listed');
