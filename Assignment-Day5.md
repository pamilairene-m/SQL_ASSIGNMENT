
# Bank Account Management System
## Database Normalization – From UNF to BCNF

---

## 1. Business Scenario

A bank branch maintains customer and account information in a single spreadsheet. The spreadsheet contains the following details:

- Customer Name
- Address
- Account Number
- Account Type
- Branch
- Relationship Manager
- Balance
- KYC Details

Maintaining all these details in one table can lead to data redundancy and insertion, update, and deletion anomalies.

To overcome these problems, the database is normalized up to **Third Normal Form (3NF)** and checked for **Boyce-Codd Normal Form (BCNF)**.

---

## 2. Unnormalized Form (UNF)

Initially, all customer and account details are maintained in a single table named `BankAccountDetails`.

### Original Table – BankAccountDetails

| CustomerName | Address | AccountNo | AccountType | Branch | RelationshipManager | Balance | KYCDetails |
|---|---|---:|---|---|---|---:|---|
| John Mathew | Chennai | 1001 | Savings | Chennai Main | David | 50000 | Aadhaar: Verified, PAN: Verified |
| Mary Joseph | Coimbatore | 1002 | Current | Coimbatore Main | Peter | 75000 | Aadhaar: Verified, PAN: Verified |
| John Mathew | Chennai | 1003 | Current | Chennai Main | David | 30000 | Aadhaar: Verified, PAN: Pending |
| David Kumar | Erode | 1004 | Savings | Erode Branch | Alex | 90000 | Aadhaar: Verified, PAN: Verified |
| Sarah Williams | Salem | 1005 | Savings | Salem Main | Peter | 150000 | Aadhaar: Verified, PAN: Verified |
| Robert Paul | Chennai | 1006 | Fixed Deposit | Chennai Main | David | 200000 | Aadhaar: Verified, PAN: Verified |
| Mary Joseph | Coimbatore | 1007 | Savings | Coimbatore Main | Peter | 45000 | Aadhaar: Verified, PAN: Verified |
| Jennifer Roy | Tiruppur | 1008 | Current | Tiruppur Branch | Alex | 85000 | Aadhaar: Verified, PAN: Pending |
| Michael Raj | Salem | 1009 | Savings | Salem Main | Peter | 60000 | Aadhaar: Verified, PAN: Verified |
| Priya Sharma | Chennai | 1010 | Current | Chennai Main | David | 120000 | Aadhaar: Verified, PAN: Verified |
| Robert Paul | Chennai | 1011 | Savings | Chennai Main | David | 35000 | Aadhaar: Verified, PAN: Verified |
| Anitha Devi | Erode | 1012 | Fixed Deposit | Erode Branch | Alex | 250000 | Aadhaar: Verified, PAN: Verified |
| Michael Raj | Salem | 1013 | Current | Salem Main | Peter | 40000 | Aadhaar: Verified, PAN: Pending |
| Karthik Raman | Tiruppur | 1014 | Savings | Tiruppur Branch | Alex | 95000 | Aadhaar: Verified, PAN: Verified |
| Priya Sharma | Chennai | 1015 | Fixed Deposit | Chennai Main | David | 180000 | Aadhaar: Verified, PAN: Verified |

### Problems in the UNF Table

1. Customer information is repeated for customers having multiple accounts.
2. Branch details are repeated across several account records.
3. Account type information is repeated.
4. Relationship manager details are repeated.
5. Updating customer or branch information requires changes in multiple rows.

These problems can cause the following anomalies:

- **Insertion anomaly:** We cannot easily insert a customer or branch independently without creating an account record.
- **Update anomaly:** If a customer's address changes, multiple rows may need to be updated.
- **Deletion anomaly:** Deleting the last account belonging to a customer may also remove the only stored information about that customer.

---

## 3. First Normal Form (1NF)

### Rule

A table is in First Normal Form when:

1. Every column contains atomic values.
2. Each cell contains only one value.
3. There are no repeating groups.
4. Every row can be uniquely identified.

### Conversion to 1NF

In the original table, `KYCDetails` contains two separate pieces of information:

- Aadhaar Status
- PAN Status

Therefore, these details are separated into individual columns.

### 1NF Table – BankAccountDetails

