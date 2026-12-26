USE RetailOrderDB;
GO

-- Task 4: Create follow-up table

CREATE TABLE OrderFollowUps (
    FollowUpID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    FollowUpDate DATETIME,
    FollowUpStatus VARCHAR(30)
);
GO

-- Task 4: Cursor-based procedure

CREATE OR ALTER PROCEDURE usp_OrderFollowUp_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OrderID INT;

    DECLARE order_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT OrderID
    FROM Orders
    WHERE OrderStatus = 'Pending'
    AND OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE));

    OPEN order_cursor;

    FETCH NEXT FROM order_cursor INTO @OrderID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO OrderFollowUps
        VALUES (@OrderID, GETDATE(), 'Follow-up Required');

        FETCH NEXT FROM order_cursor INTO @OrderID;
    END;

    CLOSE order_cursor;
    DEALLOCATE order_cursor;
END;
GO

-- Test cursor procedure

EXEC usp_OrderFollowUp_Cursor;

SELECT * FROM OrderFollowUps;
GO

-- Task 4: Set-based approach

TRUNCATE TABLE OrderFollowUps;
GO

INSERT INTO OrderFollowUps (OrderID, FollowUpDate, FollowUpStatus)
SELECT
    OrderID,
    GETDATE(),
    'Follow-up Required'
FROM Orders
WHERE OrderStatus = 'Pending'
AND OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE));
GO

-- Display set-based output

SELECT * FROM OrderFollowUps;
GO
