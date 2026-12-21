-- Apply once to an existing food_delivery_db; existing orders remain unchanged.
USE food_delivery_db;

DROP PROCEDURE IF EXISTS add_delivery_coordinate_columns;
DELIMITER //
CREATE PROCEDURE add_delivery_coordinate_columns()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = 'food_delivery_db'
          AND TABLE_NAME = 'Orders'
          AND COLUMN_NAME = 'delivery_latitude'
    ) THEN
        ALTER TABLE Orders ADD COLUMN delivery_latitude DECIMAL(10, 7) NULL;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = 'food_delivery_db'
          AND TABLE_NAME = 'Orders'
          AND COLUMN_NAME = 'delivery_longitude'
    ) THEN
        ALTER TABLE Orders ADD COLUMN delivery_longitude DECIMAL(10, 7) NULL;
    END IF;
END//
DELIMITER ;

CALL add_delivery_coordinate_columns();
DROP PROCEDURE add_delivery_coordinate_columns;