| CustomerName | Address | AccountNo | AccountType | Branch | RelationshipManager | Balance | AadhaarStatus | PANStatus |
|---|---|---:|---|---|---|---:|---|---|
| John Mathew | Chennai | 1001 | Savings | Chennai Main | David | 50000 | Verified | Verified |
| Mary Joseph | Coimbatore | 1002 | Current | Coimbatore Main | Peter | 75000 | Verified | Verified |
| John Mathew | Chennai | 1003 | Current | Chennai Main | David | 30000 | Verified | Pending |
| David Kumar | Erode | 1004 | Savings | Erode Branch | Alex | 90000 | Verified | Verified |
| Sarah Williams | Salem | 1005 | Savings | Salem Main | Peter | 150000 | Verified | Verified |
| Robert Paul | Chennai | 1006 | Fixed Deposit | Chennai Main | David | 200000 | Verified | Verified |
| Mary Joseph | Coimbatore | 1007 | Savings | Coimbatore Main | Peter | 45000 | Verified | Verified |
| Jennifer Roy | Tiruppur | 1008 | Current | Tiruppur Branch | Alex | 85000 | Verified | Pending |
| Michael Raj | Salem | 1009 | Savings | Salem Main | Peter | 60000 | Verified | Verified |
| Priya Sharma | Chennai | 1010 | Current | Chennai Main | David | 120000 | Verified | Verified |
| Robert Paul | Chennai | 1011 | Savings | Chennai Main | David | 35000 | Verified | Verified |
| Anitha Devi | Erode | 1012 | Fixed Deposit | Erode Branch | Alex | 250000 | Verified | Verified |
| Michael Raj | Salem | 1013 | Current | Salem Main | Peter | 40000 | Verified | Pending |
| Karthik Raman | Tiruppur | 1014 | Savings | Tiruppur Branch | Alex | 95000 | Verified | Verified |
| Priya Sharma | Chennai | 1015 | Fixed Deposit | Chennai Main | David | 180000 | Verified | Verified |

### Explanation

The `KYCDetails` column has been divided into `AadhaarStatus` and `PANStatus`.

Now, each cell contains a single value.

However, customer names, branch names, account types, and relationship manager names are still repeated.

Therefore, further normalization is required.

---

## 4. Second Normal Form (2NF)

### Rule

A table is in Second Normal Form when:

1. It is already in 1NF.
2. It has no partial dependencies.
3. Every non-key attribute must depend on the whole candidate key.

### Candidate Key

In this table, `AccountNo` uniquely identifies each account.

Therefore:

**Candidate Key: AccountNo**

`AccountNo` is a single-column candidate key, not a composite key.

### Functional Dependency

```text
AccountNo → CustomerName, Address, AccountType,
            Branch, RelationshipManager, Balance,
            AadhaarStatus, PANStatus
```

### Why No Decomposition Is Required at 2NF

Partial dependency occurs when a non-key attribute depends on only part of a composite candidate key.

Here, the candidate key contains only one attribute: `AccountNo`.

Since there is no composite candidate key, partial dependency cannot occur.

Therefore, the 1NF table already satisfies 2NF.

### 2NF Table

The table remains the same as the 1NF table.

No additional tables are created at this stage.

---

## 5. Third Normal Form (3NF)

### Rule

A table is in Third Normal Form when:

1. It is already in 2NF.
2. It has no transitive dependencies.
3. Non-key attributes must depend directly on the candidate key, not on other non-key attributes.

### Problem in the 2NF Table

Consider the following dependencies:

```text
AccountNo → CustomerName
CustomerName → Address
```

Customer details are repeated whenever the same customer has multiple accounts.

Similarly:

```text
AccountNo → AccountType
AccountType → AccountTypeName
```

Branch and relationship manager details are also repeated.

To remove these transitive dependencies, the table is divided into five related tables.

### Final 3NF Decomposition

The following five tables are created:

1. Customer
2. AccountType
3. Branch
4. RelationshipManager
5. BankAccount

### 5.1 Customer Table

Stores customer information separately.

| CustomerID | CustomerName | Address |
|---:|---|---|
| 1 | John Mathew | Chennai |
| 2 | Mary Joseph | Coimbatore |
| 3 | David Kumar | Erode |
| 4 | Sarah Williams | Salem |
| 5 | Robert Paul | Chennai |
| 6 | Jennifer Roy | Tiruppur |
| 7 | Michael Raj | Salem |
| 8 | Priya Sharma | Chennai |
| 9 | Anitha Devi | Erode |
| 10 | Karthik Raman | Tiruppur |

**Primary Key:** CustomerID

**Functional Dependency:**

```text
CustomerID → CustomerName, Address
```

**Reason for Separation:**

A customer may have multiple bank accounts. Instead of repeating the customer's name and address for every account, customer details are stored only once.

For example, John Mathew has two accounts:

- Account 1001
- Account 1003

Both accounts refer to the same `CustomerID`.

### 5.2 AccountType Table

Stores different types of bank accounts.

