# LeetCode 1193 – Monthly Transactions I

**Difficulty:** Medium  
**Topics:** GROUP BY, DATE_FORMAT(), COUNT(), SUM(), Conditional Aggregation, CASE
GitHub Path: 06-LeetCode/Medium/1193-monthly-transactions-i.sql


## 1. Problem Statement

You are given a table named `Transactions` containing information about financial transactions.

Write a SQL query to find the following information for each month and country:

1. The number of transactions.
2. The total transaction amount.
3. The number of approved transactions.
4. The total amount of approved transactions.

Return the result grouped by month and country.

The output columns should be:

- `month`
- `country`
- `trans_count`
- `approved_count`
- `trans_total_amount`
- `approved_total_amount`

## 2. Table Structure

### Transactions

| Column | Data type | Description |
|---|---|---|
| id | int | Transaction ID |
| country | varchar | Country |
| state | enum | Transaction status |
| amount | int | Transaction amount |
| trans_date | date | Transaction date |

Possible values for `state`:

- approved
- declined

## 3. Sample Data

### Transactions

| id | country | state | amount | trans_date |
|---:|---|---|---:|---|
| 121 | US | approved | 1000 | 2018-12-18 |
| 122 | US | declined | 2000 | 2018-12-19 |
| 123 | US | approved | 2000 | 2019-01-01 |
| 124 | DE | approved | 2000 | 2019-01-07 |

## 4. Expected Output

| month | country | trans_count | approved_count | trans_total_amount | approved_total_amount |
|---|---|---:|---:|---:|---:|
| 2018-12 | US | 2 | 1 | 3000 | 1000 |
| 2019-01 | US | 1 | 1 | 2000 | 2000 |
| 2019-01 | DE | 1 | 1 | 2000 | 2000 |

## 5. Recommended SQL Solution

```sql id="c6a5x1"
SELECT
    DATE_FORMAT(trans_date, '%Y-%m') AS month,
    country,
    COUNT(*) AS trans_count,
    SUM(
        CASE
            WHEN state = 'approved' THEN 1
            ELSE 0
        END
    ) AS approved_count,
    SUM(amount) AS trans_total_amount,
    SUM(
        CASE
            WHEN state = 'approved' THEN amount
            ELSE 0
        END
    ) AS approved_total_amount
FROM Transactions
GROUP BY
    DATE_FORMAT(trans_date, '%Y-%m'),
    country;
```

## 6. Step-by-Step Explanation

### Step 1: Extract the year and month

```sql
SELECT
    DATE_FORMAT(trans_date, '%Y-%m') AS month
FROM Transactions;
```

Example:

| trans_date | month |
|---|---|
| 2018-12-18 | 2018-12 |
| 2018-12-19 | 2018-12 |
| 2019-01-01 | 2019-01 |
| 2019-01-07 | 2019-01 |

We use `%Y-%m` to extract the year and month.

### Step 2: Count total transactions

```sql
COUNT(*) AS trans_count
```

This counts all transactions for each month and country.

### Step 3: Count approved transactions

```sql
SUM(
    CASE
        WHEN state = 'approved' THEN 1
        ELSE 0
    END
) AS approved_count
```

The CASE expression assigns 1 to approved transactions and 0 to declined transactions.

### Step 4: Calculate total transaction amount

```sql
SUM(amount) AS trans_total_amount
```

This adds the amount of all transactions.

### Step 5: Calculate approved transaction amount

```sql
SUM(
    CASE
        WHEN state = 'approved' THEN amount
        ELSE 0
    END
) AS approved_total_amount
```

Only approved transaction amounts are included.

### Step 6: Group the results

```sql
GROUP BY
    DATE_FORMAT(trans_date, '%Y-%m'),
    country;
```

This creates one result row for each month and country combination.

## 7. Alternative SQL Solution Using COUNT and SUM

```sql id="7m0nq3"
SELECT
    DATE_FORMAT(trans_date, '%Y-%m') AS month,
    country,
    COUNT(id) AS trans_count,
    COUNT(
        CASE
            WHEN state = 'approved' THEN id
        END
    ) AS approved_count,
    SUM(amount) AS trans_total_amount,
    SUM(
        CASE
            WHEN state = 'approved' THEN amount
            ELSE 0
        END
    ) AS approved_total_amount
FROM Transactions
GROUP BY
    DATE_FORMAT(trans_date, '%Y-%m'),
    country;
```

Here, `COUNT(CASE WHEN ...)` counts only approved transactions because COUNT ignores NULL values.

## 8. Important SQL Concepts

| Concept | Purpose |
|---|---|
| DATE_FORMAT() | Extracts year and month |
| COUNT(*) | Counts total transactions |
| SUM() | Calculates total transaction amount |
| CASE | Applies conditional logic |
| GROUP BY | Groups by month and country |
| Conditional aggregation | Calculates approved transaction metrics |

## 9. Common Mistakes

1. Grouping only by month and forgetting country.
2. Counting only approved transactions in the total count.
3. Including declined transactions in approved amount.
4. Grouping by the complete date instead of year and month.
5. Forgetting the exact output column names.
6. Using `COUNT(CASE WHEN ... THEN 1 ELSE 0 END)`, which counts both 1 and 0 because neither is NULL.

## 10. Practice Questions

1. Find total transactions by country.
2. Find approved transaction amounts by country.
3. Calculate the approval percentage for each month and country.
4. Find the month with the highest transaction amount.
5. Find countries with more than 100 approved transactions.

## 11. Key Takeaway

This problem teaches an important analytical SQL pattern:

**Date formatting → Conditional aggregation → GROUP BY → SUM and COUNT**

This pattern is particularly useful in banking transaction monitoring, payment analytics, monthly financial reporting and data warehouse dashboards.