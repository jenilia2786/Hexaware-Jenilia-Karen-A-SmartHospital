CREATE DATABASE IF NOT EXISTS retail_returns_db;
USE retail_returns_db;

-- Table creation

CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    region VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    manager_id INT
);

CREATE TABLE IF NOT EXISTS sales (
    sale_id INT PRIMARY KEY,
    product_id INT,
    store_id INT,
    quantity INT,
    sale_date DATE
);

CREATE TABLE IF NOT EXISTS returns (
    return_id INT PRIMARY KEY,
    customer_id INT NULL,
    product_id INT,
    store_id INT,
    employee_id INT,
    quantity INT,
    return_date DATE,
    return_reason VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS refunds (
    refund_id INT PRIMARY KEY,
    return_id INT,
    refund_amount DECIMAL(10,2),
    refund_date DATE
);

CREATE TABLE IF NOT EXISTS returns_feedback (
    feedback_id INT PRIMARY KEY,
    return_id INT,
    feedback_text VARCHAR(255),
    rating INT
);


-- Task 1: Business questions using joins

-- Query 1: Products with a return rate above 10 percent

SELECT p.product_id, p.product_name,
       SUM(r.quantity) AS returned_quantity,
       SUM(s.quantity) AS sold_quantity,
       ROUND(
           SUM(r.quantity) * 100.0 / NULLIF(SUM(s.quantity), 0),
           2
       ) AS return_rate
FROM products p
INNER JOIN sales s
ON p.product_id = s.product_id
INNER JOIN returns r
ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(r.quantity) * 100.0 / NULLIF(SUM(s.quantity), 0) > 10;


-- Query 2: Customers with returns but no refund

SELECT DISTINCT c.customer_id, c.customer_name
FROM customers c
INNER JOIN returns r
ON c.customer_id = r.customer_id
LEFT JOIN refunds f
ON r.return_id = f.return_id
WHERE f.refund_id IS NULL;


-- Query 3: Store with the highest refund value

SELECT s.store_id, s.store_name,
       SUM(f.refund_amount) AS total_refund
FROM stores s
INNER JOIN returns r
ON s.store_id = r.store_id
INNER JOIN refunds f
ON r.return_id = f.return_id
GROUP BY s.store_id, s.store_name
ORDER BY total_refund DESC
LIMIT 1;


-- Query 4: Employees and their managers

SELECT e.employee_id,
       e.employee_name AS employee,
       m.employee_name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;


-- Query 5: Return details with product, customer and store names

SELECT r.return_id, p.product_name,
       c.customer_name, s.store_name,
       r.quantity, r.return_date
FROM returns r
INNER JOIN products p
ON r.product_id = p.product_id
LEFT JOIN customers c
ON r.customer_id = c.customer_id
INNER JOIN stores s
ON r.store_id = s.store_id;


-- Query 6: Total refund amount for each store

SELECT s.store_id, s.store_name,
       COALESCE(SUM(f.refund_amount), 0) AS total_refund
FROM stores s
LEFT JOIN returns r
ON s.store_id = r.store_id
LEFT JOIN refunds f
ON r.return_id = f.return_id
GROUP BY s.store_id, s.store_name;


-- Query 7: Products that have never been returned

SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN returns r
ON p.product_id = r.product_id
WHERE r.return_id IS NULL;


-- Query 8: Returns without customer feedback

SELECT r.return_id, r.return_date,
       r.return_reason
FROM returns r
LEFT JOIN returns_feedback f
ON r.return_id = f.return_id
WHERE f.feedback_id IS NULL;


-- Query 9: Refund details with return information

SELECT f.refund_id, f.refund_amount,
       f.refund_date, r.return_id,
       r.return_reason
FROM refunds f
INNER JOIN returns r
ON f.return_id = r.return_id;


-- Query 10: Total refund received by each customer

SELECT c.customer_id, c.customer_name,
       COALESCE(SUM(f.refund_amount), 0) AS total_refund
FROM customers c
LEFT JOIN returns r
ON c.customer_id = r.customer_id
LEFT JOIN refunds f
ON r.return_id = f.return_id
GROUP BY c.customer_id, c.customer_name;


-- Task 2: IN and NOT IN subqueries

-- Query 1: Customers who have made returns using IN

SELECT customer_id, customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM returns
    WHERE customer_id IS NOT NULL
);


-- Query 2: Demonstrating the NULL problem with NOT IN

SELECT customer_id, customer_name
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM returns
);


-- Query 3: Corrected query using NOT EXISTS

SELECT c.customer_id, c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT r.return_id
    FROM returns r
    WHERE r.customer_id = c.customer_id
);


-- Task 3: ANY and ALL subqueries

-- Query 1: Stores whose refunds are greater than at least one other store in the same region

SELECT s.store_id, s.store_name, s.region,
       COALESCE(SUM(f.refund_amount), 0) AS total_refund
FROM stores s
LEFT JOIN returns r
ON s.store_id = r.store_id
LEFT JOIN refunds f
ON r.return_id = f.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING COALESCE(SUM(f.refund_amount), 0) > ANY (
    SELECT SUM(f2.refund_amount)
    FROM stores s2
    INNER JOIN returns r2
    ON s2.store_id = r2.store_id
    INNER JOIN refunds f2
    ON r2.return_id = f2.return_id
    WHERE s2.region = s.region
    AND s2.store_id <> s.store_id
    GROUP BY s2.store_id
);


-- Query 2: Stores whose refunds are greater than every other store in the same region

SELECT s.store_id, s.store_name, s.region,
       COALESCE(SUM(f.refund_amount), 0) AS total_refund
FROM stores s
LEFT JOIN returns r
ON s.store_id = r.store_id
LEFT JOIN refunds f
ON r.return_id = f.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING COALESCE(SUM(f.refund_amount), 0) > ALL (
    SELECT SUM(f2.refund_amount)
    FROM stores s2
    INNER JOIN returns r2
    ON s2.store_id = r2.store_id
    INNER JOIN refunds f2
    ON r2.return_id = f2.return_id
    WHERE s2.region = s.region
    AND s2.store_id <> s.store_id
    GROUP BY s2.store_id
);


-- Task 4: Nested subqueries

-- Query 1: Customers whose total refunds are above the average customer refund

SELECT c.customer_id, c.customer_name,
       SUM(f.refund_amount) AS total_refund
FROM customers c
INNER JOIN returns r
ON c.customer_id = r.customer_id
INNER JOIN refunds f
ON r.return_id = f.return_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(f.refund_amount) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(f2.refund_amount) AS customer_total
        FROM returns r2
        INNER JOIN refunds f2
        ON r2.return_id = f2.return_id
        WHERE r2.customer_id IS NOT NULL
        GROUP BY r2.customer_id
    ) AS customer_refunds
);


-- Query 2: Stores whose total refunds are above the average store refund

SELECT s.store_id, s.store_name,
       SUM(f.refund_amount) AS total_refund
FROM stores s
INNER JOIN returns r
ON s.store_id = r.store_id
INNER JOIN refunds f
ON r.return_id = f.return_id
GROUP BY s.store_id, s.store_name
HAVING SUM(f.refund_amount) > (
    SELECT AVG(store_total)
    FROM (
        SELECT SUM(f2.refund_amount) AS store_total
        FROM returns r2
        INNER JOIN refunds f2
        ON r2.return_id = f2.return_id
        GROUP BY r2.store_id
    ) AS store_refunds
);
