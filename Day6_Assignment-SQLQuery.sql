--creating tables
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(15)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL
);


CREATE TABLE Agents (
    AgentID INT PRIMARY KEY,
    AgentName VARCHAR(100) NOT NULL
);


CREATE TABLE Policies (
    PolicyID INT PRIMARY KEY,
    PolicyNumber VARCHAR(30) UNIQUE NOT NULL,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    AgentID INT NOT NULL,
    StartDate DATE NOT NULL,
    ExpiryDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL,
    Riders NVARCHAR(MAX),

    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (AgentID) REFERENCES Agents(AgentID),

    CHECK (ExpiryDate > StartDate),
    CHECK (Status IN ('Active', 'Expired', 'Cancelled')),
    CHECK (Riders IS NULL OR ISJSON(Riders) = 1)


);

CREATE TABLE Premiums (
    PremiumID INT PRIMARY KEY,
    PolicyID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,

    FOREIGN KEY (PolicyID) REFERENCES Policies(PolicyID),
    CHECK (Amount > 0)
);

CREATE TABLE Claims (
    ClaimID INT PRIMARY KEY,
    PolicyID INT NOT NULL,
    ClaimDate DATE NOT NULL,
    ClaimAmount DECIMAL(12,2) NOT NULL,
    ClaimStatus VARCHAR(20) NOT NULL,

    FOREIGN KEY (PolicyID) REFERENCES Policies(PolicyID),
    CHECK (ClaimAmount >= 0)
);

--inserting data
INSERT INTO Customers
(CustomerID, CustomerName, DateOfBirth, Email, Phone)
VALUES
(1, 'Arun Kumar', '1985-04-12', 'arun@gmail.com', '9876543210'),
(2, 'Priya Sharma', '1995-08-20', 'priya@gmail.com', '9876543211'),
(3, 'Rahul Raj', '2002-02-15', 'rahul@gmail.com', '9876543212'),
(4, 'Divya S', '1970-11-05', 'divya@gmail.com', '9876543213'),
(5, 'Karthik M', '1988-06-25', 'karthik@gmail.com', '9876543214'),
(6, 'Sneha R', '2000-09-10', 'sneha@gmail.com', '9876543215'),
(7, 'Vijay P', '1965-03-18', 'vijay@gmail.com', '9876543216'),
(8, 'Meena K', '1992-12-30', 'meena@gmail.com', '9876543217');

select * from customers


INSERT INTO Products (ProductID, ProductName)
VALUES
(1, 'Life Insurance'),
(2, 'Health Insurance'),
(3, 'Vehicle Insurance'),
(4, 'Travel Insurance');

select * from products

INSERT INTO Agents (AgentID, AgentName)
VALUES
(1, 'John'),
(2, 'David'),
(3, 'Anitha'),
(4, 'Robert'),
(5, 'Priya'),
(6, 'Michael');

select * from agents

INSERT INTO Policies
(PolicyID, PolicyNumber, CustomerID, ProductID,
 AgentID, StartDate, ExpiryDate, Status, Riders)
VALUES

(101, 'POL10001', 1, 1, 1,
 DATEADD(MONTH, -11, GETDATE()),
 DATEADD(DAY, 10, GETDATE()), 'Active',
 N'[{"riderName":"critical illness","sumAssured":500000}]'),

(102, 'POL10002', 1, 2, 2,
 DATEADD(MONTH, -6, GETDATE()),
 DATEADD(DAY, 20, GETDATE()), 'Active',
 N'[{"riderName":"accidental cover","sumAssured":200000}]'),

(103, 'POL10003', 2, 1, 3,
 DATEADD(MONTH, -8, GETDATE()),
 DATEADD(DAY, 25, GETDATE()), 'Active',
 N'[{"riderName":"critical illness","sumAssured":300000}]'),

