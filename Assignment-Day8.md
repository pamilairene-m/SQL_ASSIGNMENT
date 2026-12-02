
# Observed Behaviour

## Task 1 – Using UPDLOCK

### Observed Behaviour

- Arun started the booking transaction and acquired an update lock on the selected seat using `UPDLOCK`.
- Priya attempted to book the same seat but had to wait until Arun's transaction completed.
- Arun successfully booked the seat and changed its status to `Booked`.
- After Arun committed, Priya read the updated seat status and found that it was already booked.
- Priya's booking was rejected, preventing two customers from booking the same seat.
- This demonstrates how `UPDLOCK` helps coordinate concurrent booking operations.

---

## Task 2 – Transaction Isolation Levels

### 1. READ COMMITTED

#### Observed Behaviour

- Arun read the seat status as `Available` and acquired an update lock.
- Priya had to wait until Arun completed his transaction.
- After Arun committed, Priya read the updated status as `Booked`.
- Priya's booking was rejected.

#### Screenshots

![READ COMMITTED - Screenshot 1](<Screenshot 2026-11-19 202406-1.png>)

![READ COMMITTED - Screenshot 2](<Screenshot 2026-11-19 202422.png>)

### 2. SNAPSHOT

#### Observed Behaviour

- Both Arun and Priya initially read the seat status as `Available` without blocking each other.
- Arun successfully booked the seat and committed the transaction.
- When Priya attempted to update the same seat, SQL Server generated error 3960 (snapshot update conflict).
- Priya's transaction was rolled back.

#### Screenshots

![SNAPSHOT - Screenshot 1](<Screenshot 2026-11-19 203335.png>)

![SNAPSHOT - Screenshot 2](<Screenshot 2026-11-19 204323.png>)

### 3. SERIALIZABLE

#### Observed Behaviour

- Arun acquired the required locks using `UPDLOCK` and `HOLDLOCK`.
- Priya waited until Arun completed his transaction.
- After Arun committed, Priya found that the seat was already `Booked`.
- Priya's booking was rejected.

#### Screenshots

![SERIALIZABLE - Screenshot 1](<Screenshot 2026-11-22 232551.png>)

![SERIALIZABLE - Screenshot 2](<Screenshot 2026-11-22 232602.png>)

### Overall Observation

- Different isolation levels control how concurrent transactions access and modify data.
- READ COMMITTED prevents dirty reads.
- SNAPSHOT provides a consistent version of data but can produce update conflicts.
- SERIALIZABLE provides stronger isolation and prevents dirty reads, non-repeatable reads, and phantom reads.

---

## Task 3 – Indexing

### Observed Behaviour

- Nonclustered indexes were created on the Flights and Seats tables.
- The indexes support searching flights using FlightNumber and FlightDate and filtering seats using FlightID and SeatStatus.
- The JOIN query retrieves available seats for flight AI101 on 2026-12-10.
- Index verification confirmed that the created indexes exist.
- Indexes can improve data retrieval performance, although the SQL Server query optimizer decides whether to use them.

### Screenshots

![Indexing - Screenshot 1](<Screenshot 2026-11-19 210757.png>)

![Indexing - Screenshot 2](<Screenshot 2026-11-19 210923.png>)

---

## Task 4 – Comparing INSERT Performance With and Without an Index

### Observed Behaviour

- 100,000 records were inserted into each table.
- Both tables contained 100,000 records after insertion.
- The table without an index generally completed insertion faster.
- The table with a nonclustered index took additional time because SQL Server also had to maintain the index during insertion.
- This demonstrates that indexes can improve data retrieval but may introduce additional overhead during INSERT operations.
- Execution times may vary depending on system resources and workload.

---

## Task 5 – Deadlock Retry Strategy

### Observed Behaviour

- Two concurrent transactions attempted to lock SeatIDs 301 and 302 in opposite orders.
- SQL Server detected a deadlock and terminated one transaction with error 1205.
- The stored procedure was designed to catch error 1205, roll back the failed transaction, wait for two seconds, and retry the booking.
- The retry mechanism allows the booking operation to be attempted up to three times.
- When a retry succeeds, the booking is committed successfully.
- This demonstrates how a deadlock retry strategy improves the reliability of concurrent booking operations.

### Screenshots

![Deadlock - Screenshot 1](<Screenshot 2026-11-23 001932.png>)

![Deadlock - Screenshot 2](<Screenshot 2026-11-23 001949.png>)
