CREATE DATABASE IF NOT EXISTS BankBranchDB;
USE BankBranchDB;

-- 1. Customer table
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15)
);

-- 2. Branch table
CREATE TABLE Branch (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_code VARCHAR(20) NOT NULL UNIQUE,
    branch_name VARCHAR(100) NOT NULL,
    branch_address VARCHAR(255) NOT NULL
);

-- 3. Relationship Manager table
CREATE TABLE RelationshipManager (
    manager_id INT AUTO_INCREMENT PRIMARY KEY,
    manager_name VARCHAR(100) NOT NULL,
    branch_id INT NOT NULL,
    FOREIGN KEY (branch_id)
        REFERENCES Branch(branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 4. Account table
CREATE TABLE Account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(30) NOT NULL UNIQUE,
    account_type VARCHAR(20) NOT NULL,
    branch_id INT NOT NULL,
    manager_id INT NOT NULL,
    balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    opened_date DATE NOT NULL,

    CHECK (account_type IN ('Savings', 'Current')),
    CHECK (account_type <> 'Savings' OR balance >= 0),

    FOREIGN KEY (branch_id)
        REFERENCES Branch(branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    FOREIGN KEY (manager_id)
        REFERENCES RelationshipManager(manager_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 5. AccountHolder table
-- Supports multiple customers for a joint account
CREATE TABLE AccountHolder (
    account_id INT NOT NULL,
    customer_id INT NOT NULL,
    holder_role VARCHAR(20) DEFAULT 'Primary',

    PRIMARY KEY (account_id, customer_id),

    FOREIGN KEY (account_id)
        REFERENCES Account(account_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 6. BankTransaction table
CREATE TABLE BankTransaction (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    transaction_reference VARCHAR(30) NOT NULL,
    transaction_date DATETIME NOT NULL,
    transaction_description VARCHAR(255) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,

    UNIQUE (account_id, transaction_reference),

    FOREIGN KEY (account_id)
        REFERENCES Account(account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);