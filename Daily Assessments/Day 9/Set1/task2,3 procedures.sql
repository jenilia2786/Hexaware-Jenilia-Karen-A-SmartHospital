USE RetailOrderDB;
GO

-- Task 2: Create table type for order items

CREATE TYPE OrderItemType AS TABLE
(
    ProductID INT PRIMARY KEY,
    Quantity INT
);
GO

-- Task 2: Create stored procedure

CREATE PROCEDURE usp_PlaceOrder
    @CustomerID INT,
    @OrderDate DATE,
    @Items OrderItemType READONLY,
    @OrderID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM Customers
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            THROW 50001, 'Invalid customer ID', 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM @Items)
        BEGIN
            THROW 50002, 'Order must contain at least one item', 1;
        END;

        IF EXISTS (
            SELECT 1 FROM @Items
            WHERE Quantity <= 0
        )
        BEGIN
            THROW 50003, 'Quantity must be greater than zero', 1;
        END;

        IF EXISTS (
            SELECT 1
            FROM @Items i
            LEFT JOIN Products p ON i.ProductID = p.ProductID
            WHERE p.ProductID IS NULL
        )
        BEGIN
            THROW 50004, 'Invalid product ID', 1;
        END;

        IF EXISTS (
            SELECT 1
            FROM @Items i
            JOIN Products p ON i.ProductID = p.ProductID
            WHERE p.StockQuantity < i.Quantity
        )
        BEGIN
            THROW 50005, 'Insufficient stock', 1;
        END;

        SELECT @OrderID = ISNULL(MAX(OrderID), 1000) + 1
        FROM Orders WITH (UPDLOCK, HOLDLOCK);

        INSERT INTO Orders
        VALUES (@OrderID, @CustomerID, @OrderDate, 'Pending');

        DECLARE @LineID INT;

        SELECT @LineID = ISNULL(MAX(OrderLineID), 0)
        FROM OrderLines WITH (UPDLOCK, HOLDLOCK);

        INSERT INTO OrderLines
        SELECT
            @LineID + ROW_NUMBER() OVER (ORDER BY ProductID),
            @OrderID,
            ProductID,
            Quantity
        FROM @Items;

        UPDATE p
        SET p.StockQuantity = p.StockQuantity - i.Quantity
        FROM Products p
        JOIN @Items i ON p.ProductID = i.ProductID;

        COMMIT TRANSACTION;

        PRINT 'Order placed successfully';
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

-- Test Task 2

DECLARE @Items OrderItemType;
DECLARE @NewOrderID INT;

INSERT INTO @Items VALUES
(101, 1),
(102, 2);

EXEC usp_PlaceOrder
    @CustomerID = 1,
    @OrderDate = '2026-12-26',
    @Items = @Items,
    @OrderID = @NewOrderID OUTPUT;

SELECT @NewOrderID AS GeneratedOrderID;

SELECT * FROM Orders;
SELECT * FROM OrderLines;
SELECT * FROM Products;
GO

-- Task 3: Create scalar function

CREATE FUNCTION fn_OrderTotalWithTax
(
    @OrderID INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);

    SELECT @Total = SUM(ol.Quantity * p.SellingPrice)
    FROM OrderLines ol
    JOIN Products p ON ol.ProductID = p.ProductID
    WHERE ol.OrderID = @OrderID;

    RETURN ISNULL(@Total, 0) * 1.18;
END;
GO

-- Task 3: Create inline table-valued function

CREATE FUNCTION fn_CustomerOrders
(
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.OrderID,
        o.OrderDate,
        o.OrderStatus,
        SUM(ol.Quantity * p.SellingPrice) AS OrderTotal
    FROM Orders o
    JOIN OrderLines ol ON o.OrderID = ol.OrderID
    JOIN Products p ON ol.ProductID = p.ProductID
    WHERE o.CustomerID = @CustomerID
    GROUP BY o.OrderID, o.OrderDate, o.OrderStatus
);
GO

-- Test Task 3

SELECT dbo.fn_OrderTotalWithTax(1001) AS TotalWithTax;

SELECT * FROM dbo.fn_CustomerOrders(1);

SELECT
    OrderID,
    dbo.fn_OrderTotalWithTax(OrderID) AS TotalWithTax
FROM Orders;
GO
