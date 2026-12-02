
# INSURANCE POLICY ADMINISTRATION SYSTEM
# EXPECTED RESULTS

**Database:** Insurance Policy Administration System  
**SQL Server:** Microsoft SQL Server  
**Reference Date:** 19 November 2026

---

# TASK 1: EIGHT BUSINESS QUERIES

## QUESTION 1: Find active policies expiring in the next 30 days

### Expected Output

| PolicyID | PolicyNumber | ExpiryDate | Status |
|---|---|---|---|
| 101 | POL10001 | 29-Nov-2026 | Active |
| 102 | POL10002 | 09-Dec-2026 | Active |
| 103 | POL10003 | 14-Dec-2026 | Active |

### Explanation
- Only Active policies are considered.
- ExpiryDate must fall between today and the next 30 days.
- Expired and Cancelled policies are excluded.

---

## QUESTION 2: Calculate total premium collected for each insurance product

### Expected Output

| ProductName | TotalPremium |
|---|---:|
| Life Insurance | 127000.00 |
| Health Insurance | 43000.00 |
| Vehicle Insurance | 26000.00 |
| Travel Insurance | 20000.00 |

### Explanation
- Premium payments are connected to policies using PolicyID.
- Policies are connected to products using ProductID.
- SUM() calculates the total premium for each product.
- GROUP BY creates separate groups for each product.

---

## QUESTION 3: Find customers who have more than one active insurance policy

### Expected Output

| CustomerID | CustomerName | ActivePolicyCount |
|---|---|---:|
| 1 | Arun Kumar | 2 |
| 2 | Priya Sharma | 2 |
| 3 | Rahul Raj | 2 |

### Explanation
- Only Active policies are considered.
- COUNT() calculates the number of active policies per customer.
- GROUP BY groups policies by customer.
- HAVING filters customers whose policy count is greater than 1.

---

## QUESTION 4: Calculate claim ratio for each insurance product

### Formula

Claim Ratio = (Total Claims / Total Premium) * 100

### Expected Output

| ProductName | TotalPremium | TotalClaims | ClaimRatio |
|---|---:|---:|---:|
| Life Insurance | 127000.00 | 30000.00 | 23.62 |
| Health Insurance | 43000.00 | 6000.00 | 13.95 |
| Vehicle Insurance | 26000.00 | 7000.00 | 26.92 |
| Travel Insurance | 20000.00 | 0.00 | 0.00 |

### Explanation
- First subquery calculates total premium per product.
- Second subquery calculates total claims per product.
- LEFT JOIN includes products without claims.
- ISNULL() replaces NULL claim amounts with zero.
- CAST() formats the claim ratio to two decimal places.

---

## QUESTION 5: Find policies that do not have any claims

### Expected Output

| PolicyID | PolicyNumber | CustomerID | Status |
|---|---|---|---|
| 102 | POL10002 | 1 | Active |
| 106 | POL10006 | 4 | Expired |
| 108 | POL10008 | 6 | Active |
| 110 | POL10010 | 8 | Active |
| 112 | POL10012 | 5 | Cancelled |

### Explanation
- LEFT JOIN preserves all policies.
- Policies without matching claims receive NULL in ClaimID.
- WHERE ClaimID IS NULL filters policies without claims.

---

## QUESTION 6: Calculate average premium paid by customers belonging to different age groups

### Expected Output

| AgeBand | AveragePremium |
|---|---:|
| Under 25 | 12000.00 |
| 25-40 | 11625.00 |
| 41-60 | 15500.00 |
| Above 60 | 25000.00 |

### Explanation
- Customers are classified based on their date of birth.
- Premium payments are connected to customers through Policies.
- AVG() calculates the average premium payment for each age group.
- UNION ALL combines the four SELECT statements.

**Note:** The average is calculated across individual premium payment records, not across customer-level averages.

---

## QUESTION 7: Find the number of new policies created each month

### Expected Output

| PolicyYear | PolicyMonth | TotalNewPolicies |
|---:|---:|---:|
| 2025 | 5 | 1 |
| 2025 | 8 | 1 |
| 2025 | 12 | 1 |
| 2026 | 3 | 1 |
| 2026 | 4 | 1 |
| 2026 | 5 | 1 |
| 2026 | 6 | 1 |
| 2026 | 7 | 1 |
| 2026 | 8 | 1 |
| 2026 | 9 | 2 |
| 2026 | 10 | 1 |

