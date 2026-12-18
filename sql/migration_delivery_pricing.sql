-- Apply once to an existing food_delivery_db. Existing order totals and records are preserved.
USE food_delivery_db;

CREATE TABLE IF NOT EXISTS delivery_pricing (
    config_id TINYINT PRIMARY KEY,
    base_fee DECIMAL(10, 2) NOT NULL DEFAULT 20.00,
    per_km_rate DECIMAL(10, 2) NOT NULL DEFAULT 15.00,
    minimum_fee DECIMAL(10, 2) NOT NULL DEFAULT 30.00,
    max_distance_km DECIMAL(8, 2) NOT NULL DEFAULT 15.00,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT IGNORE INTO delivery_pricing
    (config_id, base_fee, per_km_rate, minimum_fee, max_distance_km, enabled)
VALUES (1, 20.00, 15.00, 30.00, 15.00, TRUE);

DROP PROCEDURE IF EXISTS add_delivery_order_columns;
DELIMITER //
CREATE PROCEDURE add_delivery_order_columns()
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                   WHERE TABLE_SCHEMA = 'food_delivery_db' AND TABLE_NAME = 'Orders'
                     AND COLUMN_NAME = 'delivery_fee') THEN
        ALTER TABLE Orders ADD COLUMN delivery_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.00;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                   WHERE TABLE_SCHEMA = 'food_delivery_db' AND TABLE_NAME = 'Orders'
                     AND COLUMN_NAME = 'delivery_distance_km') THEN
        ALTER TABLE Orders ADD COLUMN delivery_distance_km DECIMAL(8, 3) NULL;
    END IF;
END//
DELIMITER ;
CALL add_delivery_order_columns();
DROP PROCEDURE add_delivery_order_columns;
