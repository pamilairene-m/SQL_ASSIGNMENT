# SQL SERVER – WINDOW FUNCTIONS AND RECURSIVE CTE

# PART 1: WINDOW FUNCTIONS

## What is a Window Function?

A Window Function performs calculations across a set of related rows without combining those rows into a single row.

Unlike GROUP BY, Window Functions preserve individual records.

### Difference between GROUP BY and Window Functions

Consider the following Repayments table:

| LoanID | InstalmentNumber | AmountPaid |
|--------|------------------|------------|
| 1001   | 1                | 15000      |
| 1001   | 2                | 15000      |
| 1001   | 3                | 15000      |
| 1002   | 1                | 10000      |
| 1002   | 2                | 10000      |

### Using GROUP BY

```sql
SELECT
    LoanID,
    SUM(AmountPaid) AS TotalPaid
FROM Repayments
GROUP BY LoanID;
```

Output:

| LoanID | TotalPaid |
|--------|-----------|
| 1001   | 45000     |
| 1002   | 20000     |

GROUP BY combines multiple records into one row for each group.

### Using a Window Function

```sql
SELECT
    LoanID,
    InstalmentNumber,
    AmountPaid,
    SUM(AmountPaid) OVER
    (
        PARTITION BY LoanID
    ) AS TotalPaid
FROM Repayments;
```

Output:

| LoanID | InstalmentNumber | AmountPaid | TotalPaid |
|--------|------------------|------------|-----------|
| 1001   | 1                | 15000      | 45000     |
| 1001   | 2                | 15000      | 45000     |
| 1001   | 3                | 15000      | 45000     |
| 1002   | 1                | 10000      | 20000     |
| 1002   | 2                | 10000      | 20000     |

Notice that every individual record is retained.

This is the main difference:

- GROUP BY reduces multiple rows into one row per group.
- Window Functions perform calculations while retaining individual rows.

---

# QUERY 1: RUNNING REPAYMENT TOTAL FOR EACH LOAN

### Requirement

Display the running repayment total for each loan.

### SQL Query

```sql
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
```

### Step-by-Step Explanation

#### Step 1: FROM

```sql
FROM Repayments
```

We are retrieving information from the Repayments table.

This table contains:

- LoanID
- InstalmentNumber
- PaymentDate
- AmountPaid

#### Step 2: SUM() OVER()

```sql
SUM(AmountPaid) OVER (...)
```

Normally, SUM() calculates the total amount.

But when we use SUM() with OVER(), it becomes a Window Aggregate Function.

It calculates the total for every row without removing individual records.

#### Step 3: PARTITION BY

```sql
PARTITION BY LoanID
```

PARTITION BY divides the records into separate groups based on LoanID.

For example:

Partition 1:

| LoanID | InstalmentNumber | AmountPaid |
|--------|------------------|------------|
| 1001   | 1                | 15000      |
| 1001   | 2                | 15000      |
| 1001   | 3                | 15000      |
| 1001   | 4                | 0          |

Partition 2:

| LoanID | InstalmentNumber | AmountPaid |
|--------|------------------|------------|
| 1002   | 1                | 10000      |
| 1002   | 2                | 10000      |
| 1002   | 3                | 10000      |

Why do we use PARTITION BY LoanID?

Because we want to calculate the running total separately for each loan.

When a new LoanID starts, the calculation starts again.

#### Step 4: ORDER BY inside OVER()

```sql
ORDER BY InstalmentNumber
```

This determines the order in which the running total is calculated.

For example, Loan 1001:

| InstalmentNumber | AmountPaid |
|------------------|------------|
| 1                | 15000      |
| 2                | 15000      |
| 3                | 15000      |
| 4                | 0          |
| 5                | 0          |

Running Total:

| InstalmentNumber | AmountPaid | RunningTotal |
|------------------|------------|--------------|
| 1                | 15000      | 15000        |
| 2                | 15000      | 30000        |
| 3                | 15000      | 45000        |
| 4                | 0          | 45000        |
| 5                | 0          | 45000        |

