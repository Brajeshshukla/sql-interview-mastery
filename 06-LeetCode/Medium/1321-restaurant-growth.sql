```sql
/*
=========================================================
LeetCode Problem : 1321
Problem Name     : Restaurant Growth
Difficulty       : Medium
Topics           : CTE, Self JOIN, GROUP BY,
                   Date Functions, Rolling Aggregation
Database         : MySQL

GitHub Path:
06-LeetCode/Medium/1321-restaurant-growth.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given a table named Customer containing customer
visit dates and the amount spent by each customer.

Write a SQL query to calculate the total amount spent
and average amount spent over a rolling seven-day period.

The seven-day period includes:
- Current day
- Previous six days

Return the following columns:

- visited_on: Date of the current seven-day window.
- amount: Total amount spent during the seven-day period.
- average_amount: Average daily amount spent, rounded
  to two decimal places.

Important:
The output should start from the seventh day because
the first six days do not have a complete seven-day window.


2. TABLE STRUCTURE
---------------------------------------------------------

Table Name: Customer

Column          Data Type       Description
---------------------------------------------------------
customer_id     INT             Customer ID
name            VARCHAR         Customer name
visited_on      DATE            Date of restaurant visit
amount          INT             Amount spent by customer

Primary Key: (customer_id, visited_on)


3. SAMPLE DATA
---------------------------------------------------------

customer_id | name    | visited_on | amount
---------------------------------------------------------
1           | Jhon    | 2019-01-01 | 100
2           | Daniel  | 2019-01-02 | 110
3           | Jade    | 2019-01-03 | 120
4           | Khaled  | 2019-01-04 | 130
5           | Winston | 2019-01-05 | 110
6           | Elvis   | 2019-01-06 | 140
7           | Anna    | 2019-01-07 | 150
8           | Maria   | 2019-01-08 | 80
9           | Jaze    | 2019-01-09 | 110
1           | Jhon    | 2019-01-10 | 130
3           | Jade    | 2019-01-10 | 150


4. EXPECTED OUTPUT
---------------------------------------------------------

visited_on  | amount | average_amount
--------------------------------------
2019-01-07  | 860    | 122.86
2019-01-08  | 840    | 120.00
2019-01-09  | 840    | 120.00
2019-01-10  | 1000   | 142.86


5. RECOMMENDED SQL SOLUTION USING CTE AND SELF JOIN
---------------------------------------------------------

WITH daily_sales AS
(
    -- Step 1: Calculate total sales for each date
    SELECT
        visited_on,
        SUM(amount) AS daily_amount
    FROM Customer
    GROUP BY visited_on
)

SELECT
    d1.visited_on,

    -- Calculate total sales for seven days
    SUM(d2.daily_amount) AS amount,

    -- Calculate average daily sales
    ROUND(SUM(d2.daily_amount) / 7, 2) AS average_amount

FROM daily_sales d1

-- Join current date with previous six days
INNER JOIN daily_sales d2
    ON d2.visited_on BETWEEN
       DATE_SUB(d1.visited_on, INTERVAL 6 DAY)
       AND d1.visited_on

-- Exclude first six days
WHERE d1.visited_on >=
(
    SELECT DATE_ADD(
        MIN(visited_on),
        INTERVAL 6 DAY
    )
    FROM daily_sales
)

GROUP BY d1.visited_on

ORDER BY d1.visited_on;


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: CALCULATE DAILY SALES

First, calculate the total amount spent by all customers
on each date.

SQL:

SELECT
    visited_on,
    SUM(amount) AS daily_amount
FROM Customer
GROUP BY visited_on
ORDER BY visited_on;

Result:

visited_on  | daily_amount
--------------------------
2019-01-01  | 100
2019-01-02  | 110
2019-01-03  | 120
2019-01-04  | 130
2019-01-05  | 110
2019-01-06  | 140
2019-01-07  | 150
2019-01-08  | 80
2019-01-09  | 110
2019-01-10  | 280

For January 10, two customers visited:

Jhon spent 130.
Jade spent 150.

Daily total = 280.


STEP 2: CREATE A CTE

The daily aggregation is stored in a Common Table
Expression.

SQL:

WITH daily_sales AS
(
    SELECT
        visited_on,
        SUM(amount) AS daily_amount
    FROM Customer
    GROUP BY visited_on
)

The CTE gives us one record per date, which makes
rolling calculations easier.


STEP 3: FIND THE PREVIOUS SIX DAYS

We use DATE_SUB() to calculate the starting date
of the seven-day window.

SQL:

DATE_SUB(d1.visited_on, INTERVAL 6 DAY)

For January 10, the starting date becomes January 4.

Therefore, the window is:

Start Date  : 2019-01-04
End Date    : 2019-01-10
Total Days  : 7


STEP 4: JOIN THE DAILY SALES

We use a self JOIN to match the current date with
its previous six days.

SQL:

INNER JOIN daily_sales d2
    ON d2.visited_on BETWEEN
       DATE_SUB(d1.visited_on, INTERVAL 6 DAY)
       AND d1.visited_on

Here:

d1 represents the current date.
d2 represents the seven dates included in the calculation.

For January 10, the join includes January 4 through
January 10.


STEP 5: EXCLUDE THE FIRST SIX DAYS

The first six dates do not have a complete seven-day
window.

First, find the earliest available date:

SELECT MIN(visited_on)
FROM daily_sales;

Then add six days:

DATE_ADD(
    MIN(visited_on),
    INTERVAL 6 DAY
)

This returns January 7.

Therefore, the output starts from January 7.


STEP 6: CALCULATE TOTAL AND AVERAGE

Calculate the seven-day total:

SUM(d2.daily_amount)

Calculate the average:

ROUND(SUM(d2.daily_amount) / 7, 2)

The division is by seven because we are calculating
average daily sales across seven calendar days.


7. ALTERNATIVE SQL SOLUTION USING WINDOW FUNCTIONS
---------------------------------------------------------

We can also solve this problem using analytical
window functions.

SQL:

WITH daily_sales AS
(
    SELECT
        visited_on,
        SUM(amount) AS daily_amount
    FROM Customer
    GROUP BY visited_on
),

rolling_sales AS
(
    SELECT
        visited_on,

        SUM(daily_amount) OVER
        (
            ORDER BY visited_on
            ROWS BETWEEN 6 PRECEDING
                     AND CURRENT ROW
        ) AS amount,

        ROW_NUMBER() OVER
        (
            ORDER BY visited_on
        ) AS rn

    FROM daily_sales
)

SELECT
    visited_on,
    amount,
    ROUND(amount / 7, 2) AS average_amount
FROM rolling_sales
WHERE rn >= 7
ORDER BY visited_on;

Explanation:

ROWS BETWEEN 6 PRECEDING AND CURRENT ROW

This takes the current row and previous six rows.

ROW_NUMBER() assigns a sequence number to each date.

The condition rn >= 7 removes the first six
incomplete windows.

This works for the given problem because the input
guarantees at least one customer every day.


8. ALTERNATIVE SQL SOLUTION USING CORRELATED DATE RANGE
---------------------------------------------------------

Another approach is to use a correlated subquery
to calculate the seven-day total for each date.

SQL:

WITH daily_sales AS
(
    SELECT
        visited_on,
        SUM(amount) AS daily_amount
    FROM Customer
    GROUP BY visited_on
)

SELECT
    d1.visited_on,

    (
        SELECT SUM(d2.daily_amount)
        FROM daily_sales d2
        WHERE d2.visited_on BETWEEN
              DATE_SUB(d1.visited_on, INTERVAL 6 DAY)
              AND d1.visited_on
    ) AS amount,

    ROUND(
        (
            SELECT SUM(d2.daily_amount)
            FROM daily_sales d2
            WHERE d2.visited_on BETWEEN
                  DATE_SUB(d1.visited_on, INTERVAL 6 DAY)
                  AND d1.visited_on
        ) / 7,
        2
    ) AS average_amount

FROM daily_sales d1

WHERE d1.visited_on >=
(
    SELECT DATE_ADD(MIN(visited_on), INTERVAL 6 DAY)
    FROM daily_sales
)

ORDER BY d1.visited_on;


9. IMPORTANT SQL CONCEPTS
---------------------------------------------------------

Concept             Purpose
---------------------------------------------------------
CTE                 Stores intermediate daily sales
GROUP BY            Aggregates sales by date
Self JOIN           Matches current date with previous
                    six days
SUM()               Calculates total sales
DATE_SUB()          Calculates the starting date
DATE_ADD()          Finds first eligible output date
BETWEEN             Filters the seven-day date range
ROUND()             Rounds average to two decimal places
Window Function     Calculates rolling aggregation
ROW_NUMBER()        Identifies the first six records


10. COMMON MISTAKES
---------------------------------------------------------

1. Not aggregating customer transactions by date before
   calculating rolling sales.

2. Using six days instead of seven days.

3. Including the first six days in the output.

4. Dividing by the number of customer records instead
   of seven.

5. Forgetting to round the average to two decimal places.

6. Assuming six preceding rows always represent six
   calendar days when dates are missing.

7. Forgetting that multiple customers can visit on
   the same date.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Calculate a rolling three-day sales total.

2. Calculate a rolling 30-day revenue average.

3. Find the highest seven-day sales period.

4. Calculate the moving average of daily transactions.

5. Find dates where seven-day revenue exceeds 1,000.

6. Solve the problem using a calendar table and
   a window function.


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important SQL analytical pattern:

Daily Aggregation
       |
Rolling Date Range
       |
Self JOIN
       |
SUM()
       |
Average Calculation

Rolling aggregations are widely used in enterprise
data warehousing, banking transaction analysis,
financial reporting, retail analytics and business
performance dashboards.


=========================================================
END OF LEETCODE 1321 – RESTAURANT GROWTH
=========================================================
```