### Explanation
- YEAR() extracts the year from StartDate.
- MONTH() extracts the month.
- COUNT() counts policies in each month.
- GROUP BY groups records by year and month.
- ORDER BY sorts the results chronologically.

**Note:** These dates are calculated using DATEADD() relative to 19 November 2026.

---

## QUESTION 8: Find the top 5 agents based on total premium collected

### Expected Output

| AgentID | AgentName | TotalPremium |
|---:|---|---:|
| 1 | John | 50000.00 |
| 3 | Anitha | 47000.00 |
| 4 | Robert | 33000.00 |
| 5 | Priya | 34000.00 |
| 2 | David | 30000.00 |

### Explanation
- Agents are connected with Policies using AgentID.
- Policies are connected with Premiums using PolicyID.
- SUM() calculates the total premium collected by each agent.
- GROUP BY groups premium payments by agent.
- ORDER BY sorts agents by total premium in descending order.
- TOP 5 returns the first five rows.

**Note:** Robert and Priya both have a total premium of 34000.00. Their relative order is not guaranteed because the query only sorts by TotalPremium DESC. The displayed order above is illustrative.

---

# TASK 2: DATE AND STRING FUNCTIONS

## QUESTION 1: Calculate customer ages and classify them into different age bands

### Expected Output

| CustomerID | CustomerName | Age | AgeBand |
|---:|---|---:|---|
| 1 | Arun Kumar | 41 | 41-60 |
| 2 | Priya Sharma | 31 | 25-40 |
| 3 | Rahul Raj | 24 | Under 25 |
| 4 | Divya S | 56 | 41-60 |
| 5 | Karthik M | 38 | 25-40 |
| 6 | Sneha R | 26 | 25-40 |
| 7 | Vijay P | 61 | Above 60 |
| 8 | Meena K | 33 | 25-40 |

### Explanation
- DATEDIFF() calculates the difference in years.
- DATEADD() calculates the birthday in the current year.
- The inner CASE subtracts one if the birthday has not yet occurred.
- The outer CASE classifies customers into age groups.

---

## QUESTION 2: Mask policy numbers and display only the last three characters

### Expected Output

| PolicyID | PolicyNumber | MaskedPolicyNumber |
|---:|---|---|
| 101 | POL10001 | XXXXX001 |
| 102 | POL10002 | XXXXX002 |
| 103 | POL10003 | XXXXX003 |
| 104 | POL10004 | XXXXX004 |
| 105 | POL10005 | XXXXX005 |
| 106 | POL10006 | XXXXX006 |
| 107 | POL10007 | XXXXX007 |
| 108 | POL10008 | XXXXX008 |
| 109 | POL10009 | XXXXX009 |
| 110 | POL10010 | XXXXX010 |
| 111 | POL10011 | XXXXX011 |
| 112 | POL10012 | XXXXX012 |

### Explanation
- RIGHT() extracts the last three characters.
- The + operator concatenates strings.
- XXXXX is added before the extracted characters.

---

# TASK 3: JSON FUNCTIONS

## QUESTION 1: Retrieve rider name and sum assured using JSON_VALUE()

### Expected Output

| PolicyID | PolicyNumber | RiderName | SumAssured |
|---:|---|---|---:|
| 101 | POL10001 | critical illness | 500000 |
| 102 | POL10002 | accidental cover | 200000 |
| 103 | POL10003 | critical illness | 300000 |
| 104 | POL10004 | roadside assistance | 100000 |
| 105 | POL10005 | critical illness | 400000 |
| 106 | POL10006 | accidental cover | 150000 |
| 107 | POL10007 | engine protection | 100000 |
| 108 | POL10008 | critical illness | 250000 |
| 109 | POL10009 | NULL | NULL |
| 110 | POL10010 | travel assistance | 100000 |
| 111 | POL10011 | critical illness | 350000 |
| 112 | POL10012 | NULL | NULL |

### Explanation
- JSON_VALUE() extracts scalar values from JSON.
- '$[0].riderName' retrieves the rider name from the first array element.
- '$[0].sumAssured' retrieves the sum assured.
- ISJSON() checks whether the JSON data is valid.
- Policies 109 and 112 contain empty JSON arrays, so the requested array element does not exist and JSON_VALUE() returns NULL.