Calculation:

Instalment 1:

15000

Instalment 2:

15000 + 15000 = 30000

Instalment 3:

15000 + 15000 + 15000 = 45000

Instalment 4:

15000 + 15000 + 15000 + 0 = 45000

This is called a RUNNING TOTAL.

#### Step 5: Final ORDER BY

```sql
ORDER BY LoanID, InstalmentNumber;
```

This determines the order in which the final result is displayed.

IMPORTANT DIFFERENCE:

- ORDER BY inside OVER() controls the calculation sequence.
- ORDER BY outside OVER() controls the final output order.

### Important Concepts

| Clause | Purpose |
|--------|---------|
| PARTITION BY | Divides records into separate groups |
| ORDER BY inside OVER() | Determines calculation order |
| OVER() | Defines the window of rows |

---

# QUERY 2: LAG() AND LEAD()

### Requirement

Display the previous and next instalment dates for each loan.

Also calculate the gap between instalments.

### SQL Query

```sql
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
```

### Understanding LAG()

LAG() retrieves a value from a previous row.

By default, it retrieves the immediately preceding row.

Example:

| InstalmentNumber | DueDate |
|------------------|---------|
| 1                | Jan 10  |
| 2                | Feb 10  |
| 3                | Mar 10  |
| 4                | Apr 10  |

```sql
LAG(DueDate) OVER
(
    PARTITION BY LoanID
    ORDER BY InstalmentNumber
)
```

Output:

| InstalmentNumber | DueDate | PreviousInstalmentDate |
|------------------|---------|-------------------------|
| 1                | Jan 10  | NULL                    |
| 2                | Feb 10  | Jan 10                  |
| 3                | Mar 10  | Feb 10                  |
| 4                | Apr 10  | Mar 10                  |

Why is the first row NULL?

Because the first instalment does not have a previous instalment.

### Understanding LEAD()

LEAD() retrieves a value from a following row.

By default, it retrieves the immediately succeeding row.

```sql
LEAD(DueDate) OVER
(
    PARTITION BY LoanID
    ORDER BY InstalmentNumber
)
```

Output:

| InstalmentNumber | DueDate | NextInstalmentDate |
|------------------|---------|--------------------|
| 1                | Jan 10  | Feb 10             |
| 2                | Feb 10  | Mar 10             |
| 3                | Mar 10  | Apr 10             |
| 4                | Apr 10  | NULL               |

Why is the last row NULL?

Because the last instalment does not have a next instalment.

### Why PARTITION BY LoanID?

```sql
PARTITION BY LoanID
```

We want to find the previous and next instalment within the same loan.

We should not retrieve the previous instalment from another loan.

### Why ORDER BY InstalmentNumber?

```sql
ORDER BY InstalmentNumber
```

It determines which row is previous and which row is next.

### Difference Between LAG() and LEAD()

| LAG() | LEAD() |
|-------|--------|
| Retrieves previous row | Retrieves next row |
| Looks backward | Looks forward |
| First row usually returns NULL | Last row usually returns NULL |

### Calculating the Gap Between Instalments

The original query displays previous and next instalment dates.

To calculate the difference in days, we can use DATEDIFF().

```sql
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
    ) AS NextInstalmentDate,

    DATEDIFF
    (
        DAY,
        LAG(DueDate) OVER
        (
            PARTITION BY LoanID
            ORDER BY InstalmentNumber
        ),
        DueDate
    ) AS GapFromPrevious

FROM Repayments
ORDER BY LoanID, InstalmentNumber;
```

DATEDIFF():

```sql
DATEDIFF(DAY, PreviousDate, CurrentDate)
```

It calculates the difference between two dates in days.

Example:

