--creating tables and inserting data
--table customers
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(15)
);

--table branches
CREATE TABLE Branches (
    BranchID INT PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL,
    Location VARCHAR(100)
);

--table loans
CREATE TABLE Loans (
    LoanID INT PRIMARY KEY,
    BranchID INT NOT NULL,
    LoanAmount DECIMAL(12,2) NOT NULL,
    LoanDate DATE NOT NULL,
    InterestRate DECIMAL(5,2),
    LoanStatus VARCHAR(20),

    FOREIGN KEY (BranchID)
        REFERENCES Branches(BranchID)
);


--table repayments
CREATE TABLE Repayments (
    RepaymentID INT PRIMARY KEY,
    LoanID INT NOT NULL,
    InstalmentNumber INT NOT NULL,
    DueDate DATE NOT NULL,
    PaymentDate DATE,
    AmountDue DECIMAL(10,2) NOT NULL,
    AmountPaid DECIMAL(10,2) DEFAULT 0,

    FOREIGN KEY (LoanID)
        REFERENCES Loans(LoanID),

    UNIQUE (LoanID, InstalmentNumber),

    CHECK (InstalmentNumber > 0),
    CHECK (AmountDue >= 0),
    CHECK (AmountPaid >= 0)
);


--table loanparties
CREATE TABLE LoanParties (
    PartyID INT PRIMARY KEY,
    LoanID INT NOT NULL,
    CustomerID INT NOT NULL,
    Role VARCHAR(20) NOT NULL,
    RelatedPartyID INT NULL,

    FOREIGN KEY (LoanID)
        REFERENCES Loans(LoanID),

    FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    FOREIGN KEY (RelatedPartyID)
        REFERENCES LoanParties(PartyID),

    UNIQUE (LoanID, CustomerID, Role),

    CHECK (Role IN ('BORROWER', 'GUARANTOR'))
);

--inserting data
INSERT INTO Customers
(CustomerID, CustomerName, Email, Phone)
VALUES
(1, 'Arun Kumar', 'arun@gmail.com', '9876543210'),
(2, 'Priya Sharma', 'priya@gmail.com', '9876543211'),
(3, 'Rahul Raj', 'rahul@gmail.com', '9876543212'),
(4, 'Sneha Devi', 'sneha@gmail.com', '9876543213'),
(5, 'Karthik M', 'karthik@gmail.com', '9876543214'),
(6, 'Divya S', 'divya@gmail.com', '9876543215'),
(7, 'Vijay Kumar', 'vijay@gmail.com', '9876543216'),
(8, 'Meena R', 'meena@gmail.com', '9876543217'),
(9, 'Sanjay P', 'sanjay@gmail.com', '9876543218'),
(10, 'Anitha K', 'anitha@gmail.com', '9876543219');

INSERT INTO Branches
(BranchID, BranchName, Location)
VALUES
(101, 'Chennai Main Branch', 'Chennai'),
(102, 'Coimbatore Branch', 'Coimbatore'),
(103, 'Madurai Branch', 'Madurai'),
(104, 'Salem Branch', 'Salem'),
(105, 'Trichy Branch', 'Trichy');


INSERT INTO Loans
(LoanID, BranchID, LoanAmount, LoanDate, InterestRate, LoanStatus)
VALUES
(1001, 101, 500000, '2025-01-10', 8.50, 'Active'),
(1002, 101, 300000, '2025-02-15', 9.00, 'Active'),
(1003, 102, 700000, '2025-03-20', 8.75, 'Active'),
(1004, 102, 250000, '2025-04-05', 9.25, 'Active'),
(1005, 103, 450000, '2025-05-12', 8.50, 'Active'),
(1006, 102, 200000, '2025-06-18', 9.00, 'Active'),
(1007, 103, 600000, '2025-07-22', 8.25, 'Active'),
(1008, 101, 350000, '2025-08-10', 9.50, 'Closed'),
(1009, 102, 550000, '2025-09-15', 8.75, 'Active'),
(1010, 103, 400000, '2025-10-20', 9.00, 'Active'),
(1011, 102, 150000, '2025-11-05', 8.50, 'Active');


--inserting borrower first 
INSERT INTO LoanParties
(PartyID, LoanID, CustomerID, Role, RelatedPartyID)
VALUES
(1, 1001, 1, 'BORROWER', NULL),
(2, 1002, 2, 'BORROWER', NULL),
(3, 1003, 3, 'BORROWER', NULL),
(4, 1004, 4, 'BORROWER', NULL),
(5, 1005, 5, 'BORROWER', NULL),
(6, 1006, 1, 'BORROWER', NULL),
(7, 1007, 6, 'BORROWER', NULL),
(8, 1008, 7, 'BORROWER', NULL),
(9, 1009, 8, 'BORROWER', NULL),
(10, 1010, 9, 'BORROWER', NULL),
(11, 1011, 2, 'BORROWER', NULL);


