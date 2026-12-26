IF DB_ID('TelecomDB') IS NULL
    CREATE DATABASE TelecomDB;
GO

USE TelecomDB;
GO

CREATE TABLE Plans (
    PlanID INT PRIMARY KEY,
    PlanName VARCHAR(50),
    MinimumAmount DECIMAL(10,2),
    ValidityDays INT,
    IsActive BIT
);

CREATE TABLE Subscribers (
    SubscriberID INT PRIMARY KEY,
    SubscriberName VARCHAR(100),
    PhoneNumber VARCHAR(15),
    SubscriberType VARCHAR(20),
    Balance DECIMAL(10,2),
    ValidityEndDate DATE
);

CREATE TABLE Recharges (
    RechargeID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT,
    PlanID INT,
    RechargeAmount DECIMAL(10,2),
    RechargeDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (SubscriberID) REFERENCES Subscribers(SubscriberID),
    FOREIGN KEY (PlanID) REFERENCES Plans(PlanID)
);

CREATE TABLE NotificationLog (
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT,
    Message VARCHAR(200),
    IsRead BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (SubscriberID) REFERENCES Subscribers(SubscriberID)
);

INSERT INTO Plans VALUES
(201, 'Basic Plan', 50, 28, 1),
(202, 'Smart Plan', 100, 56, 1),
(203, 'Premium Plan', 200, 84, 1);

INSERT INTO Subscribers VALUES
(101, 'Arun', '9876543210', 'Prepaid', 20, DATEADD(DAY, 10, GETDATE())),
(102, 'Priya', '9876543211', 'Prepaid', 45, DATEADD(DAY, 20, GETDATE())),
(103, 'Kavin', '9876543212', 'Prepaid', 150, DATEADD(DAY, 30, GETDATE())),
(104, 'Divya', '9876543213', 'Postpaid', 10, DATEADD(DAY, 15, GETDATE())),
(105, 'Rahul', '9876543214', 'Prepaid', 30, DATEADD(DAY, 12, GETDATE()));

INSERT INTO Recharges
    (SubscriberID, PlanID, RechargeAmount, RechargeDate)
VALUES
(101, 201, 100, DATEADD(DAY, -10, GETDATE())),
(101, 202, 150, DATEADD(DAY, -5, GETDATE())),
(102, 201, 50, DATEADD(DAY, -8, GETDATE())),
(103, 202, 200, DATEADD(DAY, -6, GETDATE())),
(105, 201, 50, DATEADD(DAY, -3, GETDATE()));

GO

-- Task 1: Prepaid subscribers view

CREATE VIEW vw_prepaid_subscribers
AS
SELECT
    SubscriberID,
    SubscriberName,
    PhoneNumber,
    Balance,
    ValidityEndDate
FROM Subscribers
WHERE SubscriberType = 'Prepaid';
GO

-- Recharge summary view

CREATE VIEW vw_recharge_summary
AS
SELECT
    s.SubscriberID,
    s.SubscriberName,
    COUNT(r.RechargeID) AS TotalRecharges,
    ISNULL(SUM(r.RechargeAmount), 0) AS TotalRechargeAmount,
    MAX(r.RechargeDate) AS LastRechargeDate
FROM Subscribers s
LEFT JOIN Recharges r
    ON s.SubscriberID = r.SubscriberID
GROUP BY
    s.SubscriberID,
    s.SubscriberName;
GO

SELECT * FROM vw_prepaid_subscribers;
SELECT * FROM vw_recharge_summary;
GO
