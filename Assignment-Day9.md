
# Insurance Policy Administration – SQL Assignment Comparison Notes

## 1. Overview of All Five Tasks

| Task | SQL Concept | Object Created | Main Purpose |
|---|---|---|---|
| Task 1 | Views | `vw_PolicyDue` | Display policies due for renewal |
| Task 2 | Stored Procedures and Transactions | `usp_RenewPolicy` | Renew an insurance policy and maintain audit history |
| Task 3 | User-Defined Functions | `fn_TotalPremiumPaid`, `fn_GetCustomerPolicies` | Calculate total premiums and retrieve customer policies |
| Task 4 | Cursor and Set-Based Query | Cursor and SELECT query | Process and retrieve active policies |
| Task 5 | Dynamic SQL and `sp_executesql` | `usp_SearchPolicies` | Search policies using optional filters |

---

## 2. Task 1 – View

### What is a View?

A view is a virtual table based on a SELECT query.

**Object:** `vw_PolicyDue`

**Purpose:**
- Display policies that are due for renewal.
- Simplify complex SELECT queries.
- Reuse the same query whenever required.
- Provide a convenient way to access selected data.

### Important Points

- A view stores a query definition, not a separate copy of the result data in the usual case.
- It can simplify data retrieval.
- It can be queried like a table.
- A normal view does not accept parameters.

### Example

```sql
CREATE VIEW vw_PolicyDue
AS
SELECT *
FROM Policies
WHERE ExpiryDate <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
```

### Execution

```sql
SELECT * FROM vw_PolicyDue;
```

---

## 3. Task 2 – Stored Procedure and Transaction Handling

### What is a Stored Procedure?

A stored procedure is a reusable SQL program that performs a particular operation.

**Object:** `usp_RenewPolicy`

**Purpose:**
- Renew an insurance policy.
- Validate whether the policy exists.
- Check whether the policy is Active.
- Check for pending claims.
- Calculate the new premium.
- Update policy dates.
- Insert a new premium record.
- Maintain renewal history in an audit table.

### Important SQL Concepts

| Concept | Purpose |
|---|---|
| `CREATE OR ALTER PROCEDURE` | Creates or modifies a stored procedure |
| `DECLARE` | Creates variables |
| `SET` | Assigns values to variables |
| `IF` | Performs conditional checking |
| `EXISTS` | Checks whether matching records exist |
| `THROW` | Raises a custom error |
| `BEGIN TRANSACTION` | Starts a transaction |
| `COMMIT` | Saves transaction changes |
| `ROLLBACK` | Reverses uncommitted transaction changes |
| `TRY...CATCH` | Handles errors |
| `@@TRANCOUNT` | Checks the number of active transactions |
| `UPDLOCK, HOLDLOCK` | Apply locking hints to help protect relevant data |

### Transaction Flow

1. Begin transaction.
2. Validate the policy.
3. Check its status.
4. Check pending claims.
5. Calculate the new premium.
6. Insert the new premium record.
7. Update the policy dates.
8. Insert the audit record.
9. Commit the transaction if successful.
10. Roll back if an error occurs.

### Example Execution

```sql
EXEC usp_RenewPolicy @PolicyID = 101;
```

### Important Points

- A stored procedure can accept input parameters.
- It can perform INSERT, UPDATE and DELETE operations.
- It can contain multiple SQL statements.
- It supports transaction management and error handling.
- It is executed using `EXEC` or `EXECUTE`.

---

## 4. Task 3 – Scalar Function vs Inline Table-Valued Function

Task 3 demonstrates two types of user-defined functions.

### A. Scalar Function

**Object:** `fn_TotalPremiumPaid`

**Purpose:** Calculate the total premium paid by a particular customer.

```sql
SELECT dbo.fn_TotalPremiumPaid(1);
```

**Characteristics:**

- Returns only one value.
- Uses the `RETURNS` keyword followed by a data type.
- Can accept input parameters.
- Uses `RETURN` to send back a single value.

**Example Output:**

```text
TotalPremiumPaid
----------------
20000.00
```

### B. Inline Table-Valued Function

**Object:** `fn_GetCustomerPolicies`

**Purpose:** Retrieve all policies belonging to a particular customer.

```sql
SELECT *
FROM dbo.fn_GetCustomerPolicies(1);
```

**Characteristics:**

- Returns a table containing rows and columns.
- Uses `RETURNS TABLE`.
- Directly returns the result of a SELECT query.
- Can accept input parameters.
- Can be used in the FROM clause.

### Scalar vs Table-Valued Function