--inserting guarantor next
INSERT INTO LoanParties
(PartyID, LoanID, CustomerID, Role, RelatedPartyID)
VALUES
(12, 1001, 3, 'GUARANTOR', 1),
(13, 1002, 10, 'GUARANTOR', 2),
(14, 1003, 4, 'GUARANTOR', 3),
(15, 1004, 5, 'GUARANTOR', 4),
(16, 1005, 6, 'GUARANTOR', 5),
(17, 1006, 9, 'GUARANTOR', 6),
(18, 1007, 7, 'GUARANTOR', 7),
(19, 1008, 8, 'GUARANTOR', 8),
(20, 1009, 2, 'GUARANTOR', 9),
(21, 1010, 10, 'GUARANTOR', 10),
(22, 1011, 10, 'GUARANTOR', 11);



INSERT INTO Repayments
(RepaymentID, LoanID, InstalmentNumber, DueDate,
 PaymentDate, AmountDue, AmountPaid)
VALUES

-- Loan 1001
(1, 1001, 1, '2026-01-10', '2026-01-10', 15000, 15000),
(2, 1001, 2, '2026-02-10', '2026-02-12', 15000, 15000),
(3, 1001, 3, '2026-03-10', '2026-03-10', 15000, 15000),
(4, 1001, 4, '2026-04-10', NULL, 15000, 0),
(5, 1001, 5, '2026-05-10', NULL, 15000, 0),
(6, 1001, 6, '2026-06-10', NULL, 15000, 0),
(7, 1001, 7, '2026-07-10', NULL, 15000, 0),

-- Loan 1002
(8, 1002, 1, '2026-08-15', '2026-08-15', 10000, 10000),
(9, 1002, 2, '2026-09-15', '2026-09-16', 10000, 10000),
(10, 1002, 3, '2026-10-15', '2026-10-15', 10000, 10000),
(11, 1002, 4, '2026-11-15', NULL, 10000, 0),

-- Loan 1003
(12, 1003, 1, '2026-09-20', '2026-09-20', 20000, 20000),
(13, 1003, 2, '2026-10-20', '2026-10-22', 20000, 20000),
(14, 1003, 3, '2026-11-20', NULL, 20000, 0),

-- Loan 1004
(15, 1004, 1, '2026-06-05', '2026-06-05', 8000, 8000),
(16, 1004, 2, '2026-07-05', '2026-07-06', 8000, 8000),
(17, 1004, 3, '2026-08-05', '2026-08-05', 8000, 8000),

-- Loan 1005
(18, 1005, 1, '2026-09-12', '2026-09-12', 12000, 12000),
(19, 1005, 2, '2026-10-12', '2026-10-12', 12000, 12000),
(20, 1005, 3, '2026-11-12', '2026-11-12', 12000, 12000),
(21, 1005, 4, '2026-12-12', NULL, 12000, 0),

-- Loan 1006
(22, 1006, 1, '2026-09-18', '2026-09-18', 7000, 7000),
(23, 1006, 2, '2026-10-18', '2026-10-18', 7000, 7000),
(24, 1006, 3, '2026-11-18', '2026-11-18', 7000, 7000),

-- Loan 1007
(25, 1007, 1, '2026-08-22', '2026-08-22', 18000, 18000),
(26, 1007, 2, '2026-09-22', '2026-09-22', 18000, 18000),
(27, 1007, 3, '2026-10-22', '2026-10-22', 18000, 18000),

-- Loan 1008
(28, 1008, 1, '2026-09-10', '2026-09-10', 12000, 12000),
(29, 1008, 2, '2026-10-10', '2026-10-10', 12000, 12000),
(30, 1008, 3, '2026-11-10', '2026-11-10', 12000, 12000),

-- Loan 1009
(31, 1009, 1, '2026-09-15', '2026-09-15', 16000, 16000),
(32, 1009, 2, '2026-10-15', '2026-10-15', 16000, 16000),
(33, 1009, 3, '2026-11-15', '2026-11-15', 16000, 16000),

-- Loan 1010
(34, 1010, 1, '2026-01-20', '2026-01-20', 14000, 14000),
(35, 1010, 2, '2026-12-20', NULL, 14000, 0),

-- Loan 1011
(36, 1011, 1, '2026-09-05', '2026-09-05', 5000, 5000),
(37, 1011, 2, '2026-10-05', '2026-10-05', 5000, 5000),
(38, 1011, 3, '2026-11-05', '2026-11-05', 5000, 5000);


