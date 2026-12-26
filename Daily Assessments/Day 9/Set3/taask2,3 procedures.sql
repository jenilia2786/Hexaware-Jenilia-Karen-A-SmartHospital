USE TelecomDB;
GO

-- Task 2: Recharge procedure

CREATE OR ALTER PROCEDURE usp_Recharge
    @SubscriberID INT,
    @Amount DECIMAL(10,2),
    @PlanID INT,
    @NewBalance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @Amount <= 0
            THROW 50001, 'Recharge amount must be greater than zero.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM Subscribers
            WHERE SubscriberID = @SubscriberID
              AND SubscriberType = 'Prepaid'
        )
            THROW 50002, 'Invalid prepaid subscriber.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM Plans
            WHERE PlanID = @PlanID
              AND IsActive = 1
              AND @Amount >= MinimumAmount
        )
            THROW 50003, 'Invalid plan or recharge amount below minimum.', 1;

        DECLARE @ValidityDays INT;

        SELECT @ValidityDays = ValidityDays
        FROM Plans
        WHERE PlanID = @PlanID;

        UPDATE Subscribers
        SET Balance = Balance + @Amount,
            ValidityEndDate = DATEADD(DAY, @ValidityDays, CAST(GETDATE() AS DATE))
        WHERE SubscriberID = @SubscriberID;

        INSERT INTO Recharges
            (SubscriberID, PlanID, RechargeAmount)
        VALUES
            (@SubscriberID, @PlanID, @Amount);

        SELECT @NewBalance = Balance
        FROM Subscribers
        WHERE SubscriberID = @SubscriberID;

        COMMIT TRANSACTION;

        PRINT 'Recharge completed successfully';
        PRINT 'New balance: ' + CAST(@NewBalance AS VARCHAR(20));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT ERROR_MESSAGE();
    END CATCH;
END;
GO

DECLARE @Balance DECIMAL(10,2);

EXEC usp_Recharge
    @SubscriberID = 101,
    @Amount = 100,
    @PlanID = 202,
    @NewBalance = @Balance OUTPUT;

SELECT @Balance AS NewBalance;

SELECT * FROM Subscribers WHERE SubscriberID = 101;

SELECT * FROM Recharges WHERE SubscriberID = 101;
GO

-- Task 3: Scalar function

CREATE OR ALTER FUNCTION fn_ValidityDaysLeft
(
    @SubscriberID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @DaysLeft INT;

    SELECT @DaysLeft =
        DATEDIFF(DAY, CAST(GETDATE() AS DATE), ValidityEndDate)
    FROM Subscribers
    WHERE SubscriberID = @SubscriberID;

    RETURN @DaysLeft;
END;
GO

-- Table-valued function

CREATE OR ALTER FUNCTION fn_LastFiveRecharges
(
    @SubscriberID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 5
        RechargeID,
        SubscriberID,
        PlanID,
        RechargeAmount,
        RechargeDate
    FROM Recharges
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargeDate DESC, RechargeID DESC
);
GO

SELECT
    SubscriberID,
    SubscriberName,
    dbo.fn_ValidityDaysLeft(SubscriberID) AS ValidityDaysLeft
FROM Subscribers
WHERE SubscriberType = 'Prepaid';
GO

SELECT *
FROM dbo.fn_LastFiveRecharges(101);
GO