| AccountTypeID | AccountTypeName |
|---:|---|
| 1 | Savings |
| 2 | Current |
| 3 | Fixed Deposit |

**Primary Key:** AccountTypeID

**Functional Dependency:**

```text
AccountTypeID → AccountTypeName
```

**Reason for Separation:**

Account type names are repeated in the original table. By maintaining a separate table, account type information is stored only once.

### 5.3 Branch Table

Stores bank branch information.

| BranchID | BranchName |
|---:|---|
| 1 | Chennai Main |
| 2 | Coimbatore Main |
| 3 | Erode Branch |
| 4 | Salem Main |
| 5 | Tiruppur Branch |

**Primary Key:** BranchID

**Functional Dependency:**

```text
BranchID → BranchName
```

**Reason for Separation:**

Several accounts belong to the same branch. Separating branch details avoids repeated branch names and makes branch information easier to maintain.

### 5.4 RelationshipManager Table

Stores relationship manager information.

| ManagerID | ManagerName |
|---:|---|
| 1 | David |
| 2 | Peter |
| 3 | Alex |

**Primary Key:** ManagerID

**Functional Dependency:**

```text
ManagerID → ManagerName
```

**Reason for Separation:**

A relationship manager may manage multiple accounts. Therefore, manager information is maintained separately instead of repeating the manager's name in every account record.

### 5.5 BankAccount Table

Stores account-specific information and references the other tables using foreign keys.

| AccountNo | CustomerID | AccountTypeID | BranchID | ManagerID | Balance | AadhaarStatus | PANStatus |
|---:|---:|---:|---:|---:|---:|---|---|
| 1001 | 1 | 1 | 1 | 1 | 50000 | Verified | Verified |
| 1002 | 2 | 2 | 2 | 2 | 75000 | Verified | Verified |
| 1003 | 1 | 2 | 1 | 1 | 30000 | Verified | Pending |
| 1004 | 3 | 1 | 3 | 3 | 90000 | Verified | Verified |
| 1005 | 4 | 1 | 4 | 2 | 150000 | Verified | Verified |
| 1006 | 5 | 3 | 1 | 1 | 200000 | Verified | Verified |
| 1007 | 2 | 1 | 2 | 2 | 45000 | Verified | Verified |
| 1008 | 6 | 2 | 5 | 3 | 85000 | Verified | Pending |
| 1009 | 7 | 1 | 4 | 2 | 60000 | Verified | Verified |
| 1010 | 8 | 2 | 1 | 1 | 120000 | Verified | Verified |
| 1011 | 5 | 1 | 1 | 1 | 35000 | Verified | Verified |
| 1012 | 9 | 3 | 3 | 3 | 250000 | Verified | Verified |
| 1013 | 7 | 2 | 4 | 2 | 40000 | Verified | Pending |
| 1014 | 10 | 1 | 5 | 3 | 95000 | Verified | Verified |
| 1015 | 8 | 3 | 1 | 1 | 180000 | Verified | Verified |

**Primary Key:** AccountNo

**Foreign Keys:**

- CustomerID references Customer(CustomerID).
- AccountTypeID references AccountType(AccountTypeID).
- BranchID references Branch(BranchID).
- ManagerID references RelationshipManager(ManagerID).

**Functional Dependency:**

```text
AccountNo → CustomerID, AccountTypeID, BranchID,
            ManagerID, Balance, AadhaarStatus, PANStatus
```

**Reason for Separation:**

The BankAccount table stores only account-specific information. Instead of repeating customer, account type, branch, and manager details, it stores their IDs as foreign keys.

---

## 6. Boyce-Codd Normal Form (BCNF)

### Rule

A table is in BCNF when:

1. It is already in 3NF.
2. For every non-trivial functional dependency X → Y, X must be a super key.

### BCNF Verification

| Table | Functional Dependency | Determinant | BCNF Status |
|---|---|---|---|
| Customer | CustomerID → CustomerName, Address | CustomerID | Satisfied |
| AccountType | AccountTypeID → AccountTypeName | AccountTypeID | Satisfied |
| Branch | BranchID → BranchName | BranchID | Satisfied |
| RelationshipManager | ManagerID → ManagerName | ManagerID | Satisfied |
| BankAccount | AccountNo → CustomerID, AccountTypeID, BranchID, ManagerID, Balance, KYC details | AccountNo | Satisfied |

In every table, the determinant is a candidate key and therefore a super key.

Hence, all five tables satisfy BCNF under the stated functional dependencies and business assumptions.

**No additional decomposition is required.**

---

## 7. Final Database Structure to Be Created in SSMS

After completing normalization, the following five tables will be created in SQL Server Management Studio (SSMS).

