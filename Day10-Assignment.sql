-- TASK 1: CREATE ACCOUNT TRANSACTION TABLE
-- creating additional tables with day5-assignment-bankmanagementdb
CREATE TABLE AccountTransaction
(
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountNo BIGINT NOT NULL,
    TransactionType VARCHAR(20) NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    TransactionDate DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (AccountNo)
        REFERENCES BankAccount(AccountNo)
);

-- TASK 2: CREATE TRANSACTION AUDIT TABLE

CREATE TABLE TransactionAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT,
    AccountNo BIGINT,
    ActionType VARCHAR(20),
    OldAmount DECIMAL(15,2),
    NewAmount DECIMAL(15,2),
    AuditDate DATETIME DEFAULT GETDATE()
);
SELECT * FROM AccountTransaction;

SELECT * FROM TransactionAudit;

-- Insert sample transactions

INSERT INTO AccountTransaction
(AccountNo, TransactionType, Amount)
VALUES
(1001, 'Deposit', 5000),
(1002, 'Withdrawal', 2000),
(1003, 'Deposit', 3000),
(1004, 'Withdrawal', 1500),
(1005, 'Deposit', 10000),
(1006, 'Withdrawal', 5000),
(1007, 'Deposit', 2500),
(1008, 'Withdrawal', 1000),
(1009, 'Deposit', 4000),
(1010, 'Withdrawal', 3000);

CREATE TRIGGER trg_Transaction_Insert
ON AccountTransaction
AFTER INSERT
AS
BEGIN
    INSERT INTO TransactionAudit
    (
        TransactionID,
        AccountNo,
        ActionType,
        OldAmount,
        NewAmount
    )
    SELECT
        TransactionID,
        AccountNo,
        'INSERT',
        NULL,
        Amount
    FROM inserted;
END;

--testing the trigger
INSERT INTO AccountTransaction
(AccountNo, TransactionType, Amount)
VALUES
(1001, 'Deposit', 2000);

SELECT * FROM TransactionAudit;

--update
CREATE TRIGGER trg_Transaction_Update
ON AccountTransaction
AFTER UPDATE
AS
BEGIN
    INSERT INTO TransactionAudit
    (
        TransactionID,
        AccountNo,
        ActionType,
        OldAmount,
        NewAmount
    )
    SELECT
        i.TransactionID,
        i.AccountNo,
        'UPDATE',
        d.Amount,
        i.Amount
    FROM inserted i
    INNER JOIN deleted d
        ON i.TransactionID = d.TransactionID;
END;

--testing
UPDATE AccountTransaction
SET Amount = 3500
WHERE TransactionID = 11;

SELECT * FROM TransactionAudit;

--delete
CREATE TRIGGER trg_Transaction_Delete
ON AccountTransaction
AFTER DELETE
AS
BEGIN
    INSERT INTO TransactionAudit
    (
        TransactionID,
        AccountNo,
        ActionType,
        OldAmount,
        NewAmount
    )
    SELECT
        TransactionID,
        AccountNo,
        'DELETE',
        Amount,
        NULL
    FROM deleted;
END;

--testing
DELETE FROM AccountTransaction
WHERE TransactionID = 11;

SELECT * FROM TransactionAudit
ORDER BY AuditID;

--task 2
CREATE VIEW SavingsAccountView
AS
SELECT
    B.AccountNo,
    C.CustomerName,
    AT.AccountTypeName,
    B.Balance
FROM BankAccount B
INNER JOIN Customer C
    ON B.CustomerID = C.CustomerID
INNER JOIN AccountType AT
    ON B.AccountTypeID = AT.AccountTypeID
WHERE AT.AccountTypeName = 'Savings';

--testing
SELECT * FROM SavingsAccountView;

--
CREATE TRIGGER trg_PreventNegativeBalance
ON SavingsAccountView
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE Balance < 0
    )
    BEGIN
        THROW 50001,
        'Savings account balance cannot be negative.',
        1;
    END;

    UPDATE B
    SET B.Balance = I.Balance
    FROM BankAccount B
    INNER JOIN inserted I
        ON B.AccountNo = I.AccountNo;
END;

--testing
--valid update
UPDATE SavingsAccountView
SET Balance = 55000
WHERE AccountNo = 1001;

SELECT * FROM SavingsAccountView
WHERE AccountNo = 1001;

--invalid update
UPDATE SavingsAccountView
SET Balance = -5000
WHERE AccountNo = 1001;

--balance remains unchanged
SELECT AccountNo, Balance
FROM BankAccount
WHERE AccountNo = 1001;