---

## QUESTION 2: Find policies that contain a Critical Illness rider using OPENJSON()

### Expected Output

| PolicyID | PolicyNumber |
|---:|---|
| 101 | POL10001 |
| 103 | POL10003 |
| 105 | POL10005 |
| 108 | POL10008 |
| 111 | POL10011 |

### Explanation
- OPENJSON() converts JSON data into rows.
- WITH defines the RiderName column.
- WHERE filters the rows containing 'critical illness'.
- EXISTS checks whether at least one matching rider exists.
- Only matching policies are returned.

---

# TASK 4: AGGREGATE FUNCTIONS AND FILTERING

## QUESTION 1: Find products whose total premium is greater than 30000

### Expected Output

| ProductName | TotalPremium |
|---|---:|
| Life Insurance | 127000.00 |
| Health Insurance | 43000.00 |

### Explanation
- JOIN combines Products, Policies and Premiums.
- SUM() calculates total premium per product.
- GROUP BY creates product-wise groups.
- HAVING filters products whose total premium exceeds 30000.

---

## QUESTION 2: Display products whose individual premium payments are greater than 8000 and whose total premium is greater than 20000

### Expected Output

| ProductName | TotalPremium |
|---|---:|
| Life Insurance | 127000.00 |
| Health Insurance | 43000.00 |

### Explanation
- WHERE pm.Amount > 8000 filters individual premium payments first.
- GROUP BY groups the remaining payments by product.
- SUM() calculates the total of the qualifying payments.
- HAVING SUM(pm.Amount) > 20000 filters the grouped results.

**Important:** The total shown is based only on individual payments greater than 8000.

---

# TASK 5: DIFFERENT TYPES OF JOINS

## QUESTION 1: Display policy details along with customer names using INNER JOIN

### Expected Output

| PolicyID | PolicyNumber | CustomerName | Status |
|---:|---|---|---|
| 101 | POL10001 | Arun Kumar | Active |
| 102 | POL10002 | Arun Kumar | Active |
| 103 | POL10003 | Priya Sharma | Active |
| 104 | POL10004 | Priya Sharma | Active |
| 105 | POL10005 | Rahul Raj | Active |
| 106 | POL10006 | Divya S | Expired |
| 107 | POL10007 | Karthik M | Active |
| 108 | POL10008 | Sneha R | Active |
| 109 | POL10009 | Vijay P | Expired |
| 110 | POL10010 | Meena K | Active |
| 111 | POL10011 | Rahul Raj | Active |
| 112 | POL10012 | Karthik M | Cancelled |

### Explanation
- INNER JOIN combines matching records from Customers and Policies.
- CustomerID is the common column.
- All 12 policies have matching customers because of the foreign key.

---

## QUESTION 2: Display all policies along with their claim details using LEFT JOIN

### Expected Output

| PolicyID | PolicyNumber | ClaimID | ClaimAmount | ClaimStatus |
|---:|---|---:|---:|---|
| 101 | POL10001 | 1 | 5000.00 | Approved |
| 102 | POL10002 | NULL | NULL | NULL |
| 103 | POL10003 | 2 | 8000.00 | Approved |
| 104 | POL10004 | 3 | 3000.00 | Pending |
| 105 | POL10005 | 4 | 6000.00 | Approved |
| 106 | POL10006 | NULL | NULL | NULL |
| 107 | POL10007 | 5 | 4000.00 | Rejected |
| 108 | POL10008 | NULL | NULL | NULL |
| 109 | POL10009 | 6 | 10000.00 | Approved |
| 110 | POL10010 | NULL | NULL | NULL |
| 111 | POL10011 | 7 | 7000.00 | Pending |
| 112 | POL10012 | NULL | NULL | NULL |

### Explanation
- LEFT JOIN preserves all records from Policies.
- Matching claim details are displayed.
- Policies without claims show NULL in claim-related columns.

---

## QUESTION 3: Display all claims along with their corresponding policy details using RIGHT JOIN

### Expected Output

