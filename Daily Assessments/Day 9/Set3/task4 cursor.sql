USE TelecomDB;
GO

-- Task 4: Cursor-based processing

DELETE FROM NotificationLog;

DECLARE @SubscriberID INT;
DECLARE @SubscriberName VARCHAR(100);
DECLARE @CursorStart DATETIME2;
DECLARE @CursorEnd DATETIME2;
DECLARE @CursorTime BIGINT;

SET @CursorStart = SYSDATETIME();

DECLARE LowBalanceCursor CURSOR LOCAL FAST_FORWARD FOR
SELECT SubscriberID, SubscriberName
FROM Subscribers
WHERE SubscriberType = 'Prepaid'
AND Balance < 50;

OPEN LowBalanceCursor;

FETCH NEXT FROM LowBalanceCursor
INTO @SubscriberID, @SubscriberName;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO NotificationLog
        (SubscriberID, Message, IsRead)
    VALUES
        (@SubscriberID,
         'Your balance is below 50 units. Please recharge.',
         0);

    FETCH NEXT FROM LowBalanceCursor
    INTO @SubscriberID, @SubscriberName;
END;

CLOSE LowBalanceCursor;
DEALLOCATE LowBalanceCursor;

SET @CursorEnd = SYSDATETIME();

SET @CursorTime =
    DATEDIFF_BIG(MICROSECOND, @CursorStart, @CursorEnd);

PRINT 'Cursor processing completed';

SELECT * FROM NotificationLog;

-- Set-based processing

DELETE FROM NotificationLog;

DECLARE @SetStart DATETIME2;
DECLARE @SetEnd DATETIME2;
DECLARE @SetTime BIGINT;

SET @SetStart = SYSDATETIME();

INSERT INTO NotificationLog
    (SubscriberID, Message, IsRead)
SELECT
    SubscriberID,
    'Your balance is below 50 units. Please recharge.',
    0
FROM Subscribers
WHERE SubscriberType = 'Prepaid'
AND Balance < 50;

SET @SetEnd = SYSDATETIME();

SET @SetTime =
    DATEDIFF_BIG(MICROSECOND, @SetStart, @SetEnd);

PRINT 'Set-based processing completed';

SELECT * FROM NotificationLog;

-- Execution time comparison

SELECT
    @CursorTime AS CursorTimeMicroseconds,
    @SetTime AS SetBasedTimeMicroseconds;
GO
