
--2.Create the tables with appropriate data types (DECIMAL for money), constraints and cascading rules; store KYC details in a column of the native JSON type and validate it with ISJSON
CREATE TABLE Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Address VARCHAR(250) NOT NULL
);
CREATE TABLE AccountType (
    AccountTypeID INT IDENTITY(1,1) PRIMARY KEY,
    AccountTypeName VARCHAR(50) UNIQUE NOT NULL
);
CREATE TABLE Branch (
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL
);
CREATE TABLE RelationshipManager (
    ManagerID INT IDENTITY(1,1) PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL
);
CREATE TABLE BankAccount (
    AccountNo BIGINT PRIMARY KEY,

    CustomerID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,

    Balance DECIMAL(15,2) NOT NULL
        CHECK (Balance >= 0),

    KYCDetails NVARCHAR(MAX) NOT NULL
        CHECK (ISJSON(KYCDetails) = 1),

    OpenedDate DATE NOT NULL,

    CONSTRAINT FK_BankAccount_Customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
        ON DELETE CASCADE,

    CONSTRAINT FK_BankAccount_AccountType
        FOREIGN KEY (AccountTypeID)
        REFERENCES AccountType(AccountTypeID),

    CONSTRAINT FK_BankAccount_Branch
        FOREIGN KEY (BranchID)
        REFERENCES Branch(BranchID),

    CONSTRAINT FK_BankAccount_Manager
        FOREIGN KEY (ManagerID)
        REFERENCES RelationshipManager(ManagerID)
);

INSERT INTO Customer (CustomerName, Address)
VALUES
('John Mathew', 'Chennai'),
('Mary Joseph', 'Coimbatore'),
('David Kumar', 'Erode'),
('Sarah Williams', 'Salem'),
('Robert Paul', 'Chennai'),
('Jennifer Roy', 'Tiruppur'),
('Michael Raj', 'Salem'),
('Priya Sharma', 'Chennai'),
('Anitha Devi', 'Erode'),
('Karthik Raman', 'Tiruppur');

INSERT INTO AccountType (AccountTypeName)
VALUES
('Savings'),
('Current'),
('Fixed Deposit');

INSERT INTO Branch (BranchName)
VALUES
('Chennai Main'),
('Coimbatore Main'),
('Erode Branch'),
('Salem Main'),
('Tiruppur Branch');

INSERT INTO RelationshipManager (ManagerName)
VALUES
('David'),
('Peter'),
('Alex');

