

 use airlinedb
CREATE TABLE Flights (
    FlightID INT PRIMARY KEY,
    FlightNumber VARCHAR(20) NOT NULL,
    FlightDate DATE NOT NULL
);



CREATE TABLE Seats (
    SeatID INT PRIMARY KEY,
    FlightID INT NOT NULL,
    SeatNumber VARCHAR(10) NOT NULL,
    SeatStatus VARCHAR(20) DEFAULT 'Available',

    FOREIGN KEY (FlightID)
    REFERENCES Flights(FlightID),

    CONSTRAINT UQ_Flight_Seat
    UNIQUE (FlightID, SeatNumber),

    CONSTRAINT CK_SeatStatus
    CHECK (SeatStatus IN ('Available', 'Booked'))
);



CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE
);



CREATE TABLE Bookings (
    BookingID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    SeatID INT NOT NULL,
    BookingDate DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (CustomerID)
    REFERENCES Customers(CustomerID),

    FOREIGN KEY (SeatID)
    REFERENCES Seats(SeatID),

    CONSTRAINT UQ_Booking_Seat UNIQUE (SeatID)
);




INSERT INTO Flights
(FlightID, FlightNumber, FlightDate)
VALUES
(1, 'AI101', '2026-12-10'),
(2, 'AI202', '2026-12-11'),
(3, 'AI303', '2026-12-12'),
(4, 'AI404', '2026-12-13'),
(5, 'AI505', '2026-12-14'),
(6, 'AI606', '2026-12-15'),
(7, 'AI707', '2026-12-16'),
(8, 'AI808', '2026-12-17'),
(9, 'AI909', '2026-12-18'),
(10, 'AI110', '2026-12-19');



INSERT INTO Seats
(SeatID, FlightID, SeatNumber, SeatStatus)
VALUES
(101, 1, 'A1', 'Available'),
(102, 1, 'A2', 'Available'),
(103, 1, 'A3', 'Available'),

(201, 2, 'A1', 'Available'),
(202, 2, 'A2', 'Available'),
(203, 2, 'A3', 'Available'),

(301, 3, 'A1', 'Available'),
(302, 3, 'A2', 'Available'),
(303, 3, 'A3', 'Available'),

(401, 4, 'A1', 'Available'),
(402, 4, 'A2', 'Available'),
(403, 4, 'A3', 'Available'),

(501, 5, 'A1', 'Available'),
(502, 5, 'A2', 'Available'),
(503, 5, 'A3', 'Available'),

(601, 6, 'A1', 'Available'),
(602, 6, 'A2', 'Available'),
(603, 6, 'A3', 'Available'),

(701, 7, 'A1', 'Available'),
(702, 7, 'A2', 'Available'),
(703, 7, 'A3', 'Available'),

(801, 8, 'A1', 'Available'),
(802, 8, 'A2', 'Available'),
(803, 8, 'A3', 'Available'),

(901, 9, 'A1', 'Available'),
(902, 9, 'A2', 'Available'),
(903, 9, 'A3', 'Available'),

(1001, 10, 'A1', 'Available'),
(1002, 10, 'A2', 'Available'),
(1003, 10, 'A3', 'Available');




INSERT INTO Customers
(CustomerID, CustomerName, Email)
VALUES
(1, 'Arun', 'arun@gmail.com'),
(2, 'Priya', 'priya@gmail.com'),
(3, 'Kumar', 'kumar@gmail.com'),
(4, 'Divya', 'divya@gmail.com'),
(5, 'Rahul', 'rahul@gmail.com'),
(6, 'Sneha', 'sneha@gmail.com'),
(7, 'Vijay', 'vijay@gmail.com'),
(8, 'Meena', 'meena@gmail.com'),
(9, 'Ajay', 'ajay@gmail.com'),
(10, 'Anitha', 'anitha@gmail.com');


SELECT COUNT(*) AS TotalFlights FROM Flights;
SELECT COUNT(*) AS TotalSeats FROM Seats;
SELECT COUNT(*) AS TotalCustomers FROM Customers;
SELECT COUNT(*) AS TotalBookings FROM Bookings;



--Task 1 – Atomic Seat Booking Transaction
BEGIN TRY

    BEGIN TRANSACTION;

    DECLARE @SeatStatus VARCHAR(20);

    -- Check seat availability with update lock
    SELECT @SeatStatus = SeatStatus
    FROM Seats WITH (UPDLOCK)
    WHERE SeatID = 101;

    -- Validate seat availability
    IF @SeatStatus = 'Available'
    BEGIN

        -- Insert booking
        INSERT INTO Bookings (CustomerID, SeatID)
        VALUES (1, 101);

        -- Update seat status
        UPDATE Seats
        SET SeatStatus = 'Booked'
        WHERE SeatID = 101;

        -- Commit transaction
        COMMIT TRANSACTION;

        PRINT 'Booking successful!';

    END
    ELSE
    BEGIN

        ROLLBACK TRANSACTION;

        PRINT 'Seat is already booked!';

    END

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'Booking failed!';
    PRINT ERROR_MESSAGE();