| Instalment | PreviousDate | CurrentDate | GapFromPrevious |
|------------|--------------|-------------|-----------------|
| 1          | NULL         | Jan 10      | NULL            |
| 2          | Jan 10       | Feb 10      | 31              |
| 3          | Feb 10       | Mar 10      | 28              |
| 4          | Mar 10       | Apr 10      | 31              |

---

# QUERY 3: FIRST_VALUE()

### Requirement

Display each customer's first loan date alongside every loan.

### SQL Query

```sql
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
```

### Step-by-Step Explanation

#### Step 1: FROM and JOIN

```sql
FROM Customers C

INNER JOIN LoanParties LP
    ON C.CustomerID = LP.CustomerID

INNER JOIN Loans L
    ON LP.LoanID = L.LoanID
```

We need three tables.

Customers:

Contains customer information.

LoanParties:

Connects customers with loans and identifies their roles.

Loans:

Contains loan dates.

Therefore, we join these three tables.

#### Step 2: WHERE

```sql
WHERE LP.Role = 'BORROWER'
```

LoanParties contains both borrowers and guarantors.

But we only want loans taken by customers.

Therefore, we filter borrower records.

#### Step 3: FIRST_VALUE()

```sql
FIRST_VALUE(L.LoanDate) OVER (...)
```

FIRST_VALUE() retrieves the first value from the ordered window.

#### Step 4: PARTITION BY

```sql
PARTITION BY C.CustomerID
```

This creates a separate partition for every customer.

For example:

- Arun's loans form one partition.
- Priya's loans form another partition.
- Rahul's loans form another partition.

#### Step 5: ORDER BY

```sql
ORDER BY L.LoanDate
```

It arranges the loans in ascending date order.

The earliest loan date becomes the first value.

### Example

Suppose Arun has two loans:

| CustomerName | LoanID | LoanDate |
|--------------|--------|----------|
| Arun Kumar   | 1001   | 2025-01-10 |
| Arun Kumar   | 1006   | 2025-06-18 |

Output:

| CustomerName | LoanID | LoanDate | FirstLoanDate |
|--------------|--------|----------|---------------|
| Arun Kumar   | 1001   | 2025-01-10 | 2025-01-10 |
| Arun Kumar   | 1006   | 2025-06-18 | 2025-01-10 |

Notice that the first loan date is repeated for every loan belonging to Arun.

### Difference Between MIN() and FIRST_VALUE()

MIN() returns the minimum value in a group or window.

FIRST_VALUE() returns the first value according to the ordering specified inside OVER().

The important advantage of FIRST_VALUE() is that it can display the first value alongside every individual record.

---

# QUERY 4: MOVING AVERAGE

### Requirement

Calculate the moving average of repayment amounts for each loan.

### SQL Query

```sql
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
```

### What is a Moving Average?

A moving average calculates the average of a fixed number of consecutive rows.

In our query, we calculate the average using:

- Two previous instalments.
- The current instalment.

Therefore, we consider a maximum of three rows at a time.

### Step-by-Step Explanation

#### Step 1: AVG() OVER()

```sql
AVG(AmountPaid) OVER (...)
```

AVG() calculates the average repayment amount.

Because we use OVER(), the result is calculated for every row.

#### Step 2: PARTITION BY

```sql
PARTITION BY LoanID
```

This divides the records loan-wise.

Each loan has its own moving average calculation.

When a new LoanID starts, the calculation starts again.

#### Step 3: ORDER BY

```sql
ORDER BY InstalmentNumber
```

This arranges the instalments in ascending order.

We need this because the moving average should be calculated based on instalment sequence.

#### Step 4: ROWS BETWEEN

```sql
ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
```

This is called a WINDOW FRAME.

Let's understand each word:

ROWS:

We are specifying the number of physical rows to include.

2 PRECEDING:

Include the two rows immediately before the current row.

CURRENT ROW:

Include the current row.

Therefore:

ROWS BETWEEN 2 PRECEDING AND CURRENT ROW

Means:

Two previous rows + Current row.

### Example