INSERT INTO BankAccount
(
    AccountNo,
    CustomerID,
    AccountTypeID,
    BranchID,
    ManagerID,
    Balance,
    KYCDetails,
    OpenedDate
)
VALUES
(1001, 1, 1, 1, 1, 50000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-01-15'),

(1002, 2, 2, 2, 2, 75000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-03-10'),

(1003, 1, 2, 1, 1, 30000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Pending"}',
 '2026-07-20'),

(1004, 3, 1, 3, 3, 90000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-08-15'),

(1005, 4, 1, 4, 2, 150000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-09-05'),

(1006, 5, 3, 1, 1, 200000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-02-12'),

(1007, 2, 1, 2, 2, 45000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-04-18'),

(1008, 6, 2, 5, 3, 85000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Pending"}',
 '2026-05-22'),

(1009, 7, 1, 4, 2, 60000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-06-10'),

(1010, 8, 2, 1, 1, 120000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-07-05'),

(1011, 5, 1, 1, 1, 35000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-08-12'),

(1012, 9, 3, 3, 3, 250000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-09-15'),

(1013, 7, 2, 4, 2, 40000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Pending"}',
 '2026-10-01'),

(1014, 10, 1, 5, 3, 95000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-10-10'),

(1015, 8, 3, 1, 1, 180000.00,
 N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
 '2026-10-15');

 -- checking whether all datas are there in the table
 SELECT * FROM Customer;
 select * from AccountType;
 select * from Branch;
 select * from RelationshipManager;
 select * from BankAccount;

-- checking the count of each records
 SELECT COUNT(*) AS CustomerCount FROM Customer;

SELECT COUNT(*) AS AccountTypeCount FROM AccountType;

SELECT COUNT(*) AS BranchCount FROM Branch;

SELECT COUNT(*) AS ManagerCount FROM RelationshipManager;

SELECT COUNT(*) AS AccountCount FROM BankAccount;

--checking whether foreign keys work correctly
SELECT
    BA.AccountNo,
    C.CustomerName,
    AT.AccountTypeName,
    B.BranchName,
    RM.ManagerName,
    BA.Balance,
    BA.OpenedDate
FROM BankAccount BA
INNER JOIN Customer C
    ON BA.CustomerID = C.CustomerID
INNER JOIN AccountType AT
    ON BA.AccountTypeID = AT.AccountTypeID
INNER JOIN Branch B
    ON BA.BranchID = B.BranchID
INNER JOIN RelationshipManager RM
    ON BA.ManagerID = RM.ManagerID;


CREATE TABLE TestAccounts (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100),
    Balance DECIMAL(15,2)
);

INSERT INTO TestAccounts (CustomerName, Balance)
VALUES
('John', 50000),
('Mary', 75000),
('David', 90000),
('Sarah', 120000),
('Robert', 65000),
('Jennifer', 85000),
('Michael', 60000),
('Priya', 150000),
('Anitha', 95000),
('Karthik', 110000);

-- creating testtable to know the diff between drop truncate delete
SELECT * FROM TestAccounts;


--3.Differentiate DROP, TRUNCATE and DELETE by running each on a test table and recording the effect on IDENTITY values and rollback

--checking identity with delete,truncate and drop
-- checking delete
DELETE FROM TestAccounts
WHERE ID IN (2, 5);
--2nd and 5th record has been deleted 

INSERT INTO TestAccounts (CustomerName, Balance)
VALUES ('Roshini', 130000);

-- here even after deleting after adding the record Roshini the id is 11 , identity does not get affected 
-- checking truncate
TRUNCATE TABLE TestAccounts;
select * from testaccounts;
-- now content has been deleted but the structure remains
INSERT INTO TestAccounts (CustomerName, Balance)
VALUES ('Samuel', 80000);
-- here after inserting new record after trucating we can observe that the id starts from 1, that is truncate resets the identity

--checking drop 
DROP TABLE TestAccounts;

SELECT *
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'TestAccounts';
--INFORMATION_SCHEMA.TABLES is a system information view in SQL Server.
-- It provides information about the tables and views available in the current database.
-- now rows returned after doing drop operation on the table 


--DELETE Does not reset the IDENTITY counter. The next inserted record continues from the previous counter value.
--TRUNCATE	Resets the IDENTITY counter to its original seed value.
--DROP Removes the entire table, including its IDENTITY property. If the table is recreated, the IDENTITY starts from its newly defined seed value.




--checking rollback with delete , truncate and drop
CREATE TABLE TestAccounts (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100),
    Balance DECIMAL(15,2)
);

INSERT INTO TestAccounts (CustomerName, Balance)
VALUES
('John', 50000),
('Mary', 75000),
('David', 90000),
('Sarah', 120000),
('Robert', 65000);

--delete
SELECT * FROM TestAccounts;

BEGIN TRANSACTION;

DELETE FROM TestAccounts;

SELECT * FROM TestAccounts;

ROLLBACK TRANSACTION;

SELECT * FROM TestAccounts;

--truncate
BEGIN TRANSACTION;

TRUNCATE TABLE TestAccounts;

SELECT * FROM TestAccounts;

ROLLBACK TRANSACTION;

SELECT * FROM TestAccounts;
--Although TRUNCATE resets the IDENTITY counter, when the TRUNCATE is rolled back, the original records and IDENTITY state are restored.

--drop 
BEGIN TRANSACTION;

DROP TABLE TestAccounts;

SELECT *
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'TestAccounts';

ROLLBACK TRANSACTION;

SELECT *
FROM TestAccounts;
--DELETE	Yes	Deleted records are restored.
--TRUNCATE	Yes	Deleted records are restored, and the previous IDENTITY state is restored.
--DROP	Yes	The dropped table, its structure, and its records are restored.


--4.Insert, update and delete records using the OUTPUT clause to capture the deleted rows into an archive table.

CREATE TABLE BankAccountArchive (
    ArchiveID INT IDENTITY(1,1) PRIMARY KEY,
    AccountNo BIGINT NOT NULL,
    CustomerID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,
    Balance DECIMAL(15,2) NOT NULL,
    KYCDetails NVARCHAR(MAX) NOT NULL,
    OpenedDate DATE NOT NULL,
    ArchivedDate DATETIME2 DEFAULT SYSDATETIME()
);

SELECT * FROM BankAccountArchive;

--insert
INSERT INTO BankAccount (
    AccountNo,
    CustomerID,
    AccountTypeID,
    BranchID,
    ManagerID,
    Balance,
    KYCDetails,
    OpenedDate
)
OUTPUT
    INSERTED.AccountNo,
    INSERTED.CustomerID,
    INSERTED.Balance
VALUES (
    1016,
    1,
    1,
    1,
    1,
    65000,
    N'{"AadhaarStatus":"Verified","PANStatus":"Verified"}',
    '2026-11-17'
);

select * from bankaccount;

--update
UPDATE BankAccount
SET Balance = 70000
OUTPUT
    DELETED.Balance AS OldBalance,
    INSERTED.Balance AS NewBalance
WHERE AccountNo = 1016;

--delete
DELETE FROM BankAccount
OUTPUT
    DELETED.AccountNo,
    DELETED.CustomerID,
    DELETED.AccountTypeID,
    DELETED.BranchID,
    DELETED.ManagerID,
    DELETED.Balance,
    DELETED.KYCDetails,
    DELETED.OpenedDate
INTO BankAccountArchive (
    AccountNo,
    CustomerID,
    AccountTypeID,
    BranchID,
    ManagerID,
    Balance,
    KYCDetails,
    OpenedDate
)
WHERE AccountNo = 1016;

SELECT * 
FROM BankAccount
WHERE AccountNo = 1016;

SELECT *
FROM BankAccountArchive;

--Created BankAccountArchive to store deleted account records.
--Used OUTPUT INSERTED to capture newly inserted account details.
--Used OUTPUT DELETED and INSERTED to capture old and updated values during UPDATE.
--Used OUTPUT DELETED INTO to store deleted account details in the archive table.


--5.Use WHERE with AND, OR, IN, BETWEEN and LIKE to retrieve accounts opened in the last quarter with a balance above a threshold; 
--use column and table aliases.

--where condition
SELECT *
FROM BankAccount
WHERE Balance > 50000;

--and condition
SELECT *
FROM BankAccount
WHERE Balance > 50000
AND BranchID = 1;

--or condition
SELECT *
FROM BankAccount
WHERE BranchID = 1
OR BranchID = 4;

--in condition
SELECT *
FROM BankAccount
WHERE BranchID IN (1, 4);

--between condition
SELECT *
FROM BankAccount
WHERE Balance BETWEEN 50000 AND 100000;

--like condition
SELECT
    BA.AccountNo,
    C.CustomerName,
    BA.Balance
FROM BankAccount BA
INNER JOIN Customer C
    ON BA.CustomerID = C.CustomerID
WHERE C.CustomerName LIKE 'M%';

--Retrieve accounts opened in the last quarter
SELECT
    BA.AccountNo AS [Account Number],
    C.CustomerName AS [Customer Name],
    AT.AccountTypeName AS [Account Type],
    B.BranchName AS [Branch Name],
    BA.Balance AS [Account Balance],
    BA.OpenedDate AS [Date Opened]
FROM BankAccount BA
INNER JOIN Customer C
    ON BA.CustomerID = C.CustomerID
INNER JOIN AccountType AT
    ON BA.AccountTypeID = AT.AccountTypeID
INNER JOIN Branch B
    ON BA.BranchID = B.BranchID
WHERE BA.OpenedDate BETWEEN '2026-07-01' AND '2026-09-30'
AND BA.Balance > 50000;