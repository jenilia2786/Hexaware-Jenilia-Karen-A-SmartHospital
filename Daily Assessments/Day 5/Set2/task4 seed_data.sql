USE BankBranchDB;

-- 1. INSERT 10 CUSTOMERS

INSERT INTO Customer
(customer_name, address, email, phone)
VALUES
('Arun Kumar', 'Chennai', 'arun@gmail.com', '9876500001'),
('Priya Sharma', 'Trichy', 'priya@gmail.com', '9876500002'),
('Rahul Das', 'Coimbatore', 'rahul@gmail.com', '9876500003'),
('Divya Raj', 'Madurai', 'divya@gmail.com', '9876500004'),
('Kiran Kumar', 'Salem', 'kiran@gmail.com', '9876500005'),
('Sneha Roy', 'Chennai', 'sneha@gmail.com', '9876500006'),
('Vijay Anand', 'Trichy', 'vijay@gmail.com', '9876500007'),
('Anu Priya', 'Erode', 'anu@gmail.com', '9876500008'),
('Ravi Shankar', 'Thanjavur', 'ravi@gmail.com', '9876500009'),
('Meena Devi', 'Karur', 'meena@gmail.com', '9876500010');

-- 2. INSERT 3 BRANCHES

INSERT INTO Branch
(branch_code, branch_name, branch_address)
VALUES
('BR001', 'Chennai Main', 'Anna Salai, Chennai'),
('BR002', 'Trichy Branch', 'Cantonment, Trichy'),
('BR003', 'Coimbatore Branch', 'RS Puram, Coimbatore');

-- 3. INSERT 3 RELATIONSHIP MANAGERS

INSERT INTO RelationshipManager
(manager_name, branch_id)
VALUES
('Suresh', 1),
('Kavitha', 2),
('Manoj', 3);

-- 4. INSERT 10 ACCOUNTS

INSERT INTO Account
(account_number, account_type, branch_id, manager_id, balance, opened_date)
VALUES
('ACC1001', 'Savings', 1, 1, 50000, '2026-10-05'),
('ACC1002', 'Current', 1, 1, 75000, '2026-10-10'),
('ACC1003', 'Savings', 2, 2, 30000, '2026-10-15'),
('ACC1004', 'Savings', 2, 2, 90000, '2026-11-01'),
('ACC1005', 'Current', 3, 3, 120000, '2026-11-05'),
('ACC1006', 'Savings', 3, 3, 45000, '2026-11-12'),
('ACC1007', 'Savings', 1, 1, 65000, '2026-11-20'),
('ACC1008', 'Current', 2, 2, 150000, '2026-12-01'),
('ACC1009', 'Savings', 3, 3, 25000, '2026-12-05'),
('ACC1010', 'Savings', 1, 1, 40000, '2026-12-10');

-- 5. INSERT ACCOUNT HOLDERS

INSERT INTO AccountHolder
(account_id, customer_id, holder_role)
VALUES
(1, 1, 'Primary'),
(2, 2, 'Primary'),
(3, 3, 'Primary'),
(4, 4, 'Primary'),
(5, 5, 'Primary'),
(6, 6, 'Primary'),
(7, 7, 'Primary'),
(8, 8, 'Primary'),
(9, 9, 'Primary'),
(10, 10, 'Primary'),
(1, 2, 'Joint');

-- 6. INSERT BANK TRANSACTIONS

INSERT INTO BankTransaction
(account_id, transaction_reference, transaction_date,
 transaction_description, amount)
VALUES
(1, 'TXN001', '2026-10-06 10:30:00', 'ATM Withdrawal', -2000),
(2, 'TXN002', '2026-10-11 11:00:00', 'Salary Credit', 50000),
(3, 'TXN003', '2026-10-16 12:15:00', 'Online Payment', -1500),
(4, 'TXN004', '2026-11-02 09:45:00', 'Cash Deposit', 10000),
(5, 'TXN005', '2026-11-06 14:20:00', 'Business Payment', -5000),
(6, 'TXN006', '2026-11-13 16:00:00', 'Interest Credit', 500),
(7, 'TXN007', '2026-11-21 10:10:00', 'UPI Payment', -1200),
(8, 'TXN008', '2026-12-02 13:30:00', 'Fund Transfer', -3000),
(9, 'TXN009', '2026-12-06 15:00:00', 'Cash Deposit', 8000),
(10, 'TXN010', '2026-12-11 09:00:00', 'Online Shopping', -2500);


-- =========================================
-- 7. DISPLAY INSERTED RECORDS
-- =========================================

SELECT * FROM Customer;
SELECT * FROM Branch;
SELECT * FROM RelationshipManager;
SELECT * FROM Account;
SELECT * FROM AccountHolder;
SELECT * FROM BankTransaction;

-- 8. UPDATE CUSTOMER PHONE NUMBER

-- Before update
SELECT *
FROM Customer
WHERE customer_id = 1;

-- Update phone number
UPDATE Customer
SET phone = '9999900001'
WHERE customer_id = 1;

-- After update
SELECT *
FROM Customer
WHERE customer_id = 1;

-- 9. DELETE ACCOUNT 10

-- Before deletion: check account
SELECT *
FROM Account
WHERE account_id = 10;

-- Check related transactions
SELECT *
FROM BankTransaction
WHERE account_id = 10;

-- First delete the child transaction
DELETE FROM BankTransaction
WHERE account_id = 10;

-- Then delete the account
DELETE FROM Account
WHERE account_id = 10;

-- After deletion: verify
SELECT *
FROM Account
WHERE account_id = 10;

SELECT *
FROM BankTransaction
WHERE account_id = 10;

-- 10. RETRIEVE ACCOUNTS USING AND
-- Accounts opened in the last 3 months
-- with balance above 40000

SELECT *
FROM Account
WHERE opened_date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
AND opened_date <= CURDATE()
AND balance > 40000;

-- 11. RETRIEVE ACCOUNTS USING OR

SELECT *
FROM Account
WHERE account_type = 'Savings'
OR balance > 100000;

-- 12. RETRIEVE ACCOUNTS USING IN

SELECT *
FROM Account
WHERE branch_id IN (1, 2);

-- 13. RETRIEVE ACCOUNTS USING BETWEEN

SELECT *
FROM Account
WHERE balance BETWEEN 40000 AND 100000;