(104, 'POL10004', 2, 3, 4,
 DATEADD(MONTH, -3, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Active',
 N'[{"riderName":"roadside assistance","sumAssured":100000}]'),

(105, 'POL10005', 3, 2, 5,
 DATEADD(MONTH, -2, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Active',
 N'[{"riderName":"critical illness","sumAssured":400000}]'),

(106, 'POL10006', 4, 1, 1,
 DATEADD(MONTH, -15, GETDATE()),
 DATEADD(DAY, -10, GETDATE()), 'Expired',
 N'[{"riderName":"accidental cover","sumAssured":150000}]'),

(107, 'POL10007', 5, 3, 2,
 DATEADD(MONTH, -4, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Active',
 N'[{"riderName":"engine protection","sumAssured":100000}]'),

(108, 'POL10008', 6, 2, 3,
 DATEADD(MONTH, -1, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Active',
 N'[{"riderName":"critical illness","sumAssured":250000}]'),

(109, 'POL10009', 7, 1, 4,
 DATEADD(MONTH, -18, GETDATE()),
 DATEADD(DAY, -30, GETDATE()), 'Expired',
 N'[]'),

(110, 'POL10010', 8, 4, 5,
 DATEADD(MONTH, -5, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Active',
 N'[{"riderName":"travel assistance","sumAssured":100000}]'),

(111, 'POL10011', 3, 1, 6,
 DATEADD(MONTH, -7, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Active',
 N'[{"riderName":"critical illness","sumAssured":350000}]'),

(112, 'POL10012', 5, 4, 6,
 DATEADD(MONTH, -2, GETDATE()),
 DATEADD(YEAR, 1, GETDATE()), 'Cancelled',
 N'[]');


 select * from policies

 INSERT INTO Premiums
(PremiumID, PolicyID, PaymentDate, Amount)
VALUES
(1, 101, DATEADD(MONTH, -2, GETDATE()), 15000),
(2, 101, DATEADD(MONTH, -1, GETDATE()), 15000),
(3, 102, DATEADD(MONTH, -1, GETDATE()), 12000),
(4, 103, DATEADD(MONTH, -2, GETDATE()), 18000),
(5, 104, DATEADD(MONTH, -1, GETDATE()), 8000),
(6, 105, DATEADD(MONTH, -1, GETDATE()), 10000),
(7, 106, DATEADD(MONTH, -3, GETDATE()), 20000),
(8, 107, DATEADD(MONTH, -1, GETDATE()), 9000),
(9, 108, DATEADD(MONTH, -1, GETDATE()), 11000),
(10, 109, DATEADD(MONTH, -2, GETDATE()), 25000),
(11, 110, DATEADD(MONTH, -1, GETDATE()), 7000),
(12, 111, DATEADD(MONTH, -1, GETDATE()), 16000),
(13, 112, DATEADD(MONTH, -1, GETDATE()), 6000),
(14, 103, GETDATE(), 18000),
(15, 105, GETDATE(), 10000),
(16, 107, GETDATE(), 9000),
(17, 110, GETDATE(), 7000);

select * from premiums


INSERT INTO Claims
(ClaimID, PolicyID, ClaimDate, ClaimAmount, ClaimStatus)
VALUES
(1, 101, DATEADD(MONTH, -1, GETDATE()), 5000, 'Approved'),
(2, 103, DATEADD(MONTH, -2, GETDATE()), 8000, 'Approved'),
(3, 104, DATEADD(MONTH, -1, GETDATE()), 3000, 'Pending'),
(4, 105, DATEADD(MONTH, -1, GETDATE()), 6000, 'Approved'),
(5, 107, DATEADD(MONTH, -2, GETDATE()), 4000, 'Rejected'),
(6, 109, DATEADD(MONTH, -3, GETDATE()), 10000, 'Approved'),
(7, 111, DATEADD(MONTH, -1, GETDATE()), 7000, 'Pending');

select * from claims


SELECT * FROM Customers;

SELECT * FROM Products;

SELECT * FROM Agents;

SELECT * FROM Policies;

SELECT * FROM Premiums;

SELECT * FROM Claims;

--1.Write eight queries: policies expiring in the next 30 days, 
--premium per product, customers with more than one active policy, claim ratio per product, policies without claims, average premium by age band, monthly new policies and the top-5 agents by premium.


-- TASK 1: EIGHT BUSINESS QUERIES
-- Insurance Policy Administration System


-- QUESTION 1:
-- Find all active policies that are expiring in the next 30 days.

SELECT
    PolicyID,
    PolicyNumber,
    ExpiryDate,
    Status
FROM Policies
WHERE Status = 'Active'
AND ExpiryDate BETWEEN CAST(GETDATE() AS DATE)
AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));


-- QUESTION 2:
-- Calculate the total premium collected for each insurance product.

select* from Products
select* from policies
select* from Premiums

SELECT
    pr.ProductName,
    SUM(pm.Amount) AS TotalPremium
FROM Products pr
JOIN Policies p
    ON pr.ProductID = p.ProductID
JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
GROUP BY pr.ProductName;


-- QUESTION 3:
-- Find customers who have more than one active insurance policy.
select * from policies
select* from products
select * from customers

SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(p.PolicyID) AS ActivePolicyCount
FROM Customers c
JOIN Policies p
    ON c.CustomerID = p.CustomerID
WHERE p.Status = 'Active'
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(p.PolicyID) > 1;


-- QUESTION 4:
-- Calculate the claim ratio for each insurance product.
-- Claim Ratio = (Total Claims / Total Premium) * 100

SELECT
    pr.ProductName,
    pt.TotalPremium,
    ISNULL(ct.TotalClaims, 0) AS TotalClaims,
    CAST(
        ISNULL(ct.TotalClaims, 0) * 100.0 / pt.TotalPremium
        AS DECIMAL(10,2)
    ) AS ClaimRatio
FROM Products pr
JOIN
(
--calculate total premium for each product 
    SELECT
        p.ProductID,
        SUM(pm.Amount) AS TotalPremium
    FROM Policies p
    JOIN Premiums pm
        ON p.PolicyID = pm.PolicyID
    GROUP BY p.ProductID
) pt
    ON pr.ProductID = pt.ProductID
LEFT JOIN
(
  -- total claims for each product 
    SELECT
        p.ProductID,
        SUM(c.ClaimAmount) AS TotalClaims
    FROM Policies p
    JOIN Claims c
        ON p.PolicyID = c.PolicyID
    GROUP BY p.ProductID
) ct
    ON pr.ProductID = ct.ProductID;


-- QUESTION 5:
-- Find all policies that do not have any claims.

SELECT
    p.PolicyID,
    p.PolicyNumber,
    p.CustomerID,
    p.Status
FROM Policies p
LEFT JOIN Claims c
    ON p.PolicyID = c.PolicyID
WHERE c.ClaimID IS NULL;


-- QUESTION 6:
-- Calculate the average premium paid by customers
-- belonging to different age groups.
select * from customers

SELECT
    'Under 25' AS AgeBand,
    AVG(pm.Amount) AS AveragePremium
FROM Customers c
JOIN Policies p
    ON c.CustomerID = p.CustomerID
JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
WHERE c.DateOfBirth > DATEADD(YEAR, -25, CAST(GETDATE() AS DATE))

UNION ALL

SELECT
    '25-40',
    AVG(pm.Amount)
FROM Customers c
JOIN Policies p
    ON c.CustomerID = p.CustomerID
JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
WHERE c.DateOfBirth <= DATEADD(YEAR, -25, CAST(GETDATE() AS DATE))
AND c.DateOfBirth > DATEADD(YEAR, -41, CAST(GETDATE() AS DATE))

UNION ALL

SELECT
    '41-60',
    AVG(pm.Amount)
FROM Customers c
JOIN Policies p
    ON c.CustomerID = p.CustomerID
JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
WHERE c.DateOfBirth <= DATEADD(YEAR, -41, CAST(GETDATE() AS DATE))
AND c.DateOfBirth > DATEADD(YEAR, -61, CAST(GETDATE() AS DATE))

UNION ALL

SELECT
    'Above 60',
    AVG(pm.Amount)
FROM Customers c
JOIN Policies p
    ON c.CustomerID = p.CustomerID
JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
WHERE c.DateOfBirth <= DATEADD(YEAR, -61, CAST(GETDATE() AS DATE));


-- QUESTION 7:
-- Find the number of new policies created each month.

SELECT
    YEAR(StartDate) AS PolicyYear,
    MONTH(StartDate) AS PolicyMonth,
    COUNT(PolicyID) AS TotalNewPolicies
FROM Policies
GROUP BY
    YEAR(StartDate),
    MONTH(StartDate)
ORDER BY
    PolicyYear,
    PolicyMonth;


-- QUESTION 8:
-- Find the top 5 agents based on the total premium collected.
select*from agents;
select*from policies;
select*from premiums

SELECT TOP 5
    a.AgentID,
    a.AgentName,
    SUM(pm.Amount) AS TotalPremium
FROM Agents a
JOIN Policies p
    ON a.AgentID = p.AgentID
JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
GROUP BY
    a.AgentID,
    a.AgentName
ORDER BY
    TotalPremium DESC;



-- TASK 2: DATE AND STRING FUNCTIONS

-- QUESTION 1:
-- Use DATEADD, DATEDIFF and CASE to calculate customer ages
-- and classify customers into different age bands.

SELECT
    CustomerID,
    CustomerName,
    Age,
    CASE
        WHEN Age < 25 THEN 'Under 25'
        WHEN Age BETWEEN 25 AND 40 THEN '25-40'
        WHEN Age BETWEEN 41 AND 60 THEN '41-60'
        ELSE 'Above 60'
    END AS AgeBand
FROM
(
    SELECT
        CustomerID,
        CustomerName,
        DATEDIFF(YEAR, DateOfBirth, GETDATE())
        -
        CASE
            WHEN GETDATE() < DATEADD(
                YEAR,
                DATEDIFF(YEAR, DateOfBirth, GETDATE()),
                DateOfBirth
            )
            THEN 1
            ELSE 0
        END AS Age
    FROM Customers
) AS CustomerAges;


-- QUESTION 2:
-- Use string functions to mask policy numbers,
-- displaying only the last three characters.

SELECT
    PolicyID,
    PolicyNumber,
    'XXXXX' + RIGHT(PolicyNumber, 3) AS MaskedPolicyNumber
FROM Policies;




-- TASK 3: JSON FUNCTIONS

-- QUESTION 1:
-- Retrieve rider name and sum assured from the JSON data
-- using JSON_VALUE().
select*from policies;

SELECT
    PolicyID,
    PolicyNumber,
    JSON_VALUE(Riders, '$[0].riderName') AS RiderName,
    JSON_VALUE(Riders, '$[0].sumAssured') AS SumAssured
FROM Policies
WHERE ISJSON(Riders) = 1;


-- QUESTION 2:
-- Find policies that contain a Critical Illness rider
-- using OPENJSON().
select*from policies

SELECT
    p.PolicyID,
    p.PolicyNumber
FROM Policies p
WHERE EXISTS
(
    SELECT 1
    FROM OPENJSON(p.Riders)
    WITH
    (
        RiderName VARCHAR(100) '$.riderName'
    ) AS r
    WHERE r.RiderName = 'critical illness'
);



--Task 4
-- QUESTION 1:
-- Find products whose total premium is greater than 30000.

SELECT
    pr.ProductName,
    SUM(pm.Amount) AS TotalPremium
FROM Products pr
INNER JOIN Policies p
    ON pr.ProductID = p.ProductID
INNER JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
GROUP BY pr.ProductName
HAVING SUM(pm.Amount) > 30000;

-- QUESTION 2:
-- Display products whose individual premium payments
-- are greater than 8000 and whose total premium is
-- greater than 20000.

SELECT
    pr.ProductName,
    SUM(pm.Amount) AS TotalPremium
FROM Products pr
INNER JOIN Policies p
    ON pr.ProductID = p.ProductID
INNER JOIN Premiums pm
    ON p.PolicyID = pm.PolicyID
WHERE pm.Amount > 8000
GROUP BY pr.ProductName
HAVING SUM(pm.Amount) > 20000;


--Task 5

-- TASK 5: DEMONSTRATE DIFFERENT TYPES OF JOINS
-- Insurance Policy Administration System


-- QUESTION 1:
-- Display policy details along with their customer names
-- using INNER JOIN.

SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.CustomerName,
    p.Status
FROM Policies p
INNER JOIN Customers c
    ON p.CustomerID = c.CustomerID;


-- QUESTION 2:
-- Display all policies along with their claim details.
-- Include policies even if they do not have claims.
-- Use LEFT JOIN.

SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.ClaimID,
    c.ClaimAmount,
    c.ClaimStatus
FROM Policies p
LEFT JOIN Claims c
    ON p.PolicyID = c.PolicyID;


-- QUESTION 3:
-- Display all claims along with their corresponding policy details.
-- Use RIGHT JOIN.

SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.ClaimID,
    c.ClaimAmount,
    c.ClaimStatus
FROM Policies p
RIGHT JOIN Claims c
    ON p.PolicyID = c.PolicyID;


-- QUESTION 4:
-- Display all customers and all policies.
-- Include records even if there is no matching record.
-- Use FULL OUTER JOIN.

SELECT
    c.CustomerID,
    c.CustomerName,
    p.PolicyID,
    p.PolicyNumber
FROM Customers c
FULL OUTER JOIN Policies p
    ON c.CustomerID = p.CustomerID;


-- QUESTION 5:
-- Display every possible combination of insurance products
-- and insurance agents using CROSS JOIN.

SELECT
    pr.ProductName,
    a.AgentName
FROM Products pr
CROSS JOIN Agents a;
