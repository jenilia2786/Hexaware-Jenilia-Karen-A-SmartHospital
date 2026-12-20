CREATE DATABASE IF NOT EXISTS RetailSalesDB;
USE RetailSalesDB;

-- Create Customers Table

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(100)
);

-- Create Products Table

CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(100)
);

-- Create Orders Table

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Create Order Items Table

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Create Payments Table

CREATE TABLE IF NOT EXISTS payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Task 1: Eight SQL Reporting Queries

-- Query 1: Top 5 Products by Revenue

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;


-- Query 2: Month-wise Sales

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity * oi.unit_price) AS monthly_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- Query 3: Customers with More Than Three Orders

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;


-- Query 4: Average Basket Value per City

SELECT
    city,
    AVG(order_total) AS average_basket_value
FROM (
    SELECT
        c.city,
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.city, o.order_id
) AS order_values
GROUP BY city;


-- Query 5: Orders Without Payment

SELECT
    o.order_id,
    o.order_date,
    o.customer_id
FROM orders o
LEFT JOIN payments p
    ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;


-- Query 6: Customers with No Orders

SELECT
    c.customer_id,
    c.customer_name
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- Query 7: Product-Category Revenue Share

SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100 /
        (SELECT SUM(quantity * unit_price) FROM order_items),
        2
    ) AS revenue_percentage
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.category;


-- Query 8: Day with the Highest Sales

SELECT
    DATE(o.order_date) AS sales_date,
    SUM(oi.quantity * oi.unit_price) AS daily_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE(o.order_date)
ORDER BY daily_sales DESC
LIMIT 1;


-- Task 2: String, Date and Mathematical Functions

SELECT
    c.customer_id,
    UPPER(c.customer_name) AS customer_name,
    CONCAT('City: ', c.city) AS customer_city,
    o.order_id,
    DATEDIFF(CURDATE(), o.order_date) AS days_since_order,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS order_total,
    FORMAT(SUM(oi.quantity * oi.unit_price), 2) AS formatted_order_total
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.city,
    o.order_id,
    o.order_date
ORDER BY o.order_date DESC;


-- Task 3: NULL Behaviour in COUNT(*) COUNT(column) and AVG()

SELECT
    COUNT(*) AS total_order_rows,
    COUNT(p.payment_id) AS orders_with_payment,
    AVG(p.amount) AS average_payment_amount
FROM orders o
LEFT JOIN payments p
    ON o.order_id = p.order_id;