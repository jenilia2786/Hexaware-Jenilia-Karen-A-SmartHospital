CREATE DATABASE IF NOT EXISTS TelecomDB;
USE TelecomDB;

-- Table Creation

CREATE TABLE IF NOT EXISTS plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(100) NOT NULL,
    data_limit_mb DECIMAL(12,2)
);

CREATE TABLE IF NOT EXISTS subscribers (
    subscriber_id INT PRIMARY KEY,
    subscriber_name VARCHAR(100) NOT NULL,
    plan_id INT,
    circle VARCHAR(100),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE IF NOT EXISTS call_records (
    call_id INT PRIMARY KEY,
    subscriber_id INT,
    usage_date DATETIME,
    call_minutes DECIMAL(10,2),
    data_used_mb DECIMAL(12,2),
    session_length_minutes DECIMAL(10,2),
    cell_tower VARCHAR(100),
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

CREATE TABLE IF NOT EXISTS invoices (
    invoice_id INT PRIMARY KEY,
    subscriber_id INT,
    invoice_date DATE,
    due_date DATE,
    amount DECIMAL(12,2),
    payment_status VARCHAR(30),
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

-- Task 1: Eight SQL Reporting Queries

-- Query 1: Total Call Minutes per Plan

SELECT
    p.plan_id,
    p.plan_name,
    SUM(cr.call_minutes) AS total_call_minutes
FROM plans p
JOIN subscribers s
    ON p.plan_id = s.plan_id
JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_call_minutes DESC;

-- Query 2: Subscribers Exceeding Data Limit

SELECT
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    DATE_FORMAT(cr.usage_date, '%Y-%m') AS usage_month,
    p.data_limit_mb,
    SUM(cr.data_used_mb) AS total_data_used_mb
FROM subscribers s
JOIN plans p
    ON s.plan_id = p.plan_id
JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    DATE_FORMAT(cr.usage_date, '%Y-%m'),
    p.data_limit_mb
HAVING SUM(cr.data_used_mb) > p.data_limit_mb
ORDER BY total_data_used_mb DESC;

-- Query 3: Month-wise Revenue

SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS revenue_month,
    SUM(amount) AS monthly_revenue
FROM invoices
WHERE payment_status = 'Paid'
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY revenue_month;

-- Query 4: Invoices Overdue by More Than 15 Days

SELECT
    invoice_id,
    subscriber_id,
    invoice_date,
    due_date,
    amount,
    DATEDIFF(CURDATE(), due_date) AS overdue_days
FROM invoices
WHERE payment_status <> 'Paid'
AND due_date < DATE_SUB(CURDATE(), INTERVAL 15 DAY)
ORDER BY overdue_days DESC;

-- Query 5: Subscribers with No Usage

SELECT
    s.subscriber_id,
    s.subscriber_name,
    s.circle
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
WHERE cr.call_id IS NULL;

-- Query 6: ARPU by Circle

SELECT
    s.circle,
    SUM(COALESCE(inv.total_revenue, 0)) AS total_revenue,
    COUNT(DISTINCT s.subscriber_id) AS total_subscribers,
    ROUND(
        SUM(COALESCE(inv.total_revenue, 0)) /
        NULLIF(COUNT(DISTINCT s.subscriber_id), 0),
        2
    ) AS arpu
FROM subscribers s
LEFT JOIN (
    SELECT
        subscriber_id,
        SUM(amount) AS total_revenue
    FROM invoices
    WHERE payment_status = 'Paid'
    GROUP BY subscriber_id
) inv
    ON s.subscriber_id = inv.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- Query 7: Plan Popularity

SELECT
    p.plan_id,
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s
    ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC;

-- Query 8: Top 10 Data Consumers

SELECT
    s.subscriber_id,
    s.subscriber_name,
    SUM(cr.data_used_mb) AS total_data_used_mb
FROM subscribers s
JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_used_mb DESC
LIMIT 10;

-- Task 2: String and Date Functions

SELECT
    invoice_id,
    CONCAT('INV-', LPAD(invoice_id, 6, '0')) AS formatted_invoice_number,
    subscriber_id,
    invoice_date,
    due_date,
    amount,
    DATEDIFF(CURDATE(), due_date) AS days_from_due_date,
    CASE
        WHEN payment_status = 'Paid' THEN 'Paid'
        WHEN due_date < CURDATE()
            AND DATEDIFF(CURDATE(), due_date) > 15
            THEN 'Overdue by More Than 15 Days'
        WHEN due_date < CURDATE() THEN 'Overdue'
        WHEN due_date = CURDATE() THEN 'Due Today'
        ELSE 'Not Yet Due'
    END AS due_date_status
FROM invoices
ORDER BY invoice_date DESC;

-- Task 3: NULL Behaviour in SUM() and AVG()

SELECT
    s.circle,
    COUNT(*) AS total_subscribers,
    COUNT(cr.data_used_mb) AS subscribers_with_usage_records,
    SUM(cr.data_used_mb) AS total_data_used_mb,
    AVG(cr.data_used_mb) AS average_data_used_mb
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY s.circle
ORDER BY s.circle;

-- Task 3: NULL Behaviour in SUM() and AVG()

-- SELECT
--     s.circle,
--     COUNT(DISTINCT s.subscriber_id) AS total_subscribers,
--     COUNT(cr.data_used_mb) AS total_usage_records,
--     SUM(cr.data_used_mb) AS total_data_used_mb,
--     AVG(cr.data_used_mb) AS average_data_used_mb
-- FROM subscribers s
-- LEFT JOIN call_records cr
--     ON s.subscriber_id = cr.subscriber_id
-- GROUP BY s.circle
-- ORDER BY s.circle;