Suppose Loan 1001 has these payments:

| InstalmentNumber | AmountPaid |
|------------------|------------|
| 1                | 15000      |
| 2                | 15000      |
| 3                | 15000      |
| 4                | 0          |
| 5                | 0          |

Moving Average Calculation:

Instalment 1:

Only one row is available.

15000 / 1 = 15000

Instalment 2:

15000 + 15000 = 30000

30000 / 2 = 15000

Instalment 3:

15000 + 15000 + 15000 = 45000

45000 / 3 = 15000

Instalment 4:

15000 + 15000 + 0 = 30000

30000 / 3 = 10000

Instalment 5:

15000 + 0 + 0 = 15000

15000 / 3 = 5000

### Expected Output

| InstalmentNumber | AmountPaid | MovingAverage |
|------------------|------------|---------------|
| 1                | 15000      | 15000         |
| 2                | 15000      | 15000         |
| 3                | 15000      | 15000         |
| 4                | 0          | 10000         |
| 5                | 0          | 5000          |

### Important Concepts

| Window Frame | Meaning |
|--------------|---------|
| 1 PRECEDING | One previous row |
| 2 PRECEDING | Two previous rows |
| CURRENT ROW | Current row |
| 2 FOLLOWING | Two following rows |
| UNBOUNDED PRECEDING | All preceding rows in the partition |
| UNBOUNDED FOLLOWING | All following rows in the partition |

IMPORTANT:

ROWS BETWEEN 2 PRECEDING AND CURRENT ROW includes THREE rows at most.

It does not mean two rows total.

---

# PART 2: COMMON TABLE EXPRESSIONS (CTE)

## What is a CTE?

CTE stands for Common Table Expression.

A CTE is a temporary named result set that we can reference within a single SQL statement.

It is defined using the WITH keyword.

### Basic Syntax

```sql
WITH CTE_Name AS
(
    SELECT
        column1,
        column2
    FROM TableName
)
SELECT *
FROM CTE_Name;
```

### Example

```sql
WITH LoanDetails AS
(
    SELECT
        LoanID,
        LoanAmount
    FROM Loans
)
SELECT *
FROM LoanDetails;
```

Explanation:

1. WITH creates a CTE.
2. LoanDetails is the name of the CTE.
3. The inner SELECT retrieves loan information.
4. The outer SELECT retrieves the result from the CTE.

A CTE makes complex queries easier to organise and understand.

---

# PART 3: RECURSIVE CTE

## What is a Recursive CTE?

A Recursive CTE is a CTE that references itself.

It is used when data has a hierarchical or chain-like relationship.

Examples:

- Employee -> Manager -> Senior Manager.
- Parent -> Child -> Grandchild.
- Category -> Subcategory -> Sub-subcategory.
- Borrower -> Guarantor -> Next Borrower -> Next Guarantor.

In our Bank Loan Management System, we use a Recursive CTE to identify the guarantor chain.

## Understanding the LoanParties Table

Before understanding the query, we must understand the LoanParties table.

| PartyID | LoanID | CustomerID | Role | RelatedPartyID |
|---------|--------|------------|------|----------------|
| 1       | 1001   | 1          | BORROWER | NULL |
| 12      | 1001   | 3          | GUARANTOR | 1 |
| 3       | 1003   | 3          | BORROWER | NULL |
| 14      | 1003   | 4          | GUARANTOR | 3 |
| 4       | 1004   | 4          | BORROWER | NULL |
| 15      | 1004   | 5          | GUARANTOR | 4 |

Understand the relationships:

1. Arun is the borrower of Loan 1001.
2. Rahul is the guarantor of Loan 1001.
3. Rahul is also the borrower of Loan 1003.
4. Sneha is the guarantor of Loan 1003.
5. Sneha is also the borrower of Loan 1004.
6. Karthik is the guarantor of Loan 1004.

Therefore, the guarantor chain is:

Arun -> Rahul -> Sneha -> Karthik

