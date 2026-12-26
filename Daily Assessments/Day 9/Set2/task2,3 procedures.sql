USE InsuranceDB;
GO

-- Task 2

IF COL_LENGTH('Policies', 'AgentID') IS NULL
BEGIN
    ALTER TABLE Policies ADD AgentID INT;
END;
GO

UPDATE Policies
SET AgentID = CASE
    WHEN PolicyID IN (101, 103) THEN 501
    WHEN PolicyID IN (102, 104, 105) THEN 502
END;
GO

CREATE OR ALTER PROCEDURE usp_RenewPolicy
    @PolicyID INT,
    @NewPremium DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Policies
            WHERE PolicyID = @PolicyID
              AND PolicyStatus = 'Active'
        )
        BEGIN
            THROW 50001, 'Policy is not active or does not exist.', 1;
        END;

        IF EXISTS (
            SELECT 1
            FROM Claims
            WHERE PolicyID = @PolicyID
              AND ClaimStatus = 'Pending'
        )
        BEGIN
            THROW 50002, 'Policy has a pending claim and cannot be renewed.', 1;
        END;

        SELECT @NewPremium = PremiumAmount * 1.05
        FROM Policies
        WHERE PolicyID = @PolicyID;

        UPDATE Policies
        SET PremiumAmount = @NewPremium,
            ExpiryDate = DATEADD(YEAR, 1, ExpiryDate)
        WHERE PolicyID = @PolicyID;

        INSERT INTO PolicyAudit (PolicyID, ActionTaken)
        VALUES (@PolicyID, 'Policy renewed successfully');

        COMMIT TRANSACTION;

        PRINT 'Policy renewed successfully';
        PRINT 'New premium: ' + CAST(@NewPremium AS VARCHAR(20));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT ERROR_MESSAGE();
    END CATCH;
END;
GO

DECLARE @Premium DECIMAL(10,2);

EXEC usp_RenewPolicy
    @PolicyID = 104,
    @NewPremium = @Premium OUTPUT;

SELECT * FROM Policies WHERE PolicyID = 104;
SELECT * FROM PolicyAudit;
GO

-- Task 3

CREATE OR ALTER FUNCTION fn_PremiumWithNoClaimDiscount
(
    @PolicyID INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Premium DECIMAL(10,2);

    SELECT @Premium =
        CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM Claims
                WHERE PolicyID = @PolicyID
            )
            THEN PremiumAmount * 0.90
            ELSE PremiumAmount
        END
    FROM Policies
    WHERE PolicyID = @PolicyID;

    RETURN @Premium;
END;
GO

CREATE OR ALTER FUNCTION fn_AgentRenewalQuotes
(
    @AgentID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.PolicyID,
        c.CustomerName,
        p.PolicyType,
        p.ExpiryDate,
        p.PremiumAmount AS CurrentPremium,
        dbo.fn_PremiumWithNoClaimDiscount(p.PolicyID) AS RenewalQuote
    FROM Policies p
    INNER JOIN Customers c
        ON p.CustomerID = c.CustomerID
    WHERE p.AgentID = @AgentID
      AND p.PolicyStatus = 'Active'
);
GO

SELECT dbo.fn_PremiumWithNoClaimDiscount(103)
AS PremiumAfterDiscount;
GO

SELECT *
FROM dbo.fn_AgentRenewalQuotes(502);
GO