| Feature | Scalar Function | Inline Table-Valued Function |
|---|---|---|
| Return type | Single value | Table |
| Declaration | `RETURNS DECIMAL(12,2)` | `RETURNS TABLE` |
| Output | One value | Multiple rows and columns |
| Main purpose | Calculation | Data retrieval |
| Execution | `SELECT dbo.function()` | `SELECT * FROM dbo.function()` |
| Example | Total premium paid | Customer policy details |

### Important Functions Used

| Function | Purpose |
|---|---|
| `SUM()` | Calculates the total |
| `ISNULL()` | Replaces NULL with another value |
| `INNER JOIN` | Combines matching records |
| `RETURN` | Returns a function result |

---

## 5. Task 4 – Cursor vs Set-Based Query

Task 4 demonstrates two approaches to processing multiple records.

### A. Cursor

A cursor processes query results one row at a time.

**Purpose:** Retrieve and display active policy details individually.

### Important Cursor Statements

| Statement | Purpose |
|---|---|
| `DECLARE CURSOR` | Defines the cursor and its SELECT query |
| `OPEN` | Opens the cursor |
| `FETCH NEXT` | Retrieves the next row |
| `INTO` | Stores fetched values in variables |
| `@@FETCH_STATUS` | Checks the status of the most recent FETCH |
| `WHILE` | Repeats processing while the condition is true |
| `CLOSE` | Closes the cursor |
| `DEALLOCATE` | Releases cursor resources |

### Cursor Execution Flow

1. Declare variables.
2. Declare the cursor.
3. Open the cursor.
4. Fetch the first row.
5. Check `@@FETCH_STATUS`.
6. Process the current row.
7. Fetch the next row.
8. Repeat until no more rows exist.
9. Close the cursor.
10. Deallocate the cursor.

### B. Set-Based Query

A set-based query processes multiple records together using SQL statements.

**Purpose:** Retrieve all active policy details in a single SELECT query.

```sql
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
```

### Cursor vs Set-Based Query

| Feature | Cursor | Set-Based Query |
|---|---|---|
| Processing | One row at a time | Multiple rows together |
| Variables | Required for fetched values | Not required |
| Loop | Uses WHILE | No explicit loop |
| FETCH | Required | Not required |
| Complexity | More code | Less code |
| Performance | Often slower for large datasets | Generally more efficient |
| Best suited for | Row-by-row operations | Operations on a complete set of records |

**Conclusion:** Set-based queries are generally preferred when the required operation can be performed using a single SQL statement.

---

## 6. Task 5 – Dynamic SQL and sp_executesql

### What is Dynamic SQL?

Dynamic SQL means constructing a SQL statement as a string and executing it at runtime.

**Object:** `usp_SearchPolicies`

**Purpose:** Search insurance policies using different combinations of optional parameters.

### Search Parameters

| Parameter | Data Type | Purpose |
|---|---|---|
| `@CustomerID` | INT | Search by customer |
| `@Status` | VARCHAR(20) | Search by policy status |
| `@PolicyNumber` | VARCHAR(20) | Search by policy number |

### Important SQL Concepts

| Concept | Purpose |
|---|---|
| `NVARCHAR(MAX)` | Stores a dynamic SQL query |
| `WHERE 1 = 1` | Provides a convenient starting condition for appending filters |
| `IF` | Checks whether a parameter was supplied |
| `IS NOT NULL` | Checks that a parameter is not NULL |
| `+=` | Appends text to an existing string |
| `sp_executesql` | Executes dynamic SQL with parameters |
| Parameterized SQL | Passes values separately from SQL instructions |

### Why Use WHERE 1 = 1?

It is an always-true condition.

It makes it easier to append optional conditions using `AND`.

Example:

```sql
WHERE 1 = 1
AND p.CustomerID = @CustomerID
AND p.Status = @Status
```

### Example Executions

**Search using CustomerID:**

```sql
EXEC dbo.usp_SearchPolicies
    @CustomerID = 1;
```

**Search using Status:**

```sql
EXEC dbo.usp_SearchPolicies
    @Status = 'Active';
```

**Search using PolicyNumber:**

```sql
EXEC dbo.usp_SearchPolicies
    @PolicyNumber = 'POL10001';
```

**Search using multiple conditions:**

```sql
EXEC dbo.usp_SearchPolicies
    @CustomerID = 1,
    @Status = 'Active';
```

**Search without any filters:**

```sql
EXEC dbo.usp_SearchPolicies;
```

This returns all policies matching the query's INNER JOIN.

### Why Use sp_executesql Instead of Direct String Concatenation?

- Supports parameterized dynamic SQL.
- Separates parameter values from SQL instructions.
- Helps prevent SQL injection through parameter values.
- Can support execution plan reuse.

---

## 7. Comparison of All SQL Concepts