## Understanding RelatedPartyID

This is the most important column in our recursive CTE.

For example:

| PartyID | CustomerID | Role | RelatedPartyID |
|---------|------------|------|----------------|
| 1       | 1          | BORROWER | NULL |
| 12      | 3          | GUARANTOR | 1 |

Here:

Borrower PartyID = 1

Guarantor RelatedPartyID = 1

Therefore:

```sql
G.RelatedPartyID = B.PartyID
```

This condition connects the guarantor with the borrower.

---

# STRUCTURE OF A RECURSIVE CTE

A Recursive CTE has three important parts:

1. Anchor Query.
2. UNION ALL.
3. Recursive Query.

### General Syntax

```sql
WITH CTE_Name AS
(
    -- Anchor Query

    SELECT ...

    UNION ALL

    -- Recursive Query

    SELECT ...
    FROM CTE_Name
    ...
)
SELECT *
FROM CTE_Name;
```

Let's understand each part.

## 1. Anchor Query

The Anchor Query identifies the starting point.

In our example, the starting point is Loan 1001.

It finds the first borrower and the first guarantor.

## 2. UNION ALL

UNION ALL combines:

- The Anchor Query result.
- The Recursive Query result.

It allows the recursive process to build the chain.

UNION ALL retains duplicate rows, unlike UNION.

## 3. Recursive Query

The Recursive Query refers to the CTE itself.

It takes the previous result and finds the next relationship.

The process repeats until no more matching records are found or a stopping condition is reached.

---

# QUERY 5: FIND THE GUARANTOR CHAIN USING RECURSIVE CTE

### Requirement

Find the guarantor chain starting from Loan 1001.

### Complete SQL Query

```sql
WITH GuarantorChain AS
(
    -- ANCHOR QUERY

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

    -- RECURSIVE QUERY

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
```

### STEP-BY-STEP EXPLANATION

## STEP 1: WITH GuarantorChain AS

```sql
WITH GuarantorChain AS
(
```

We are creating a CTE named GuarantorChain.

This CTE will store the borrower-guarantor relationship at each level.

## STEP 2: Understand the Anchor Query

```sql
SELECT
    B.PartyID AS BorrowerPartyID,
    B.LoanID,
    B.CustomerID AS BorrowerID,
    BC.CustomerName AS BorrowerName,
    G.CustomerID AS GuarantorID,
    GC.CustomerName AS GuarantorName,
    1 AS ChainLevel
```

Let's understand the selected columns.

B.PartyID:

The borrower's PartyID.

B.LoanID:

The loan associated with the borrower.

B.CustomerID:

The borrower's CustomerID.

BC.CustomerName:

The borrower's name.

G.CustomerID:

The guarantor's CustomerID.

GC.CustomerName:

The guarantor's name.

1 AS ChainLevel:

We assign the starting level as 1.

Why?

Because the first guarantor relationship is considered Level 1.

## STEP 3: FROM LoanParties B

```sql
FROM LoanParties B
```

We start with the LoanParties table.

B represents borrower records.

## STEP 4: SELF JOIN

```sql
INNER JOIN LoanParties G
    ON G.RelatedPartyID = B.PartyID
```

This is a SELF JOIN.

We are joining LoanParties with itself.

We use two aliases:

- B represents borrower records.
- G represents guarantor records.

Why do we join them?

Because both borrower and guarantor information is stored in the same table.

The condition:

```sql
G.RelatedPartyID = B.PartyID
```

Connects the guarantor with the corresponding borrower.

Example:

Borrower PartyID = 1

Guarantor RelatedPartyID = 1

Therefore, Rahul is identified as Arun's guarantor.

## STEP 5: Join Customers to get borrower name

```sql
INNER JOIN Customers BC
    ON B.CustomerID = BC.CustomerID
```

LoanParties contains CustomerID.

It does not contain CustomerName.

Therefore, we join Customers to retrieve the borrower's name.

