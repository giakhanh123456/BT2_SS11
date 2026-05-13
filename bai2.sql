CREATE DATABASE clinic_inventory_system;
USE clinic_inventory_system;

-- =====================================================
-- TABLE
-- =====================================================

CREATE TABLE Inventory (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100),
    quantity INT
);

-- =====================================================
-- SAMPLE DATA
-- =====================================================

INSERT INTO Inventory VALUES
(10, 'Medical Mask', 1000),
(11, 'Gloves', 500);

-- =====================================================
-- OLD PROCEDURE
-- CURRENT BUG
-- =====================================================

DELIMITER $$

CREATE PROCEDURE AddInventory(
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN

    UPDATE Inventory
    SET quantity = quantity + p_quantity
    WHERE item_id = p_item_id;

END $$

DELIMITER ;

-- =====================================================
-- BUG REPRODUCTION
-- NEGATIVE INPUT
-- =====================================================

CALL AddInventory(10, -500);

SELECT * FROM Inventory WHERE item_id = 10;

-- =====================================================
-- EXPLANATION
-- =====================================================

-- The UPDATE statement directly adds p_quantity
-- into current stock quantity.
-- If p_quantity is negative,
-- inventory quantity will be reduced incorrectly.

-- =====================================================
-- DROP OLD PROCEDURE
-- =====================================================

DROP PROCEDURE IF EXISTS AddInventory;

-- =====================================================
-- FIXED PROCEDURE
-- =====================================================

DELIMITER $$

CREATE PROCEDURE AddInventory(
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN

    -- =========================================
    -- VALIDATE INPUT
    -- =========================================

    IF p_quantity > 0 THEN

        UPDATE Inventory
        SET quantity = quantity + p_quantity
        WHERE item_id = p_item_id;

        SELECT
        'Inventory added successfully' AS message;

    ELSE

        SELECT
        'Error: Quantity must be greater than 0'
        AS message;

    END IF;

END $$

DELIMITER ;

-- =====================================================
-- TEST VALID INPUT
-- =====================================================

CALL AddInventory(10, 200);

SELECT * FROM Inventory WHERE item_id = 10;

-- =====================================================
-- TEST INVALID INPUT
-- =====================================================

CALL AddInventory(10, -300);

SELECT * FROM Inventory WHERE item_id = 10;