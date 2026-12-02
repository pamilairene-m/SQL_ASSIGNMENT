
--Task 1
CREATE OR ALTER VIEW vw_PolicyDue
AS
SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.CustomerName,
    pr.ProductName,
    a.AgentName,
    p.StartDate,
    p.ExpiryDate,
    p.Status
FROM Policies p
INNER JOIN Customers c
    ON p.CustomerID = c.CustomerID
INNER JOIN Products pr
    ON p.ProductID = pr.ProductID
INNER JOIN Agents a
    ON p.AgentID = a.AgentID
WHERE
    p.Status = 'Active'
    AND p.ExpiryDate >= CAST(GETDATE() AS DATE)
    AND p.ExpiryDate < DATEADD(DAY, 31, CAST(GETDATE() AS DATE));

    
SELECT *
FROM vw_PolicyDue;



--Task 2
--creating audit table since current db dont have audit table
CREATE TABLE PolicyRenewalAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT,
    OldExpiryDate DATE,
    NewExpiryDate DATE,
    OldPremium DECIMAL(12,2),
    NewPremium DECIMAL(12,2),
    RenewalDate DATETIME DEFAULT GETDATE()
);

SELECT * FROM PolicyRenewalAudit;
--creating procedure
CREATE OR ALTER PROCEDURE usp_RenewPolicy
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @PolicyStatus VARCHAR(20);
    DECLARE @OldExpiryDate DATE;
    DECLARE @NewStartDate DATE;
    DECLARE @NewExpiryDate DATE;
    DECLARE @OldPremium DECIMAL(12,2);
    DECLARE @NewPremium DECIMAL(12,2);
    DECLARE @PolicyFound BIT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Check whether policy exists
        SELECT
            @PolicyFound = 1,
            @PolicyStatus = Status,
            @OldExpiryDate = ExpiryDate
        FROM Policies WITH (UPDLOCK, HOLDLOCK)
        WHERE PolicyID = @PolicyID;

        IF @PolicyFound = 0
        BEGIN
            THROW 50001, 'Policy does not exist.', 1;
        END;

        -- 2. Check whether policy is Active
        IF @PolicyStatus <> 'Active'
        BEGIN
            THROW 50002, 'Only active policies can be renewed.', 1;
        END;

        -- 3. Check for pending claims
        IF EXISTS
        (
            SELECT 1
            FROM Claims WITH (UPDLOCK, HOLDLOCK)
            WHERE PolicyID = @PolicyID
              AND ClaimStatus = 'Pending'
        )
        BEGIN
            THROW 50003, 'Policy has a pending claim. Renewal rejected.', 1;
        END;

        -- 4. Get latest premium
        SELECT TOP 1
            @OldPremium = Amount
        FROM Premiums
        WHERE PolicyID = @PolicyID
        ORDER BY PaymentDate DESC, PremiumID DESC;

        IF @OldPremium IS NULL
        BEGIN
            THROW 50004, 'No previous premium record found.', 1;
        END;

        -- 5. Recalculate premium (10% increase)
        SET @NewPremium = ROUND(@OldPremium * 1.10, 2);

        -- 6. Calculate new policy dates
        SET @NewStartDate = DATEADD(DAY, 1, @OldExpiryDate);
        SET @NewExpiryDate = DATEADD(YEAR, 1, @OldExpiryDate);

        -- 7. Insert new premium record
       DECLARE @NewPremiumID INT;

SELECT @NewPremiumID = ISNULL(MAX(PremiumID), 0) + 1
FROM Premiums WITH (UPDLOCK, HOLDLOCK);

INSERT INTO Premiums
(
    PremiumID,
    PolicyID,
    PaymentDate,
    Amount
)
VALUES
(
    @NewPremiumID,
    @PolicyID,
    CAST(GETDATE() AS DATE),
    @NewPremium
);

        -- 8. Update policy dates
        UPDATE Policies
        SET StartDate = @NewStartDate,
            ExpiryDate = @NewExpiryDate
        WHERE PolicyID = @PolicyID;

        -- 9. Insert audit record
        INSERT INTO PolicyRenewalAudit
        (
            PolicyID,
            OldExpiryDate,
            NewExpiryDate,
            OldPremium,
            NewPremium
        )
        VALUES
        (
            @PolicyID,
            @OldExpiryDate,
            @NewExpiryDate,
            @OldPremium,
            @NewPremium
        );

        COMMIT TRANSACTION;

        PRINT 'Policy renewed successfully.';

        SELECT
            @PolicyID AS PolicyID,
            @OldPremium AS OldPremium,
            @NewPremium AS NewPremium,
            @NewStartDate AS NewStartDate,
            @NewExpiryDate AS NewExpiryDate;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;


SELECT
    p.PolicyID,
    p.Status,
    p.ExpiryDate,
    (
        SELECT TOP 1 Amount
        FROM Premiums pr
        WHERE pr.PolicyID = p.PolicyID
        ORDER BY PaymentDate DESC, PremiumID DESC
    ) AS LatestPremium,
    CASE
        WHEN EXISTS
        (
            SELECT 1
            FROM Claims c
            WHERE c.PolicyID = p.PolicyID
              AND c.ClaimStatus = 'Pending'
        )
        THEN 'Yes'
        ELSE 'No'
    END AS HasPendingClaim
FROM Policies p
WHERE p.Status = 'Active';

EXEC usp_RenewPolicy
    @PolicyID = 101;

    --

SELECT *
FROM Premiums
ORDER BY PremiumID DESC;

SELECT *
FROM PolicyRenewalAudit
ORDER BY AuditID DESC;