## STEP 6: Join Customers to get guarantor name

```sql
INNER JOIN Customers GC
    ON G.CustomerID = GC.CustomerID
```

This retrieves the guarantor's name.

We use two aliases for Customers:

- BC = Borrower Customer.
- GC = Guarantor Customer.

## STEP 7: WHERE conditions

```sql
WHERE B.Role = 'BORROWER'
  AND G.Role = 'GUARANTOR'
  AND B.LoanID = 1001
```

B.Role = 'BORROWER':

We only want borrower records.

G.Role = 'GUARANTOR':

We only want guarantor records.

B.LoanID = 1001:

We start the chain from Loan 1001.

At this point, the Anchor Query identifies:

Arun -> Rahul

ChainLevel = 1.

---

# STEP 8: UNION ALL

```sql
UNION ALL
```

This combines the Anchor Query result with the Recursive Query result.

The recursive query will find the next guarantor relationship.

---

# STEP 9: RECURSIVE QUERY

```sql
SELECT
    NB.PartyID,
    NB.LoanID,
    NB.CustomerID,
    NBC.CustomerName,
    NG.CustomerID,
    NGC.CustomerName,
    C.ChainLevel + 1
```

This retrieves the next borrower and the next guarantor.

Notice:

```sql
C.ChainLevel + 1
```

The chain level increases by one for every recursive iteration.

For example:

- Anchor Query = Level 1.
- First recursive iteration = Level 2.
- Second recursive iteration = Level 3.
- Third recursive iteration = Level 4.

---

# STEP 10: FROM GuarantorChain C

```sql
FROM GuarantorChain C
```

This is the most important part of a Recursive CTE.

We are referencing the same CTE that we created earlier.

The CTE contains the result from the previous iteration.

The recursive query uses that result to find the next relationship.

## STEP 11: Find whether the previous guarantor is a borrower

```sql
INNER JOIN LoanParties NB
    ON NB.CustomerID = C.GuarantorID
```

This is the most important condition in the recursive query.

It checks whether the previous guarantor is also a borrower.

Example:

Previous guarantor:

Rahul (CustomerID = 3)

Now SQL searches LoanParties for:

```sql
NB.CustomerID = 3
```

It finds Rahul's borrower record for Loan 1003.

Therefore, Rahul becomes the next borrower in the chain.

## STEP 12: Find the next guarantor

```sql
INNER JOIN LoanParties NG
    ON NG.RelatedPartyID = NB.PartyID
```

Now we find the guarantor associated with Rahul's borrower record.

Rahul's borrower PartyID = 3.

Sneha's guarantor RelatedPartyID = 3.

Therefore, Sneha becomes the next guarantor.

## STEP 13: Get the next borrower's name

```sql
INNER JOIN Customers NBC
    ON NB.CustomerID = NBC.CustomerID
```

This retrieves the next borrower's name.

## STEP 14: Get the next guarantor's name

```sql
INNER JOIN Customers NGC
    ON NG.CustomerID = NGC.CustomerID
```

This retrieves the next guarantor's name.

## STEP 15: Increase ChainLevel

```sql
C.ChainLevel + 1
```

The chain level increases by one.

For example:

| ChainLevel | Borrower | Guarantor |
|------------|----------|-----------|
| 1          | Arun     | Rahul     |
| 2          | Rahul    | Sneha     |
| 3          | Sneha    | Karthik   |

## STEP 16: WHERE conditions

```sql
WHERE NB.Role = 'BORROWER'
  AND NG.Role = 'GUARANTOR'
  AND C.ChainLevel < 8
```

NB.Role = 'BORROWER':

The previous guarantor must also be a borrower.

NG.Role = 'GUARANTOR':

We must find the next guarantor.

C.ChainLevel < 8:

This limits the recursion to a maximum of eight generated levels.

The condition prevents the query from continuing indefinitely through a chain.

---

# HOW RECURSION WORKS STEP BY STEP