END CATCH;


--verfiying
SELECT * FROM Seats
WHERE SeatID = 101;

SELECT * FROM Bookings;

--Task2
UPDATE Seats
SET SeatStatus = 'Available'
WHERE SeatID = 102;

DELETE FROM Bookings
WHERE SeatID = 102;

SELECT * FROM Seats
WHERE SeatID = 102;

SELECT * FROM Bookings
WHERE SeatID = 102;

--Read Committed
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

SELECT SeatStatus
FROM Seats WITH (UPDLOCK)
WHERE SeatID = 102;

WAITFOR DELAY '00:00:15';

INSERT INTO Bookings (CustomerID, SeatID)
VALUES (1, 102);

UPDATE Seats
SET SeatStatus = 'Booked'
WHERE SeatID = 102;

COMMIT TRANSACTION;

PRINT 'Arun booked the seat successfully';


--snapshot isolation
UPDATE Seats
SET SeatStatus = 'Available'
WHERE SeatID = 102;

DELETE FROM Bookings
WHERE SeatID = 102;

SELECT * FROM Seats
WHERE SeatID = 102;

SELECT * FROM Bookings
WHERE SeatID = 102;


--snapshot isolation

ALTER DATABASE AirlineDB
SET ALLOW_SNAPSHOT_ISOLATION ON;


SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT SeatStatus
    FROM Seats
    WHERE SeatID = 102;

    WAITFOR DELAY '00:00:20';

    UPDATE Seats
    SET SeatStatus = 'Booked'
    WHERE SeatID = 102;

    INSERT INTO Bookings (CustomerID, SeatID)
    VALUES (1, 102);

    COMMIT TRANSACTION;

    PRINT 'Arun booked successfully';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_NUMBER();
    PRINT ERROR_MESSAGE();

END CATCH;

SELECT * FROM Seats
WHERE SeatID = 102;

SELECT * FROM Bookings
WHERE SeatID = 102;


--serializable isolation 
UPDATE Seats
SET SeatStatus = 'Available'
WHERE SeatID = 102;

DELETE FROM Bookings
WHERE SeatID = 102;


SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

BEGIN TRY

    BEGIN TRANSACTION;

    DECLARE @SeatStatus VARCHAR(20);

    SELECT @SeatStatus = SeatStatus
    FROM Seats WITH (UPDLOCK, HOLDLOCK)
    WHERE SeatID = 102;

    WAITFOR DELAY '00:00:30';

    IF @SeatStatus = 'Available'
    BEGIN

        INSERT INTO Bookings (CustomerID, SeatID)
        VALUES (1, 102);

        UPDATE Seats
        SET SeatStatus = 'Booked'
        WHERE SeatID = 102;

        COMMIT TRANSACTION;

        PRINT 'Arun booked successfully';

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



--task 3
-- 1. Non-clustered index on Flights

CREATE NONCLUSTERED INDEX IX_Flights_Number_Date
ON Flights (FlightNumber, FlightDate);


-- 2. Non-clustered index on Seats

CREATE NONCLUSTERED INDEX IX_Seats_Flight_Status
ON Seats (FlightID, SeatStatus);


-- 3. Find available seats for a particular flight and date

SELECT
    f.FlightNumber,
    f.FlightDate,
    s.SeatNumber,
    s.SeatStatus
FROM Flights f
JOIN Seats s
ON f.FlightID = s.FlightID
WHERE f.FlightNumber = 'AI101'
AND f.FlightDate = '2026-12-10'
AND s.SeatStatus = 'Available';

-- 4. Display indexes

EXEC sp_helpindex 'Flights';
EXEC sp_helpindex 'Seats';

/*-- Syntax for creating a clustered index

CREATE CLUSTERED INDEX IX_Flights_FlightID
ON Flights (FlightID);

-- Syntax for creating a clustered index

CREATE CLUSTERED INDEX IX_Seats_SeatID
ON Seats (SeatID);
*/

-- Display clustered and non-clustered indexes

SELECT
    OBJECT_NAME(object_id) AS TableName,
    name AS IndexName,
    type_desc AS IndexType
