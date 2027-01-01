```sql
/*
=========================================================
LeetCode Problem : 1336
Problem Name     : Number of Transactions per Visit
Difficulty       : Hard
Topics           : CROSS JOIN, GROUP BY, COUNT(),
                   LEFT JOIN, CTE
Database         : MySQL

GitHub Path:
06-LeetCode/Hard/1336-number-of-transactions-per-visit.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given two tables:

1. Visits
2. Transactions

The Visits table contains information about customer
visits to a bank.

The Transactions table contains information about
transactions performed during customer visits.

Write a SQL query to find the number of visits
that had each possible number of transactions.

Requirements:

1. Count the number of transactions for every visit.
2. A visit with no transactions must be counted as zero.
3. Calculate the total number of visits for each
   transaction count.
4. Include transaction counts from zero through
   the maximum transaction count.
5. Return the transaction count and visit count.
6. Order the result by transaction count.

Important:

If no visit has a particular transaction count,
that transaction count must still appear with
a visit count of zero.


2. TABLE STRUCTURE
---------------------------------------------------------

Table Name: Visits

Column          Data Type       Description
---------------------------------------------------------
user_id         INT             Customer ID
visit_date      DATE            Date of visit

Primary Key: (user_id, visit_date)


Table Name: Transactions

Column          Data Type       Description
---------------------------------------------------------
user_id         INT             Customer ID
transaction_date DATE           Transaction date
amount          INT             Transaction amount

Primary Key: (user_id, transaction_date)

The user_id and transaction_date combination identifies
a transaction associated with a visit.


3. SAMPLE DATA
---------------------------------------------------------

Visits:

user_id | visit_date
---------------------
1       | 2020-01-01
2       | 2020-01-02
12      | 2020-01-01
19      | 2020-01-03
1       | 2020-01-02
2       | 2020-01-03
1       | 2020-01-04
7       | 2020-01-11
9       | 2020-01-25
8       | 2020-01-28


Transactions:

user_id | transaction_date | amount
------------------------------------
1       | 2020-01-02       | 120
2       | 2020-01-03       | 22
7       | 2020-01-11       | 232
1       | 2020-01-04       | 7
9       | 2020-01-25       | 33
9       | 2020-01-25       | 66
8       | 2020-01-28       | 1
8       | 2020-01-28       | 2
8       | 2020-01-28       | 3
8       | 2020-01-28       | 4
8       | 2020-01-28       | 5


4. EXPECTED OUTPUT
---------------------------------------------------------

transactions_count | visits_count
---------------------------------
0                  | 4
1                  | 5
2                  | 1
3                  | 0
4                  | 0
5                  | 1

Explanation:

Four visits had no transactions.

Five visits had one transaction.

One visit had two transactions.

No visits had three or four transactions.

One visit had five transactions.


5. RECOMMENDED SQL SOLUTION USING CTE
---------------------------------------------------------

WITH visit_transaction_count AS
(
    SELECT
        v.user_id,
        v.visit_date,

        COUNT(t.transaction_date) AS transactions_count

    FROM Visits v

    LEFT JOIN Transactions t
        ON v.user_id = t.user_id
       AND v.visit_date = t.transaction_date

    GROUP BY
        v.user_id,
        v.visit_date
),

transaction_numbers AS
(
    SELECT 0 AS transactions_count

    UNION ALL

    SELECT transactions_count + 1
    FROM transaction_numbers
    WHERE transactions_count <
    (
        SELECT MAX(transactions_count)
        FROM visit_transaction_count
    )
)

SELECT
    tn.transactions_count,

    COUNT(vtc.transactions_count) AS visits_count

FROM transaction_numbers tn

LEFT JOIN visit_transaction_count vtc
    ON tn.transactions_count = vtc.transactions_count

GROUP BY tn.transactions_count

ORDER BY tn.transactions_count;


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: JOIN VISITS AND TRANSACTIONS

We need to identify the transactions associated
with each visit.

SQL:

SELECT
    v.user_id,
    v.visit_date,
    t.transaction_date,
    t.amount
FROM Visits v
LEFT JOIN Transactions t
    ON v.user_id = t.user_id
   AND v.visit_date = t.transaction_date;

Explanation:

LEFT JOIN preserves every visit, including visits
without transactions.

---------------------------------------------------------

STEP 2: COUNT TRANSACTIONS FOR EACH VISIT

SQL:

SELECT
    v.user_id,
    v.visit_date,
    COUNT(t.transaction_date) AS transactions_count
FROM Visits v
LEFT JOIN Transactions t
    ON v.user_id = t.user_id
   AND v.visit_date = t.transaction_date
GROUP BY
    v.user_id,
    v.visit_date;

Explanation:

COUNT(t.transaction_date) counts matching transactions.

For visits without transactions, the count is zero.

---------------------------------------------------------

STEP 3: GENERATE TRANSACTION COUNTS

We need every transaction count from zero through
the maximum transaction count.

For example, if the maximum count is five,
we need:

0, 1, 2, 3, 4, 5

A recursive CTE generates these numbers.

SQL:

WITH RECURSIVE transaction_numbers AS
(
    SELECT 0 AS transactions_count

    UNION ALL

    SELECT transactions_count + 1
    FROM transaction_numbers
    WHERE transactions_count < 5
)

SELECT *
FROM transaction_numbers;

---------------------------------------------------------

STEP 4: COUNT VISITS FOR EACH TRANSACTION COUNT

We join the generated numbers with the visit counts.

SQL:

SELECT
    tn.transactions_count,
    COUNT(vtc.transactions_count) AS visits_count
FROM transaction_numbers tn
LEFT JOIN visit_transaction_count vtc
    ON tn.transactions_count = vtc.transactions_count
GROUP BY tn.transactions_count;

Explanation:

LEFT JOIN ensures that transaction counts with
no matching visits are also returned.

COUNT() counts only matching visit records.

---------------------------------------------------------

STEP 5: SORT THE RESULT

SQL:

ORDER BY tn.transactions_count;

This returns transaction counts in ascending order.


7. ALTERNATIVE SQL SOLUTION USING MULTIPLE CTEs
---------------------------------------------------------

WITH visit_transaction_count AS
(
    SELECT
        v.user_id,
        v.visit_date,
        COUNT(t.transaction_date) AS transactions_count
    FROM Visits v
    LEFT JOIN Transactions t
        ON v.user_id = t.user_id
       AND v.visit_date = t.transaction_date
    GROUP BY
        v.user_id,
        v.visit_date
),

max_count AS
(
    SELECT MAX(transactions_count) AS max_transactions
    FROM visit_transaction_count
),

numbers AS
(
    SELECT 0 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
    CROSS JOIN max_count
    WHERE n < max_transactions
)

SELECT
    numbers.n AS transactions_count,
    COUNT(vtc.user_id) AS visits_count

FROM numbers

LEFT JOIN visit_transaction_count vtc
    ON numbers.n = vtc.transactions_count

GROUP BY numbers.n

ORDER BY numbers.n;


8. ALTERNATIVE SQL SOLUTION USING A NUMBERS TABLE
---------------------------------------------------------

If a permanent numbers table is available,
we can avoid generating numbers recursively.

Assume a table named Numbers contains:

number
------
0
1
2
3
4
5
...

SQL:

WITH visit_transaction_count AS
(
    SELECT
        v.user_id,
        v.visit_date,
        COUNT(t.transaction_date) AS transactions_count
    FROM Visits v
    LEFT JOIN Transactions t
        ON v.user_id = t.user_id
       AND v.visit_date = t.transaction_date
    GROUP BY
        v.user_id,
        v.visit_date
)

SELECT
    n.number AS transactions_count,
    COUNT(vtc.user_id) AS visits_count

FROM Numbers n

LEFT JOIN visit_transaction_count vtc
    ON n.number = vtc.transactions_count

WHERE n.number <=
(
    SELECT MAX(transactions_count)
    FROM visit_transaction_count
)

GROUP BY n.number

ORDER BY n.number;


9. IMPORTANT SQL CONCEPTS
---------------------------------------------------------

Concept             Purpose
---------------------------------------------------------
LEFT JOIN           Preserves visits without transactions
COUNT()             Counts transactions
GROUP BY            Aggregates transactions per visit
Recursive CTE       Generates consecutive numbers
UNION ALL           Combines recursive CTE results
CROSS JOIN          Makes maximum count available
CTE                 Stores intermediate results
ORDER BY            Sorts transaction counts


10. COMMON MISTAKES
---------------------------------------------------------

1. Using INNER JOIN instead of LEFT JOIN and losing
   visits without transactions.

2. Using COUNT(*) instead of COUNT(t.transaction_date)
   after a LEFT JOIN.

3. Forgetting to group by user_id and visit_date.

4. Counting transaction rows without first calculating
   the number of transactions for each visit.

5. Returning only transaction counts that exist,
   rather than including missing counts with zero visits.

6. Forgetting to generate transaction counts starting
   from zero.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Find the number of visits having exactly two
   transactions.

2. Find the users who visited but never performed
   a transaction.

3. Calculate the average number of transactions
   per visit.

4. Find the maximum number of transactions
   performed during a single visit.

5. Find the number of visits for each customer
   and transaction count.


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important SQL analytical pattern:

LEFT JOIN
    |
COUNT TRANSACTIONS PER VISIT
    |
GENERATE NUMBER SERIES
    |
LEFT JOIN AGGREGATED RESULTS
    |
GROUP BY TRANSACTION COUNT
    |
COUNT VISITS

This pattern is useful in banking transaction analysis,
customer activity reporting, data warehousing and
business analytics.


