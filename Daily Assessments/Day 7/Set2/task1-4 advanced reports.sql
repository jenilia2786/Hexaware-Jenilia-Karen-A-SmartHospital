CREATE DATABASE IF NOT EXISTS bank_loan_db;
USE bank_loan_db;

-- Table creation

CREATE TABLE IF NOT EXISTS branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    region VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    phone VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    branch_id INT,
    loan_amount DECIMAL(12,2),
    interest_rate DECIMAL(5,2),
    loan_date DATE,
    overdue_installments INT
);

CREATE TABLE IF NOT EXISTS repayments (
    repayment_id INT PRIMARY KEY,
    loan_id INT,
    repayment_amount DECIMAL(12,2),
    repayment_date DATE
);

CREATE TABLE IF NOT EXISTS loan_guarantors (
    loan_id INT,
    guarantor_id INT,
    PRIMARY KEY (loan_id, guarantor_id)
);


-- Task 1: Business questions using joins

-- Query 1: Loans overdue by more than three instalments

SELECT l.loan_id, c.customer_name, b.branch_name,
       l.overdue_installments
FROM loans l
INNER JOIN customers c
ON l.customer_id = c.customer_id
INNER JOIN branches b
ON l.branch_id = b.branch_id
WHERE l.overdue_installments > 3;


-- Query 2: Customers having loans in more than one branch

SELECT c.customer_id, c.customer_name,
       COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;


-- Query 3: Guarantors who are also borrowers

SELECT DISTINCT g.guarantor_id,
       c.customer_name AS guarantor_name
FROM loan_guarantors g
INNER JOIN loans l
ON g.guarantor_id = l.customer_id
INNER JOIN customers c
ON g.guarantor_id = c.customer_id;


-- Query 4: Branches with no loans

SELECT b.branch_id, b.branch_name
FROM branches b
LEFT JOIN loans l
ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;


-- Query 5: Loan details with customer and branch names

SELECT l.loan_id, c.customer_name,
       b.branch_name, l.loan_amount, l.interest_rate
FROM loans l
INNER JOIN customers c
ON l.customer_id = c.customer_id
INNER JOIN branches b
ON l.branch_id = b.branch_id;


-- Query 6: Total loan amount in each branch

SELECT b.branch_id, b.branch_name,
       SUM(l.loan_amount) AS total_loan_amount
FROM branches b
LEFT JOIN loans l
ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name;


-- Query 7: Customers who do not have any loans

SELECT c.customer_id, c.customer_name
FROM customers c
LEFT JOIN loans l
ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;


-- Query 8: Total repayment amount for each loan

SELECT l.loan_id, c.customer_name,
       COALESCE(SUM(r.repayment_amount), 0) AS total_repaid
FROM loans l
INNER JOIN customers c
ON l.customer_id = c.customer_id
LEFT JOIN repayments r
ON l.loan_id = r.loan_id
GROUP BY l.loan_id, c.customer_name;


-- Query 9: Loans without any repayment records

SELECT l.loan_id, l.customer_id, l.loan_amount
FROM loans l
LEFT JOIN repayments r
ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;


-- Query 10: Branch-wise loan count and average interest rate

SELECT b.branch_id, b.branch_name,
       COUNT(l.loan_id) AS total_loans,
       AVG(l.interest_rate) AS average_interest_rate
FROM branches b
LEFT JOIN loans l
ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name;


-- Task 2: Correlated and uncorrelated subqueries

-- Query 1: Correlated subquery
-- Customers whose branch-wise loan exposure is above the branch average

SELECT c.customer_id, c.customer_name,
       l.branch_id, SUM(l.loan_amount) AS total_exposure
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name, l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(branch_customer.total_exposure)
    FROM (
        SELECT customer_id, branch_id,
               SUM(loan_amount) AS total_exposure
        FROM loans
        GROUP BY customer_id, branch_id
    ) AS branch_customer
    WHERE branch_customer.branch_id = l.branch_id
);


-- Query 2: Uncorrelated subquery
-- Customers whose total loan exposure is above the average loan amount

SELECT c.customer_id, c.customer_name,
       SUM(l.loan_amount) AS total_exposure
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(l.loan_amount) > (
    SELECT AVG(loan_amount)
    FROM loans
);


-- Task 3: EXISTS and NOT EXISTS

-- Customers who have a loan but no repayment in the last 60 days

SELECT c.customer_id, c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT l.loan_id
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT r.repayment_id
    FROM loans l
    INNER JOIN repayments r
    ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
    AND r.repayment_date >= CURDATE() - INTERVAL 60 DAY
);


-- Task 4: Nested subquery
-- Branches whose highest loan is greater than the bank-wide average of branch maximums

SELECT b.branch_id, b.branch_name,
       MAX(l.loan_amount) AS highest_loan
FROM branches b
INNER JOIN loans l
ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.loan_amount) > (
    SELECT AVG(branch_maximum)
    FROM (
        SELECT MAX(loan_amount) AS branch_maximum
        FROM loans
        GROUP BY branch_id
    ) AS branch_values
);