--verfiying whether the datas are inserted
SELECT * FROM Customers;

SELECT * FROM Branches;

SELECT * FROM Loans;

SELECT * FROM LoanParties;

SELECT * FROM Repayments;

--1.Solve ten questions including loans overdue by more than three instalments,
--customers with loans in more than one branch, guarantors who are also borrowers (self join) and branches with no loans.

--Find loans overdue by more than three instalments
SELECT
    LoanID,
    COUNT(*) AS OverdueInstalments
FROM Repayments
WHERE DueDate < CAST(GETDATE() AS DATE)
  AND AmountPaid < AmountDue
GROUP BY LoanID
HAVING COUNT(*) > 3;

--Find customers who have taken loans from more than one branch
SELECT
    C.CustomerID,
    C.CustomerName,
    COUNT(DISTINCT L.BranchID) AS TotalBranches
FROM Customers C
INNER JOIN LoanParties LP
    ON C.CustomerID = LP.CustomerID
INNER JOIN Loans L
    ON LP.LoanID = L.LoanID
WHERE LP.Role = 'BORROWER'
GROUP BY C.CustomerID, C.CustomerName
HAVING COUNT(DISTINCT L.BranchID) > 1;

--Find customers who are both borrowers and guarantors.
--selfjoin
SELECT DISTINCT
    C.CustomerID,
    C.CustomerName
FROM LoanParties G
INNER JOIN LoanParties B
    ON G.CustomerID = B.CustomerID
INNER JOIN Customers C
    ON C.CustomerID = G.CustomerID
WHERE G.Role = 'GUARANTOR'
  AND B.Role = 'BORROWER';

--Find branches that have not issued any loans.
SELECT
    B.BranchID,
    B.BranchName,
    B.Location
FROM Branches B
LEFT JOIN Loans L
    ON B.BranchID = L.BranchID
WHERE L.LoanID IS NULL;

--Find the total loan amount issued by each branch.
SELECT
    B.BranchID,
    B.BranchName,
    SUM(L.LoanAmount) AS TotalLoanAmount
FROM Branches B
LEFT JOIN Loans L
    ON B.BranchID = L.BranchID
GROUP BY B.BranchID, B.BranchName;

--Find loans that have an outstanding repayment balance.
SELECT
    LoanID,
    SUM(AmountDue) AS TotalAmountDue,
    SUM(AmountPaid) AS TotalAmountPaid,
    SUM(AmountDue - AmountPaid) AS OutstandingAmount
FROM Repayments
GROUP BY LoanID
HAVING SUM(AmountDue - AmountPaid) > 0;

--Find customers who have taken more than one loan.
SELECT
    C.CustomerID,
    C.CustomerName,
    COUNT(LP.LoanID) AS TotalLoans
FROM Customers C
INNER JOIN LoanParties LP
    ON C.CustomerID = LP.CustomerID
WHERE LP.Role = 'BORROWER'
GROUP BY C.CustomerID, C.CustomerName
HAVING COUNT(LP.LoanID) > 1;

--Find customers who have guaranteed more than one loan.
SELECT
    C.CustomerID,
    C.CustomerName,
    COUNT(LP.LoanID) AS TotalGuaranteedLoans
FROM Customers C
INNER JOIN LoanParties LP
    ON C.CustomerID = LP.CustomerID
WHERE LP.Role = 'GUARANTOR'
GROUP BY C.CustomerID, C.CustomerName
HAVING COUNT(LP.LoanID) > 1;

--Find loans whose loan amount is greater than ₹500,000.
SELECT
    LoanID,
    BranchID,
    LoanAmount,
    LoanDate,
    InterestRate
FROM Loans
WHERE LoanAmount > 500000;

--Display loan details along with the borrower's name and branch name.

select * from loans
select* from loanparties
select*from customers
select*from branches
SELECT
    L.LoanID,
    C.CustomerID,
    C.CustomerName,
    B.BranchName,
    L.LoanAmount,
    L.LoanDate,
    L.LoanStatus
FROM Loans L
INNER JOIN LoanParties LP
    ON L.LoanID = LP.LoanID
INNER JOIN Customers C
    ON LP.CustomerID = C.CustomerID
INNER JOIN Branches B
    ON L.BranchID = B.BranchID
WHERE LP.Role = 'BORROWER';



--Task 2: subqueries
--Find customers whose loan exposure exceeds the average loan amount of their branch.
SELECT
    C.CustomerID,
    C.CustomerName,
    L.LoanID,
    L.BranchID,
    L.LoanAmount
FROM Customers C
INNER JOIN LoanParties LP
    ON C.CustomerID = LP.CustomerID
INNER JOIN Loans L
    ON LP.LoanID = L.LoanID
