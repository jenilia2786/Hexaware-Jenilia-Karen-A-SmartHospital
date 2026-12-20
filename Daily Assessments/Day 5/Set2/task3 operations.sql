USE BankBranchDB;

-- Create a test table
CREATE TABLE IF NOT EXISTS DDL_Test (
    id INT AUTO_INCREMENT PRIMARY KEY,
    test_name VARCHAR(50)
);

-- Clear previous test data
DELETE FROM DDL_Test
WHERE id > 0;

-- Insert sample records
INSERT INTO DDL_Test (test_name)
VALUES ('Record A'), ('Record B'), ('Record C');

SELECT * FROM DDL_Test;

-- 1. DELETE
DELETE FROM DDL_Test
WHERE id = 2;

SELECT * FROM DDL_Test;

-- Insert another record to check identity value
INSERT INTO DDL_Test (test_name)
VALUES ('Record D');

SELECT * FROM DDL_Test;

-- Demonstrate DELETE rollback
START TRANSACTION;

DELETE FROM DDL_Test;

SELECT * FROM DDL_Test;

ROLLBACK;

SELECT * FROM DDL_Test;

-- 2. TRUNCATE
TRUNCATE TABLE DDL_Test;

SELECT * FROM DDL_Test;

-- Insert again to check identity reset
INSERT INTO DDL_Test (test_name)
VALUES ('After Truncate');

SELECT * FROM DDL_Test;

-- TRUNCATE cannot be rolled back in MySQL
START TRANSACTION;

TRUNCATE TABLE DDL_Test;

ROLLBACK;

SELECT * FROM DDL_Test;

-- 3. DROP
DROP TABLE DDL_Test;

-- Confirm table has been removed
SHOW TABLES;

-- Recreate table to demonstrate DROP resets its identity
CREATE TABLE DDL_Test (
    id INT AUTO_INCREMENT PRIMARY KEY,
    test_name VARCHAR(50)
);

INSERT INTO DDL_Test (test_name)
VALUES ('After Drop');	

SELECT * FROM DDL_Test;