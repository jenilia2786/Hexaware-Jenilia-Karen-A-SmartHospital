CREATE DATABASE RetailOrderDB;
GO

USE RetailOrderDB;
GO

-- Task 1: Create sample tables

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Email VARCHAR(100)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    SellingPrice DECIMAL(10,2),
    CostPrice DECIMAL(10,2),
    Supplier VARCHAR(100),
    StockQuantity INT,
    ReorderLevel INT
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    OrderStatus VARCHAR(30),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderLines (
    OrderLineID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- Insert sample records

INSERT INTO Customers VALUES
(1, 'Arun', 'arun@gmail.com'),
(2, 'Priya', 'priya@gmail.com'),
(3, 'Kavin', 'kavin@gmail.com');

INSERT INTO Products VALUES
(101, 'Laptop', 55000, 42000, 'Tech Supplier', 5, 10),
(102, 'Mouse', 500, 250, 'ABC Suppliers', 25, 10),
(103, 'Keyboard', 1200, 700, 'XYZ Suppliers', 4, 8),
(104, 'Monitor', 15000, 11000, 'Tech Supplier', 15, 5);

INSERT INTO Orders VALUES
(1001, 1, '2026-12-20', 'Pending'),
(1002, 2, '2026-12-21', 'Completed'),
(1003, 3, '2026-12-22', 'Pending');

INSERT INTO OrderLines VALUES
(1, 1001, 101, 1),
(2, 1001, 102, 2),
(3, 1002, 103, 1),
(4, 1003, 104, 1);
GO

-- Task 1: Create vw_order_summary

CREATE VIEW vw_order_summary
AS
SELECT
    o.OrderID,
    c.CustomerName,
    o.OrderDate,
    o.OrderStatus,
    p.ProductName,
    ol.Quantity,
    p.SellingPrice,
    ol.Quantity * p.SellingPrice AS TotalAmount
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN OrderLines ol ON o.OrderID = ol.OrderID
JOIN Products p ON ol.ProductID = p.ProductID;
GO

-- Task 1: Create vw_low_stock

CREATE VIEW vw_low_stock
AS
SELECT
    ProductID,
    ProductName,
    SellingPrice,
    StockQuantity,
    ReorderLevel
FROM Products
WHERE StockQuantity <= ReorderLevel
WITH CHECK OPTION;
GO

-- Display both views

SELECT * FROM vw_order_summary;

SELECT * FROM vw_low_stock;
GO

-- Demonstrate updatable view

UPDATE vw_low_stock
SET StockQuantity = 6
WHERE ProductID = 103;

SELECT * FROM vw_low_stock;
GO

-- This update is rejected by WITH CHECK OPTION
-- UPDATE vw_low_stock
-- SET StockQuantity = 20
-- WHERE ProductID = 103;