WHERE LP.Role = 'BORROWER'
  AND L.LoanAmount >
      (
          SELECT AVG(L2.LoanAmount)
          FROM Loans L2
          WHERE L2.BranchID = L.BranchID
      );


--Find customers who have loans but have not made any recent repayments.

SELECT
    C.CustomerID,
    C.CustomerName
FROM Customers C
WHERE EXISTS
(
    SELECT 1
    FROM LoanParties LP
    WHERE LP.CustomerID = C.CustomerID
      AND LP.Role = 'BORROWER'
)
AND NOT EXISTS
(
    SELECT 1
    FROM LoanParties LP
    INNER JOIN Repayments R
        ON LP.LoanID = R.LoanID
    WHERE LP.CustomerID = C.CustomerID
      AND LP.Role = 'BORROWER'
      AND R.PaymentDate >= DATEADD(DAY, -90, '2026-11-18')
      AND R.PaymentDate <= '2026-11-18'
);

--Task3:Window Functions
--Display the running repayment total for each loan.
SELECT
    LoanID,
    InstalmentNumber,
    PaymentDate,
    AmountPaid,
    SUM(AmountPaid) OVER
    (
        PARTITION BY LoanID
        ORDER BY InstalmentNumber
    ) AS RunningTotal
FROM Repayments
ORDER BY LoanID, InstalmentNumber;

--Display the previous and next instalment dates and calculate the gap between instalments.
SELECT
    LoanID,
    InstalmentNumber,
    DueDate,

    LAG(DueDate) OVER
    (
        PARTITION BY LoanID
        ORDER BY InstalmentNumber
    ) AS PreviousInstalmentDate,

    LEAD(DueDate) OVER
    (
        PARTITION BY LoanID
        ORDER BY InstalmentNumber
    ) AS NextInstalmentDate

FROM Repayments
ORDER BY LoanID, InstalmentNumber;

--Task 4 – FIRST_VALUE() and Moving Average.
--Display each customer's first loan date alongside every loan
SELECT
    C.CustomerID,
    C.CustomerName,
    L.LoanID,
    L.LoanDate,

    FIRST_VALUE(L.LoanDate) OVER
    (
        PARTITION BY C.CustomerID
        ORDER BY L.LoanDate
    ) AS FirstLoanDate

FROM Customers C
INNER JOIN LoanParties LP
    ON C.CustomerID = LP.CustomerID
INNER JOIN Loans L
    ON LP.LoanID = L.LoanID

WHERE LP.Role = 'BORROWER'
ORDER BY C.CustomerID, L.LoanDate;

--moving average  (new)
SELECT
    LoanID,
    InstalmentNumber,
    AmountPaid,
    AVG(AmountPaid) OVER
    (
        PARTITION BY LoanID
        ORDER BY InstalmentNumber
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS MovingAverage
FROM Repayments
ORDER BY LoanID, InstalmentNumber;




--recursive cte

WITH GuarantorChain AS
(
    -- Anchor query: Find the first guarantor
    SELECT
        B.PartyID AS BorrowerPartyID,
        B.LoanID,
        B.CustomerID AS BorrowerID,
        BC.CustomerName AS BorrowerName,
        G.CustomerID AS GuarantorID,
        GC.CustomerName AS GuarantorName,
        1 AS ChainLevel
    FROM LoanParties B
    INNER JOIN LoanParties G
        ON G.RelatedPartyID = B.PartyID
    INNER JOIN Customers BC
        ON B.CustomerID = BC.CustomerID
    INNER JOIN Customers GC
        ON G.CustomerID = GC.CustomerID
    WHERE B.Role = 'BORROWER'
      AND G.Role = 'GUARANTOR'
      AND B.LoanID = 1001

    UNION ALL

    -- Recursive query: Find the next guarantor
    SELECT
        NB.PartyID,
        NB.LoanID,
        NB.CustomerID,
        NBC.CustomerName,
        NG.CustomerID,
        NGC.CustomerName,
        C.ChainLevel + 1
    FROM GuarantorChain C
    INNER JOIN LoanParties NB
        ON NB.CustomerID = C.GuarantorID
    INNER JOIN LoanParties NG
        ON NG.RelatedPartyID = NB.PartyID
    INNER JOIN Customers NBC
        ON NB.CustomerID = NBC.CustomerID
    INNER JOIN Customers NGC
        ON NG.CustomerID = NGC.CustomerID
    WHERE NB.Role = 'BORROWER'
      AND NG.Role = 'GUARANTOR'
      AND C.ChainLevel < 8
)
SELECT
    ChainLevel,
    LoanID,
    BorrowerName,
    GuarantorName
FROM GuarantorChain
ORDER BY ChainLevel;
