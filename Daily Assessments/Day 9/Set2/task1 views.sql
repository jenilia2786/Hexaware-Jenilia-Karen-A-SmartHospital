CREATE DATABASE InsuranceDB;
GO

USE InsuranceDB;
GO

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15)
);

CREATE TABLE Policies (
    PolicyID INT PRIMARY KEY,
    CustomerID INT,
    PolicyType VARCHAR(50),
    PremiumAmount DECIMAL(10,2),
    StartDate DATE,
    ExpiryDate DATE,
    PolicyStatus VARCHAR(20),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Claims (
    ClaimID INT PRIMARY KEY,
    PolicyID INT,
    ClaimAmount DECIMAL(10,2),
    ClaimStatus VARCHAR(30),
    FOREIGN KEY (PolicyID) REFERENCES Policies(PolicyID)
);

CREATE TABLE PolicyAudit (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT,
    ActionTaken VARCHAR(100),
    ActionDate DATETIME DEFAULT GETDATE()
);

INSERT INTO Customers VALUES
(1, 'Arun', 'arun@gmail.com', '9876543210'),
(2, 'Priya', 'priya@gmail.com', '9876543211'),
(3, 'Kavin', 'kavin@gmail.com', '9876543212'),
(4, 'Divya', 'divya@gmail.com', '9876543213');

INSERT INTO Policies VALUES
(101, 1, 'Health', 15000, '2026-01-01', '2027-01-05', 'Active'),
(102, 2, 'Life', 25000, '2026-02-01', '2027-01-15', 'Active'),
(103, 3, 'Vehicle', 8000, '2026-03-01', '2027-03-20', 'Active'),
(104, 4, 'Health', 18000, '2026-04-01', '2026-12-28', 'Active'),
(105, 1, 'Life', 30000, '2026-01-01', '2026-12-20', 'Lapsed');

INSERT INTO Claims VALUES
(1, 101, 5000, 'Approved'),
(2, 102, 3000, 'Pending'),
(3, 103, 2000, 'Rejected');

GO

CREATE VIEW vw_policy_due
AS
SELECT
    p.PolicyID,
    c.CustomerID,
    c.CustomerName,
    c.Email,
    c.Phone,
    p.PolicyType,
    p.PremiumAmount,
    p.StartDate,
    p.ExpiryDate,
    p.PolicyStatus
FROM Policies p
INNER JOIN Customers c
    ON p.CustomerID = c.CustomerID
WHERE p.ExpiryDate BETWEEN CAST(GETDATE() AS DATE)
    AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
    AND p.PolicyStatus = 'Active';
GO

SELECT * FROM vw_policy_due;
GO