Let's understand the complete process.

### Anchor Query

Loan 1001:

Arun -> Rahul

ChainLevel = 1.

### First Recursive Iteration

The previous guarantor is Rahul.

Is Rahul also a borrower?

Yes, Rahul borrowed Loan 1003.

Who guaranteed Rahul's loan?

Sneha.

Result:

Rahul -> Sneha

ChainLevel = 2.

### Second Recursive Iteration

The previous guarantor is Sneha.

Is Sneha also a borrower?

Yes, Sneha borrowed Loan 1004.

Who guaranteed Sneha's loan?

Karthik.

Result:

Sneha -> Karthik

ChainLevel = 3.

### Third Recursive Iteration

The previous guarantor is Karthik.

Is Karthik also a borrower?

Yes, Karthik borrowed Loan 1005.

Who guaranteed Karthik's loan?

Divya.

Result:

Karthik -> Divya

ChainLevel = 4.

The same process continues until there are no more matching borrower-guarantor relationships or the recursion limit is reached.

### Guarantor Chain

| Level | Borrower | Guarantor |
|-------|----------|-----------|
| 1     | Arun Kumar | Rahul Raj |
| 2     | Rahul Raj | Sneha Devi |
| 3     | Sneha Devi | Karthik M |
| 4     | Karthik M | Divya S |
| 5     | Divya S | Vijay Kumar |
| 6     | Vijay Kumar | Meena R |
| 7     | Meena R | Priya Sharma |
| 8     | Priya Sharma | Anitha K |

IMPORTANT:

Priya has two borrower records, for Loans 1002 and 1011.

Therefore, the recursive query can generate two rows at Level 8, both representing Priya -> Anitha through different loans.

---

# DIFFERENCE BETWEEN NORMAL CTE AND RECURSIVE CTE

| Normal CTE | Recursive CTE |
|------------|---------------|
| Does not reference itself | References itself |
| Executes its defined query | Repeats the recursive member |
| Used to simplify complex queries | Used for hierarchical or chain-like data |
| No recursive processing | Continues until no matching rows or a stopping condition |

---

# FINAL REVISION: IMPORTANT CONCEPTS

## WINDOW FUNCTIONS

| Function | Purpose |
|----------|---------|
| SUM() OVER() | Calculate totals without collapsing rows |
| AVG() OVER() | Calculate averages without collapsing rows |
| FIRST_VALUE() | Retrieve the first value in a window |
| LAG() | Retrieve the previous row's value |
| LEAD() | Retrieve the next row's value |
| PARTITION BY | Divide records into separate windows |
| ORDER BY inside OVER() | Determine the order of window calculations |
| ROWS BETWEEN | Define the window frame |

## CTE

| Concept | Purpose |
|---------|---------|
| WITH | Defines a CTE |
| CTE Name | Gives a name to the temporary result set |
| Anchor Query | Identifies the starting records |
| UNION ALL | Combines anchor and recursive results |
| Recursive Query | Refers to the CTE itself |
| Stopping Condition | Controls how far recursion continues |

## IMPORTANT DIFFERENCES TO REMEMBER

1. GROUP BY combines rows, whereas Window Functions preserve individual rows.

2. PARTITION BY divides data into separate calculation groups.

3. ORDER BY inside OVER() determines calculation order, whereas the final ORDER BY determines output order.

4. LAG() retrieves previous rows, whereas LEAD() retrieves following rows.

5. FIRST_VALUE() retrieves the first value based on the specified ordering.

6. ROWS BETWEEN 2 PRECEDING AND CURRENT ROW includes two previous rows and the current row.

7. A normal CTE does not reference itself, whereas a Recursive CTE references itself.

8. The Anchor Query identifies the starting point of recursion.

9. The Recursive Query finds the next level using the previous result.

10. UNION ALL connects the anchor and recursive members.

END OF WINDOW FUNCTIONS AND RECURSIVE CTE NOTES