FROM sys.indexes
WHERE object_id IN (
    OBJECT_ID('Flights'),
    OBJECT_ID('Seats')
)
AND index_id > 0;
/*Column order explanation:

The composite index on Flights uses (FlightNumber, FlightDate). FlightNumber is placed first because it is the primary search condition, followed by FlightDate to filter flights operating on a particular date.

The Seats index uses (FlightID, SeatStatus) to locate seats belonging to a particular flight and filter them by availability.

The primary keys already provide clustered indexes, while the additional indexes are non-clustered indexes.*/



--task4
-- Create two tables

CREATE TABLE Booking_NoIndex
(
    BookingID INT,
    CustomerID INT,
    SeatID INT,
    BookingDate DATETIME
);


CREATE TABLE Booking_WithIndex
(
    BookingID INT,
    CustomerID INT,
    SeatID INT,
    BookingDate DATETIME
);


--Create index on second table

CREATE NONCLUSTERED INDEX IX_Booking_SeatID
ON Booking_WithIndex (SeatID);


--Insert 100,000 records WITHOUT index

DECLARE @Start1 DATETIME;
DECLARE @End1 DATETIME;

SET @Start1 = GETDATE();

WITH Numbers AS
(
    SELECT 1 AS N

    UNION ALL

    SELECT N + 1
    FROM Numbers
    WHERE N < 100000
)
INSERT INTO Booking_NoIndex
SELECT
    N,
    N % 10 + 1,
    N % 300 + 1,
    GETDATE()
FROM Numbers
OPTION (MAXRECURSION 0);

SET @End1 = GETDATE();

PRINT 'Time WITHOUT Index:';
PRINT DATEDIFF(MILLISECOND, @Start1, @End1);


-- Insert 100,000 records WITH index

DECLARE @Start2 DATETIME;
DECLARE @End2 DATETIME;

SET @Start2 = GETDATE();

WITH Numbers AS
(
    SELECT 1 AS N

    UNION ALL

    SELECT N + 1
    FROM Numbers
    WHERE N < 100000
)
INSERT INTO Booking_WithIndex
SELECT
    N,
    N % 10 + 1,
    N % 300 + 1,
    GETDATE()
FROM Numbers
OPTION (MAXRECURSION 0);

SET @End2 = GETDATE();

PRINT 'Time WITH Index:';
PRINT DATEDIFF(MILLISECOND, @Start2, @End2);


-- Check inserted records

SELECT COUNT(*) AS RecordsWithoutIndex
FROM Booking_NoIndex;

SELECT COUNT(*) AS RecordsWithIndex
FROM Booking_WithIndex;



-- Task 5: Deadlock Demonstration - Window 1
--procedure
ALTER PROCEDURE BookSeatWithRetryy
    @CustomerID INT,
    @SeatID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Attempt INT = 1;
    DECLARE @SeatStatus VARCHAR(20);

    WHILE @Attempt <= 3
    BEGIN
        SET @SeatStatus = NULL;

        BEGIN TRY
            BEGIN TRANSACTION;

            SELECT @SeatStatus = SeatStatus
            FROM Seats WITH (UPDLOCK)
            WHERE SeatID = @SeatID;

            IF @SeatStatus = 'Available'
            BEGIN
                INSERT INTO Bookings (CustomerID, SeatID)
                VALUES (@CustomerID, @SeatID);

                UPDATE Seats
                SET SeatStatus = 'Booked'
                WHERE SeatID = @SeatID
                  AND SeatStatus = 'Available';

                IF @@ROWCOUNT = 0
                    THROW 50001, 'Seat is not available.', 1;

                COMMIT TRANSACTION;

                PRINT 'Booking successful!';
                RETURN;
            END
            ELSE
            BEGIN
                THROW 50001, 'Seat is not available.', 1;
            END
        END TRY

        BEGIN CATCH
            IF @@TRANCOUNT > 0
                ROLLBACK TRANSACTION;

            IF ERROR_NUMBER() = 1205
            BEGIN
                SET @Attempt = @Attempt + 1;

                IF @Attempt <= 3
                BEGIN
                    PRINT 'Deadlock detected. Retrying...';
                    WAITFOR DELAY '00:00:02';
                END
            END
            ELSE
            BEGIN
                THROW;
            END
        END CATCH
    END

    PRINT 'Booking failed after 3 attempts.';
END;
GO

--task 5 wimdow1
BEGIN TRANSACTION;

-- Lock Seat 301
SELECT *
FROM Seats WITH (XLOCK, HOLDLOCK)
WHERE SeatID = 301;

WAITFOR DELAY '00:00:15';

-- Try to lock Seat 302
SELECT *
FROM Seats WITH (XLOCK, HOLDLOCK)
WHERE SeatID = 302;

COMMIT TRANSACTION;