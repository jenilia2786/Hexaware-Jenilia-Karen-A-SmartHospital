CREATE DATABASE IF NOT EXISTS InsuranceDB;
USE InsuranceDB;

-- Table Creation

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    date_of_birth DATE
);

CREATE TABLE IF NOT EXISTS policies (
    policy_id INT PRIMARY KEY,
    policy_number VARCHAR(30) NOT NULL,
    customer_id INT,
    product_name VARCHAR(100),
    agent_name VARCHAR(100),
    start_date DATE,
    end_date DATE,
    status VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE IF NOT EXISTS premiums (
    premium_id INT PRIMARY KEY,
    policy_id INT,
    premium_amount DECIMAL(12,2),
    payment_status VARCHAR(30),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE IF NOT EXISTS claims (
    claim_id INT PRIMARY KEY,
    policy_id INT,
    claim_amount DECIMAL(12,2),
    claim_status VARCHAR(30),
    claim_date DATE,
    settlement_date DATE,
    damage_category VARCHAR(100),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

-- Task 1: Eight SQL Reporting Queries

-- Query 1: Policies Expiring in the Next 30 Days

SELECT
    policy_id,
    policy_number,
    customer_id,
    product_name,
    end_date
FROM policies
WHERE end_date BETWEEN CURDATE()
AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
ORDER BY end_date;

-- Query 2: Premium Collected per Product

SELECT
    p.product_name,
    SUM(pr.premium_amount) AS total_premium_collected
FROM policies p
JOIN premiums pr
    ON p.policy_id = pr.policy_id
WHERE pr.payment_status = 'Paid'
GROUP BY p.product_name
ORDER BY total_premium_collected DESC;

-- Query 3: Customers with More Than One Active Policy

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(p.policy_id) AS active_policy_count
FROM customers c
JOIN policies p
    ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;

-- Query 4: Claim Ratio per Product

SELECT
    p.product_name,
    COALESCE(SUM(pr.total_premium), 0) AS total_premium,
    COALESCE(SUM(cl.total_claims), 0) AS total_claims,
    ROUND(
        COALESCE(SUM(cl.total_claims), 0) * 100 /
        NULLIF(COALESCE(SUM(pr.total_premium), 0), 0),
        2
    ) AS claim_ratio_percentage
FROM policies p
LEFT JOIN (
    SELECT
        policy_id,
        SUM(premium_amount) AS total_premium
    FROM premiums
    WHERE payment_status = 'Paid'
    GROUP BY policy_id
) pr
    ON p.policy_id = pr.policy_id
LEFT JOIN (
    SELECT
        policy_id,
        SUM(claim_amount) AS total_claims
    FROM claims
    GROUP BY policy_id
) cl
    ON p.policy_id = cl.policy_id
GROUP BY p.product_name
ORDER BY claim_ratio_percentage DESC;

-- Query 5: Policies Without Claims

SELECT
    p.policy_id,
    p.policy_number,
    p.customer_id,
    p.product_name
FROM policies p
LEFT JOIN claims c
    ON p.policy_id = c.policy_id
WHERE c.claim_id IS NULL;

-- Query 6: Average Premium by Age Band

SELECT
    CASE
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) < 30
            THEN 'Below 30'
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) BETWEEN 30 AND 45
            THEN '30-45'
        WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) BETWEEN 46 AND 60
            THEN '46-60'
        ELSE 'Above 60'
    END AS age_band,
    ROUND(AVG(pr.premium_amount), 2) AS average_premium
FROM customers c
JOIN policies p
    ON c.customer_id = p.customer_id
JOIN premiums pr
    ON p.policy_id = pr.policy_id
WHERE pr.payment_status = 'Paid'
GROUP BY age_band
ORDER BY age_band;

-- Query 7: Monthly New Policies

SELECT
    DATE_FORMAT(start_date, '%Y-%m') AS policy_month,
    COUNT(policy_id) AS new_policy_count
FROM policies
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY policy_month;

-- Query 8: Top 5 Agents by Premium

SELECT
    p.agent_name,
    SUM(pr.premium_amount) AS total_premium
FROM policies p
JOIN premiums pr
    ON p.policy_id = pr.policy_id
WHERE pr.payment_status = 'Paid'
GROUP BY p.agent_name
ORDER BY total_premium DESC
LIMIT 5;

-- Task 2: Date, String and CASE Functions

SELECT
    policy_id,
    CONCAT(
        LEFT(policy_number, 3),
        REPEAT('*', GREATEST(CHAR_LENGTH(policy_number) - 5, 0)),
        RIGHT(policy_number, 2)
    ) AS masked_policy_number,
    UPPER(product_name) AS product_name,
    end_date,
    DATEDIFF(end_date, CURDATE()) AS days_until_expiry,
    CASE
        WHEN end_date < CURDATE() THEN 'Expired'
        WHEN end_date <= DATE_ADD(CURDATE(), INTERVAL 15 DAY)
            THEN 'Due Soon'
        WHEN end_date <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)
            THEN 'Due Within 30 Days'
        ELSE 'Active'
    END AS due_date_status
FROM policies
ORDER BY end_date;

-- Task 3: WHERE and HAVING

-- WHERE filters individual rows before grouping.
-- HAVING filters grouped results after GROUP BY.

SELECT
    p.product_name,
    SUM(pr.premium_amount) AS total_paid_premium
FROM policies p
JOIN premiums pr
    ON p.policy_id = pr.policy_id
WHERE pr.payment_status = 'Paid'
GROUP BY p.product_name
HAVING SUM(pr.premium_amount) > 100000
ORDER BY total_paid_premium DESC;