| PolicyID | PolicyNumber | ClaimID | ClaimAmount | ClaimStatus |
|---:|---|---:|---:|---|
| 101 | POL10001 | 1 | 5000.00 | Approved |
| 103 | POL10003 | 2 | 8000.00 | Approved |
| 104 | POL10004 | 3 | 3000.00 | Pending |
| 105 | POL10005 | 4 | 6000.00 | Approved |
| 107 | POL10007 | 5 | 4000.00 | Rejected |
| 109 | POL10009 | 6 | 10000.00 | Approved |
| 111 | POL10011 | 7 | 7000.00 | Pending |

### Explanation
- RIGHT JOIN preserves all records from Claims.
- Matching policy information is displayed.
- All seven claims have matching policies because of the foreign key.

---

## QUESTION 4: Display all customers and all policies using FULL OUTER JOIN

### Expected Output

| CustomerID | CustomerName | PolicyID | PolicyNumber |
|---:|---|---:|---|
| 1 | Arun Kumar | 101 | POL10001 |
| 1 | Arun Kumar | 102 | POL10002 |
| 2 | Priya Sharma | 103 | POL10003 |
| 2 | Priya Sharma | 104 | POL10004 |
| 3 | Rahul Raj | 105 | POL10005 |
| 4 | Divya S | 106 | POL10006 |
| 5 | Karthik M | 107 | POL10007 |
| 6 | Sneha R | 108 | POL10008 |
| 7 | Vijay P | 109 | POL10009 |
| 8 | Meena K | 110 | POL10010 |
| 3 | Rahul Raj | 111 | POL10011 |
| 5 | Karthik M | 112 | POL10012 |

### Explanation
- FULL OUTER JOIN preserves all rows from both tables.
- Matching records are combined.
- Unmatched records from either table would contain NULL values in the other table's columns.
- In this dataset, all eight customers have policies and all policies have customers.

---

## QUESTION 5: Display every possible combination of insurance products and insurance agents using CROSS JOIN

### Expected Output

| ProductName | AgentName |
|---|---|
| Life Insurance | John |
| Life Insurance | David |
| Life Insurance | Anitha |
| Life Insurance | Robert |
| Life Insurance | Priya |
| Life Insurance | Michael |
| Health Insurance | John |
| Health Insurance | David |
| Health Insurance | Anitha |
| Health Insurance | Robert |
| Health Insurance | Priya |
| Health Insurance | Michael |
| Vehicle Insurance | John |
| Vehicle Insurance | David |
| Vehicle Insurance | Anitha |
| Vehicle Insurance | Robert |
| Vehicle Insurance | Priya |
| Vehicle Insurance | Michael |
| Travel Insurance | John |
| Travel Insurance | David |
| Travel Insurance | Anitha |
| Travel Insurance | Robert |
| Travel Insurance | Priya |
| Travel Insurance | Michael |

### Explanation
- CROSS JOIN combines every product with every agent.
- Products table contains 4 records.
- Agents table contains 6 records.
- Total combinations = 4 * 6 = 24 rows.
- CROSS JOIN does not require an ON condition.

---

# FINAL SUMMARY

## Total Questions Covered

| Task | Topic | Number of Questions |
|---|---|---:|
| Task 1 | Business Queries | 8 |
| Task 2 | Date and String Functions | 2 |
| Task 3 | JSON Functions | 2 |
| Task 4 | Aggregate Functions and Filtering | 2 |
| Task 5 | Different Types of JOINs | 5 |
| **Total** | | **19** |

## Important SQL Concepts Practised

1. CREATE TABLE
2. PRIMARY KEY
3. FOREIGN KEY
4. UNIQUE Constraint
5. CHECK Constraint
6. INSERT INTO
7. SELECT
8. WHERE
9. BETWEEN
10. CAST
11. DATEADD
12. DATEDIFF
13. GETDATE
14. JOIN
15. INNER JOIN
16. LEFT JOIN
17. RIGHT JOIN
18. FULL OUTER JOIN
19. CROSS JOIN
20. GROUP BY
21. HAVING
22. SUM
23. AVG
24. COUNT
25. UNION ALL
26. CASE
27. RIGHT
28. ISNULL
29. JSON_VALUE
30. OPENJSON
31. ISJSON
32. EXISTS
33. ORDER BY
34. TOP

**End of Expected Results Document**