| Feature | View | Stored Procedure | Scalar Function | Table-Valued Function | Cursor | Dynamic SQL |
|---|---|---|---|---|---|---|
| Main purpose | Simplify data retrieval | Perform operations | Return one value | Return a table | Process rows individually | Build queries dynamically |
| Accepts parameters | No | Yes | Yes | Yes | Uses query result | Yes, through parameters |
| Returns | Query result | May return result sets or output values | One value | Rows and columns | Processes fetched rows | Depends on executed query |
| Uses EXEC | No | Yes | No | No | No | `sp_executesql` |
| Supports DML | Not generally used for this purpose | Yes | No | No | Depends on statements executed | Depends on query |
| Example | `vw_PolicyDue` | `usp_RenewPolicy` | `fn_TotalPremiumPaid` | `fn_GetCustomerPolicies` | `policy_cursor` | `usp_SearchPolicies` |

---

## 8. Important SQL Keywords – Quick Revision

| Keyword / Function | Meaning |
|---|---|
| `CREATE` | Creates a database object |
| `ALTER` | Modifies an existing object |
| `CREATE OR ALTER` | Creates or modifies an object |
| `DECLARE` | Declares a variable |
| `SET` | Assigns a value |
| `SELECT` | Retrieves data |
| `INSERT` | Adds records |
| `UPDATE` | Modifies existing records |
| `DELETE` | Deletes records |
| `WHERE` | Filters records |
| `JOIN` | Combines records from tables |
| `GROUP BY` | Groups records |
| `ORDER BY` | Sorts records |
| `SUM()` | Calculates a total |
| `ISNULL()` | Replaces NULL |
| `EXISTS` | Checks whether records exist |
| `IF` | Conditional execution |
| `WHILE` | Repeated execution |
| `RETURN` | Returns a value |
| `THROW` | Raises an error |
| `TRY...CATCH` | Handles errors |
| `BEGIN TRANSACTION` | Starts a transaction |
| `COMMIT` | Saves transaction changes |
| `ROLLBACK` | Reverses uncommitted changes |
| `EXEC` | Executes a stored procedure or command |
| `CAST()` | Converts a value to another data type |
| `DATEADD()` | Adds an interval to a date |
| `GETDATE()` | Returns the current date and time |
| `@@FETCH_STATUS` | Returns the most recent cursor fetch status |
| `@@TRANCOUNT` | Returns the active transaction count |

---

## 9. Important Differences for Interviews

### Q1. Difference between View and Stored Procedure?

- A view is a virtual table based on a SELECT query.
- A stored procedure is a reusable SQL program that can perform multiple operations.
- A normal view does not accept parameters, while a stored procedure can accept input parameters.

### Q2. Difference between Stored Procedure and Function?

- A stored procedure is executed using EXEC.
- A function is generally used within a SQL expression or query.
- A stored procedure can perform INSERT, UPDATE and DELETE operations.
- User-defined functions have restrictions on modifying database state.

### Q3. Difference between Scalar and Table-Valued Function?

- Scalar function returns one value.
- Table-valued function returns a table containing multiple rows and columns.

### Q4. Difference between Cursor and Set-Based Query?

- Cursor processes records one at a time.
- Set-based query processes multiple records together.
- Set-based processing is generally more efficient for operations that can be expressed using SQL statements.

### Q5. What is Dynamic SQL?

Dynamic SQL is a SQL statement constructed as a string and executed at runtime.

### Q6. What is SQL Injection?

SQL Injection is an attack in which malicious input attempts to manipulate a SQL query.

Parameterized queries using `sp_executesql` help protect against SQL injection.

### Q7. Why do we use Transactions?

Transactions ensure that a group of related database operations is handled together.

If an operation fails, uncommitted changes can be rolled back to maintain data consistency.

---

## 10. Final Assignment Summary

| Task | What I Learned |
|---|---|
| Task 1 | How to create and use a view to simplify data retrieval |
| Task 2 | How to create stored procedures, validate data, handle errors and manage transactions |
| Task 3 | How to create scalar and inline table-valued functions |
| Task 4 | How to process records using cursors and retrieve them using set-based queries |
| Task 5 | How to construct dynamic SQL and execute parameterized queries using `sp_executesql` |

### Overall Learning Outcome

Through this Insurance Policy Administration SQL assignment, I learned how to:

1. Retrieve and organize data using views.
2. Automate business operations using stored procedures.
3. Maintain database consistency using transactions.
4. Handle SQL errors using TRY...CATCH and THROW.
5. Calculate values and retrieve records using user-defined functions.
6. Process records using cursors.
7. Improve query efficiency using set-based operations.
8. Build flexible search functionality using Dynamic SQL.
9. Protect dynamic queries using parameterized execution.
10. Apply SQL Server concepts to a practical insurance business scenario.

---

**End of Assignment Comparison Notes**
