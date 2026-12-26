USE InsuranceDB;
GO

CREATE TABLE PolicyLapseLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT,
    PreviousStatus VARCHAR(20),
    NewStatus VARCHAR(20),
    UpdatedDate DATETIME DEFAULT GETDATE()
);
GO

-- Task 4: Cursor-based update

DECLARE @PolicyID INT;
DECLARE @OldStatus VARCHAR(20);

DECLARE PolicyCursor CURSOR FOR
SELECT PolicyID, PolicyStatus
FROM Policies
WHERE ExpiryDate < CAST(GETDATE() AS DATE)
AND PolicyStatus <> 'Lapsed';

OPEN PolicyCursor;

FETCH NEXT FROM PolicyCursor
INTO @PolicyID, @OldStatus;

WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE Policies
    SET PolicyStatus = 'Lapsed'
    WHERE PolicyID = @PolicyID;

    INSERT INTO PolicyLapseLog
        (PolicyID, PreviousStatus, NewStatus)
    VALUES
        (@PolicyID, @OldStatus, 'Lapsed');

    FETCH NEXT FROM PolicyCursor
    INTO @PolicyID, @OldStatus;
END;

CLOSE PolicyCursor;
DEALLOCATE PolicyCursor;

PRINT 'Cursor-based updates completed';

SELECT * FROM Policies;
SELECT * FROM PolicyLapseLog;
GO

-- Set-based update

TRUNCATE TABLE PolicyLapseLog;
GO

INSERT INTO PolicyLapseLog
    (PolicyID, PreviousStatus, NewStatus)
SELECT PolicyID, PolicyStatus, 'Lapsed'
FROM Policies
WHERE ExpiryDate < CAST(GETDATE() AS DATE)
AND PolicyStatus <> 'Lapsed';

UPDATE Policies
SET PolicyStatus = 'Lapsed'
WHERE ExpiryDate < CAST(GETDATE() AS DATE)
AND PolicyStatus <> 'Lapsed';

PRINT 'Set-based updates completed';

SELECT * FROM Policies;
SELECT * FROM PolicyLapseLog;
GO
