CREATE DATABASE IF NOT EXISTS retail_db;
USE retail_db;

-- Table creation
CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category_id INT,
    stock INT,
    price DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(50),
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS order_lines (
    line_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample records
INSERT IGNORE INTO products VALUES
(1, 'Laptop', 1, 20, 50000.00),
(2, 'Mouse', 1, 50, 500.00),
(3, 'Keyboard', 1, 15, 1000.00),
(4, 'Phone', 2, 30, 20000.00),
(5, 'Tablet', 2, 10, 15000.00),
(6, 'Headphones', 2, 25, 2000.00);


-- Task 1: Inventory reservation transaction

DELIMITER //

CREATE PROCEDURE reserve_stock(
    IN p_customer VARCHAR(50),
    IN p_product INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_order_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid quantity';
    END IF;

    UPDATE products
    SET stock = stock - p_quantity
    WHERE product_id = p_product
    AND stock >= p_quantity;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;

    SELECT price INTO v_price
    FROM products
    WHERE product_id = p_product;

    INSERT INTO orders (customer_name)
    VALUES (p_customer);

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_lines
    (order_id, product_id, quantity, price)
    VALUES
    (v_order_id, p_product, p_quantity, v_price);

    COMMIT;
END //

DELIMITER ;

CALL reserve_stock('Arun', 1, 2);

SELECT * FROM products;

SELECT * FROM orders;

SELECT * FROM order_lines;


-- Task 1: Testing rollback when stock is insufficient

SELECT stock FROM products
WHERE product_id = 5;

-- This call intentionally fails because stock is insufficient
CALL reserve_stock('Priya', 5, 100);

-- Check stock and orders after rollback
SELECT * FROM products
WHERE product_id = 5;

SELECT * FROM orders;

SELECT * FROM order_lines;


-- Task 2: Products with stock below category average

SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    p.stock
FROM products p
WHERE p.stock < (
    SELECT AVG(p2.stock)
    FROM products p2
    WHERE p2.category_id = p.category_id
);