EXEC usp_RenewPolicy @PolicyID = 101;

SELECT PolicyID, StartDate, ExpiryDate, Status
FROM Policies
WHERE PolicyID = 101;

SELECT *
FROM Premiums
WHERE PolicyID = 101
ORDER BY PremiumID DESC;

--non existing policy verification
SELECT *
FROM PolicyRenewalAudit
WHERE PolicyID = 101;

EXEC usp_RenewPolicy @PolicyID = 999;
--inactive policy verification
SELECT PolicyID, Status
FROM Policies;

EXEC usp_RenewPolicy @PolicyID =109;

--pending claim validation
SELECT PolicyID, ClaimID, ClaimStatus
FROM Claims
WHERE ClaimStatus = 'Pending';

EXEC usp_RenewPolicy @PolicyID =111;

--policy with premium record
SELECT p.PolicyID
FROM Policies p
WHERE NOT EXISTS
(
    SELECT 1
    FROM Premiums pr
    WHERE pr.PolicyID = p.PolicyID
)
AND p.Status = 'Active';

--final verification
SELECT * FROM PolicyRenewalAudit;

SELECT * FROM Premiums
WHERE PolicyID = 101;

SELECT PolicyID, StartDate, ExpiryDate
FROM Policies
WHERE PolicyID = 101;

--Task 3
--scalar function
CREATE OR ALTER FUNCTION dbo.fn_TotalPremiumPaid
(
    @PolicyID INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @TotalPremium DECIMAL(12,2);

    SELECT @TotalPremium = SUM(Amount)
    FROM Premiums
    WHERE PolicyID = @PolicyID;

    RETURN ISNULL(@TotalPremium, 0);
END;

SELECT dbo.fn_TotalPremiumPaid(101) AS TotalPremiumPaid;

--inline table valued function
CREATE OR ALTER FUNCTION dbo.fn_GetCustomerPolicies
(
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        PolicyID,
        PolicyNumber,
        CustomerID,
        ProductID,
        AgentID,
        StartDate,
        ExpiryDate,
        Status
    FROM Policies
    WHERE CustomerID = @CustomerID
);

SELECT *
FROM dbo.fn_GetCustomerPolicies(1);

--Task 4
--cursor implementation
DECLARE @PolicyID INT;
DECLARE @PolicyNumber VARCHAR(20);
DECLARE @CustomerName VARCHAR(100);
DECLARE @Status VARCHAR(20);

-- 1. Declare cursor
DECLARE policy_cursor CURSOR FOR
SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.CustomerName,
    p.Status
FROM Policies p
INNER JOIN Customers c
    ON p.CustomerID = c.CustomerID
WHERE p.Status = 'Active';

-- 2. Open cursor
OPEN policy_cursor;

-- 3. Fetch first row
FETCH NEXT FROM policy_cursor
INTO @PolicyID, @PolicyNumber, @CustomerName, @Status;

-- 4. Process rows one by one
WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT 'Policy ID: ' + CAST(@PolicyID AS VARCHAR(10));
    PRINT 'Policy Number: ' + @PolicyNumber;
    PRINT 'Customer Name: ' + @CustomerName;
    PRINT 'Status: ' + @Status;

    FETCH NEXT FROM policy_cursor
    INTO @PolicyID, @PolicyNumber, @CustomerName, @Status;
END;

-- 5. Close and release cursor
CLOSE policy_cursor;
DEALLOCATE policy_cursor;

--set based alternative
SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.CustomerName,
    p.Status
FROM Policies p
INNER JOIN Customers c
    ON p.CustomerID = c.CustomerID
WHERE p.Status = 'Active'
ORDER BY p.PolicyID;

--Task 5
CREATE OR ALTER PROCEDURE dbo.usp_SearchPolicies
    @CustomerID INT = NULL,
    @Status VARCHAR(20) = NULL,
    @PolicyNumber VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SQL NVARCHAR(MAX);

    -- Base query
    SET @SQL =
        'SELECT
            p.PolicyID,
            p.PolicyNumber,
            p.CustomerID,
            c.CustomerName,
            p.ProductID,
            p.AgentID,
            p.StartDate,
            p.ExpiryDate,
            p.Status
         FROM Policies p
         INNER JOIN Customers c
            ON p.CustomerID = c.CustomerID
         WHERE 1 = 1';

    -- Add conditions only when parameters are provided
    IF @CustomerID IS NOT NULL
        SET @SQL = @SQL + ' AND p.CustomerID = @CustomerID';

    IF @Status IS NOT NULL
        SET @SQL = @SQL + ' AND p.Status = @Status';

    IF @PolicyNumber IS NOT NULL
        SET @SQL = @SQL + ' AND p.PolicyNumber = @PolicyNumber';

    -- Execute safely using parameters
    EXEC sp_executesql
        @SQL,
        N'@CustomerID INT,
          @Status VARCHAR(20),
          @PolicyNumber VARCHAR(20)',
        @CustomerID = @CustomerID,
        @Status = @Status,
        @PolicyNumber = @PolicyNumber;
END;

EXEC dbo.usp_SearchPolicies
    @CustomerID = 1;
--test using multiple filters
EXEC dbo.usp_SearchPolicies
    @CustomerID = 1,
    @Status = 'Active';
-- test the policynumber filter
EXEC dbo.usp_SearchPolicies
    @PolicyNumber = 'POL10001';

EXEC dbo.usp_SearchPolicies
    @PolicyNumber = 'POL10001';

--sql injection protection
EXEC dbo.usp_SearchPolicies
    @PolicyNumber = ''' OR 1=1 --';