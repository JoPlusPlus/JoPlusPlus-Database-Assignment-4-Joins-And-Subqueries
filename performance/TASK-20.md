# Task 20 — Developer A vs. Developer B
## 1. Same result?
Rows returned by A: 419,597   Rows returned by B: 419,597   How I proved they are identical: SAME NO. ROWS

## 2. Actual execution plans
### DEV A
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
### DEV B
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators            (every operator: what it does, why SQL Server chose it)

       **** AI FOR BETTER FORMAT , BUT I READ IT ALL****

| Operator | What it does | Why SQL Server chose it |
|---|---|---|
| **Index Scan (NonClustered) – Enrollments** | Reads the `StudentId` values from the Enrollments index. | There is no `WHERE` condition, so SQL Server needs to consider all relevant enrollment rows. The index provides the needed column. |
| **Stream Aggregate** | Groups consecutive rows with the same key, removing duplicate `StudentId` values. | The input is ordered by the index key, making Stream Aggregate efficient for eliminating duplicates. |
| **Parallelism (Repartition Streams)** | Redistributes rows among worker threads based on a partitioning key. | Allows parallel processing while ensuring rows with the same key reach the appropriate worker. |
| **Hash Match (Aggregate)** | Performs another aggregation to combine results across parallel threads. | Completes duplicate elimination after repartitioning. |
| **Bitmap (Bitmap Create)** | Creates a bitmap filter representing join keys that can match. | Helps filter out rows that cannot match before they reach the Hash Join, reducing unnecessary work. |
| **Index Scan (NonClustered) – StudentProfiles** | Reads the required columns from the unique StudentProfiles index. | There is no filter, and the index provides the columns needed for the join and output. |
| **Parallelism (Repartition Streams)** | Distributes StudentProfiles rows among worker threads. | Prepares the input for parallel Hash Join processing. |
| **Hash Match (Inner Join)** | Joins both inputs using a hash table built on the join key (`StudentId`). | An equality join between large inputs is a good candidate for Hash Join, especially when the inputs aren't already ordered suitably for Merge Join. |
| **Sort** | Sorts the result by `StudentNumber`, then `Id`. | Required by your `ORDER BY` clause. |
| **Parallelism (Gather Streams)** | Combines results from multiple worker threads into one output stream. | Required to return the parallel execution results to the parent operator. |
| **SELECT** | Returns the requested columns to the client. | Final output of the query. |

## 4. Duplicate enrollments (where each plan removes them)
- DEV A -> Stream Aggregate
- DEV B -> Stream Aggregate
## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
- SEEK -> NONE 
- SCAN -> INDEX ON Enrollment & INDEX ON StudentProfiles
- SORT -> [StudentProfiles].StudentNumber
- AGGREGATE -> .[Enrollments].StudentId
## 6. STATISTICS IO and TIME
### DEV A
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
### DEV B
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)
## 7. Five runs after warm-up
| Run | Order  | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1   | A → B  |     1763       |    1625        |
| 2   | B → A  |     1621       |    1531        |
| 3   | A → B  |     1624       |    1610        |
| 4   | B → A  |     2086       |    1652        |
| 5   | A → B  |     1612       |    1686        |
| Avg |        |     1741       |    1620        |
## 8. Comparison
| Metric                    | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows             |   419,597   |   419,597   |
| Logical reads             |   20,884    |   20,884    |
| Physical reads            |   16        |   16        |
| Average CPU time (ms)     |   1723      |   1666      |
| Average elapsed time (ms) |   1741      |   1620      |
| Main logical operators    |   5         |   5         |
| Main physical operators   |   11        |   11        |
| Estimated subtree cost    |   19.6343   |  116375     |
| Final conclusion          |   LOSER     |    WINNER   |
## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?
- B IS FASTER , IT HAS LESS Average elapsed time (ms) AND LESS Average elapsed time (ms).. WITH OTHER STATISTICS NEARLY THE SAME
- YEAH, IF THE ****DATA GROWS**** -> PLAN EXECUTION PLAN CHNAGES,  ****INDEX CHANGE**** -> LESS READ TIME AND SEEK TIME