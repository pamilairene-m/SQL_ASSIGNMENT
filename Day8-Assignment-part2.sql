--readcommited alternative

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

SELECT SeatStatus
FROM Seats WITH (UPDLOCK)
WHERE SeatID = 102;

IF @@ROWCOUNT = 0
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'Seat does not exist';
END
ELSE
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Seats
        WHERE SeatID = 102
          AND SeatStatus = 'Available'
    )
    BEGIN
        INSERT INTO Bookings (CustomerID, SeatID)
        VALUES (2, 102);

        UPDATE Seats
        SET SeatStatus = 'Booked'
        WHERE SeatID = 102;

        COMMIT TRANSACTION;
        PRINT 'Priya booked the seat successfully';
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT 'Seat is already booked!';
    END
END

SELECT * FROM Seats
WHERE SeatID = 102;

SELECT * FROM Bookings
WHERE SeatID = 102;

--snapshort alternative window
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT SeatStatus
    FROM Seats
    WHERE SeatID = 102;

    WAITFOR DELAY '00:00:30';

    UPDATE Seats
    SET SeatStatus = 'Booked'
    WHERE SeatID = 102;

    INSERT INTO Bookings (CustomerID, SeatID)
    VALUES (2, 102);

    COMMIT TRANSACTION;

    PRINT 'Priya booked successfully';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_NUMBER();
    PRINT ERROR_MESSAGE();

END CATCH;

--serializable isolation alternative

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

BEGIN TRY

    BEGIN TRANSACTION;

    DECLARE @SeatStatus VARCHAR(20);

    SELECT @SeatStatus = SeatStatus
    FROM Seats WITH (UPDLOCK, HOLDLOCK)
    WHERE SeatID = 102;

    WAITFOR DELAY '00:00:05';

    IF @SeatStatus = 'Available'
    BEGIN

        INSERT INTO Bookings (CustomerID, SeatID)
        VALUES (2, 102);

        UPDATE Seats
        SET SeatStatus = 'Booked'
        WHERE SeatID = 102;

        COMMIT TRANSACTION;

        PRINT 'Priya booked successfully';

    END
    ELSE
    BEGIN

        ROLLBACK TRANSACTION;

        PRINT 'Seat already booked';

    END

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_NUMBER();
    PRINT ERROR_MESSAGE();

END CATCH;

-- Task 5: Deadlock Demonstration - Window 2
SELECT *
FROM Seats
WHERE SeatID IN (301, 302);

SELECT *
FROM Customers
WHERE CustomerID = 2;

--window 2
SET DEADLOCK_PRIORITY LOW;

BEGIN TRANSACTION;

-- Lock Seat 302
SELECT *
FROM Seats WITH (XLOCK, HOLDLOCK)
WHERE SeatID = 302;

WAITFOR DELAY '00:00:05';

-- Try to lock Seat 301
SELECT *
FROM Seats WITH (XLOCK, HOLDLOCK)
WHERE SeatID = 301;

COMMIT TRANSACTION;