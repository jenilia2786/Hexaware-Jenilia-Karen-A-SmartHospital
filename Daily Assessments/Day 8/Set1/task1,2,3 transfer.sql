CREATE DATABASE IF NOT EXISTS bank_db;
USE bank_db;

-- Table creation
CREATE TABLE IF NOT EXISTS accounts (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(50),
    balance DECIMAL(10,2),
    status VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS bank_transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT,
    transaction_type VARCHAR(20),
    amount DECIMAL(10,2),
    balance_after DECIMAL(10,2),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Sample records
INSERT IGNORE INTO accounts VALUES
(101, 'Arun', 10000.00, 'ACTIVE'),
(102, 'Priya', 5000.00, 'ACTIVE'),
(103, 'Kumar', 3000.00, 'INACTIVE');


-- Task 1: Funds transfer with transaction

DELIMITER //

CREATE PROCEDURE transfer_funds(
    IN p_from INT,
    IN p_to INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_to_status VARCHAR(20);
    DECLARE v_to_balance DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT balance, status
    INTO v_balance, v_status
    FROM accounts
    WHERE account_id = p_from
    FOR UPDATE;

    SELECT balance, status
    INTO v_to_balance, v_to_status
    FROM accounts
    WHERE account_id = p_to
    FOR UPDATE;

    IF v_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account is inactive';
    END IF;

    IF v_balance < p_amount OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient balance or invalid amount';
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to;

    INSERT INTO bank_transactions
    (account_id, transaction_type, amount, balance_after)
    SELECT account_id, 'DEBIT', p_amount, balance
    FROM accounts
    WHERE account_id = p_from;

    INSERT INTO bank_transactions
    (account_id, transaction_type, amount, balance_after)
    SELECT account_id, 'CREDIT', p_amount, balance
    FROM accounts
    WHERE account_id = p_to;

    COMMIT;
END //

DELIMITER ;

CALL transfer_funds(101, 102, 1000.00);

SELECT * FROM accounts;

-- Task 2: Demonstrating rollback after debit

DELIMITER //

CREATE PROCEDURE rollback_demo()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Transaction rolled back successfully' AS result;
    END;

    START TRANSACTION;

    UPDATE accounts
    SET balance = balance - 500
    WHERE account_id = 101;

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deliberate failure after debit';

    COMMIT;
END //

DELIMITER ;

CALL rollback_demo();

SELECT * FROM accounts WHERE account_id = 101;

-- Check balance before rollback
SELECT * FROM accounts WHERE account_id = 101;

-- This call intentionally produces an error
CALL rollback_demo();

-- Check balance after rollback
SELECT * FROM accounts WHERE account_id = 101;


-- Task 3: Using SAVEPOINT for fee posting

DELIMITER //

CREATE PROCEDURE transfer_with_savepoint()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE accounts
    SET balance = balance - 1000
    WHERE account_id = 101;

    UPDATE accounts
    SET balance = balance + 1000
    WHERE account_id = 102;

    INSERT INTO bank_transactions
    (account_id, transaction_type, amount, balance_after)
    SELECT account_id, 'DEBIT', 1000, balance
    FROM accounts
    WHERE account_id = 101;

    INSERT INTO bank_transactions
    (account_id, transaction_type, amount, balance_after)
    SELECT account_id, 'CREDIT', 1000, balance
    FROM accounts
    WHERE account_id = 102;

    SAVEPOINT fee_step;

    UPDATE accounts
    SET balance = balance - 100
    WHERE account_id = 101;

    INSERT INTO bank_transactions
    (account_id, transaction_type, amount, balance_after)
    SELECT account_id, 'FEE', 100, balance
    FROM accounts
    WHERE account_id = 101;

    ROLLBACK TO SAVEPOINT fee_step;

    COMMIT;
END //

DELIMITER ;

CALL transfer_with_savepoint();

SELECT * FROM accounts;

SELECT * FROM bank_transactions;

SELECT * FROM accounts
WHERE account_id = 101;