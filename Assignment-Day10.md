
# TRIGGER LIMITATIONS IN SQL SERVER

1. Triggers execute automatically when the specified database event occurs, such as INSERT, UPDATE or DELETE.

2. Triggers can affect database performance because they execute as part of the original transaction.

3. INSERTED and DELETED are logical tables used to access new and old records inside triggers.

4. Triggers must handle multiple rows because a single SQL statement can affect multiple records.

5. Nested triggers can cause other triggers to execute, increasing execution complexity.

6. Recursive triggers can cause repeated execution or infinite loops if proper conditions are not implemented.

7. SQL Server supports a maximum nesting level of 32 for nested triggers.

8. Triggers execute within the transaction of the original statement. If an error occurs, the transaction can fail.

9. Triggers can be difficult to debug and maintain compared to stored procedures.

10. Audit tables are not automatically immutable. Appropriate database permissions are required to prevent unauthorized UPDATE and DELETE operations on audit records.

11. Triggers should be used carefully to avoid unnecessary database operations and performance issues.

12. SQL Server supports AFTER and INSTEAD OF triggers for different database operations.