| Table Name | Primary Key | Purpose |
|---|---|---|
| Customer | CustomerID | Stores customer details |
| AccountType | AccountTypeID | Stores account types |
| Branch | BranchID | Stores branch details |
| RelationshipManager | ManagerID | Stores relationship manager details |
| BankAccount | AccountNo | Stores account information and foreign keys |

### Relationship Structure

```text
Customer
   |
   | 1
   |
   | M
BankAccount
   |       |           | 
   |       |           |
   M       M           M
AccountType Branch RelationshipManager
```

More precisely, each BankAccount row references exactly one customer, one account type, one branch, and one relationship manager. Each of those parent records can be referenced by multiple BankAccount rows.

### Relationships

| Parent Table | Child Table | Relationship |
|---|---|---|
| Customer | BankAccount | One-to-Many |
| AccountType | BankAccount | One-to-Many |
| Branch | BankAccount | One-to-Many |
| RelationshipManager | BankAccount | One-to-Many |

---

## 8. Candidate Keys and Composite Keys

### Candidate Keys

A candidate key is a minimal attribute or set of attributes that uniquely identifies a row.

| Table | Candidate Key |
|---|---|
| Customer | CustomerID |
| AccountType | AccountTypeID |
| Branch | BranchID |
| RelationshipManager | ManagerID |
| BankAccount | AccountNo |

The IDs are used as primary keys in the final database.

### Composite Key

A composite key consists of two or more columns that together uniquely identify a row.

The current five-table design does not require a composite primary key because each table has a single-column candidate key.

A composite key would be appropriate if we introduced a junction table to represent a many-to-many relationship, such as a customer having access to multiple branches.

However, that additional relationship is not required by the given business scenario, so it is not included in the final design.

---

## 9. Important Implementation Notes for SSMS

### 9.1 CustomerID and Other IDs

The original spreadsheet does not contain CustomerID, AccountTypeID, BranchID, or ManagerID.

These identifiers are introduced during database design to uniquely identify records and establish relationships.

They will be generated using SQL Server's `IDENTITY` property.

### 9.2 OpenedDate

The original spreadsheet does not contain an account opening date.

However, the assignment requires retrieving accounts opened in the last quarter.

Therefore, an additional column named `OpenedDate` will be included in the final BankAccount table.

### 9.3 KYC Details in JSON

The assignment asks to store KYC details in a native JSON type and validate them using `ISJSON()`.

**SQL Server does not provide a separate native JSON column data type.** JSON documents are stored in an `NVARCHAR(MAX)` column and validated using the `ISJSON()` function.

For example:

```sql
KYCDetails NVARCHAR(MAX) NOT NULL
CHECK (ISJSON(KYCDetails) = 1)
```

Example JSON document:

```json
{
  "AadhaarStatus": "Verified",
  "PANStatus": "Pending"
}
```

The final physical `BankAccount` table will use one `KYCDetails` column to store this JSON document for each account.

The AadhaarStatus and PANStatus columns shown in the normalization stages represent the individual KYC attributes before they are stored together in the required JSON format.

### 9.4 Balance Data Type

The Balance column will use:

```sql
DECIMAL(15,2)
```

This is appropriate for storing monetary values because it supports exact decimal precision.

---

## 10. Final Tables and Data to Be Inserted

The following is the final implementation plan for SSMS.

### Tables to Create

1. `Customer`
2. `AccountType`
3. `Branch`
4. `RelationshipManager`
5. `BankAccount`

### Records to Insert

| Table | Number of Records |
|---|---:|
| Customer | 10 |
| AccountType | 3 |
| Branch | 5 |
| RelationshipManager | 3 |
| BankAccount | 15 |
| **Total** | **36** |

### Recommended Insertion Order

Parent tables must be populated before the BankAccount table because BankAccount contains foreign keys referencing the parent tables.

Recommended order:

1. Insert records into Customer.
2. Insert records into AccountType.
3. Insert records into Branch.
4. Insert records into RelationshipManager.
5. Insert records into BankAccount.

---

## 11. Conclusion

The original bank account spreadsheet was normalized from UNF to 3NF and verified against BCNF.

During normalization:

- Repeated customer information was separated into the Customer table.
- Account types were separated into AccountType.
- Branch information was separated into Branch.
- Relationship manager information was separated into RelationshipManager.
- Account-specific information was maintained in BankAccount.

The final database contains five related tables, uses primary and foreign keys to maintain referential integrity, and avoids unnecessary data duplication.

The final schema will be implemented in SQL Server Management Studio using appropriate data types, constraints, JSON validation, and relationships.
