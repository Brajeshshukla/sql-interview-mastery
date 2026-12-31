# LeetCode 1179 – Reformat Department Table

**Difficulty:** Easy  
**Topics:** CASE, SUM(), GROUP BY, Conditional Aggregation, Pivoting
GitHub Path: 06-LeetCode/Easy/1179-reformat-department-table.sql

## 1. Problem Statement

You are given a table named `Department` containing department sales for different months.

Write a SQL query to reformat the table so that each department appears in one row, with separate columns for each month.

The output must contain:

- `id`
- `Jan_Revenue`
- `Feb_Revenue`
- `Mar_Revenue`
- `Apr_Revenue`
- `May_Revenue`
- `Jun_Revenue`
- `Jul_Revenue`
- `Aug_Revenue`
- `Sep_Revenue`
- `Oct_Revenue`
- `Nov_Revenue`
- `Dec_Revenue`

If a department has no sales for a particular month, return NULL for that month's revenue.

## 2. Table Structure

### Department

| Column | Data type | Description |
|---|---|---|
| id | int | Department ID |
| revenue | int | Department revenue |
| month | varchar | Month of revenue |

## 3. Sample Data

### Department

| id | revenue | month |
|---:|---:|---|
| 1 | 8000 | Jan |
| 2 | 9000 | Jan |
| 3 | 10000 | Feb |
| 1 | 7000 | Feb |
| 1 | 6000 | Mar |

## 4. Expected Output

| id | Jan_Revenue | Feb_Revenue | Mar_Revenue | Apr_Revenue | May_Revenue | Jun_Revenue | Jul_Revenue | Aug_Revenue | Sep_Revenue | Oct_Revenue | Nov_Revenue | Dec_Revenue |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 8000 | 7000 | 6000 | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL |
| 2 | 9000 | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL |
| 3 | NULL | 10000 | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL |

## 5. Recommended SQL Solution

```sql
SELECT
    id,
    SUM(CASE WHEN month = 'Jan' THEN revenue END) AS Jan_Revenue,
    SUM(CASE WHEN month = 'Feb' THEN revenue END) AS Feb_Revenue,
    SUM(CASE WHEN month = 'Mar' THEN revenue END) AS Mar_Revenue,
    SUM(CASE WHEN month = 'Apr' THEN revenue END) AS Apr_Revenue,
    SUM(CASE WHEN month = 'May' THEN revenue END) AS May_Revenue,
    SUM(CASE WHEN month = 'Jun' THEN revenue END) AS Jun_Revenue,
    SUM(CASE WHEN month = 'Jul' THEN revenue END) AS Jul_Revenue,
    SUM(CASE WHEN month = 'Aug' THEN revenue END) AS Aug_Revenue,
    SUM(CASE WHEN month = 'Sep' THEN revenue END) AS Sep_Revenue,
    SUM(CASE WHEN month = 'Oct' THEN revenue END) AS Oct_Revenue,
    SUM(CASE WHEN month = 'Nov' THEN revenue END) AS Nov_Revenue,
    SUM(CASE WHEN month = 'Dec' THEN revenue END) AS Dec_Revenue
FROM Department
GROUP BY id
ORDER BY id;
```

## 6. Step-by-Step Explanation

### Step 1: Understand the requirement

The original table stores each department's monthly revenue in separate rows.

We need to transform rows into columns. This operation is known as **pivoting**.

### Step 2: Understand CASE

Example:

```sql
CASE
    WHEN month = 'Jan' THEN revenue
END
```

For January rows, it returns the revenue. For other months, it returns NULL.

### Step 3: Understand SUM

```sql
SUM(CASE WHEN month = 'Jan' THEN revenue END)
```

SUM ignores NULL values and returns the January revenue for each department.

### Step 4: Group by department

```sql
GROUP BY id
```

This produces one output row for each department.

### Step 5: Repeat for all months

We create 12 conditional aggregation expressions, one for each month.

## 7. Alternative SQL Solution Using MAX()

```sql
SELECT
    id,
    MAX(CASE WHEN month = 'Jan' THEN revenue END) AS Jan_Revenue,
    MAX(CASE WHEN month = 'Feb' THEN revenue END) AS Feb_Revenue,
    MAX(CASE WHEN month = 'Mar' THEN revenue END) AS Mar_Revenue,
    MAX(CASE WHEN month = 'Apr' THEN revenue END) AS Apr_Revenue,
    MAX(CASE WHEN month = 'May' THEN revenue END) AS May_Revenue,
    MAX(CASE WHEN month = 'Jun' THEN revenue END) AS Jun_Revenue,
    MAX(CASE WHEN month = 'Jul' THEN revenue END) AS Jul_Revenue,
    MAX(CASE WHEN month = 'Aug' THEN revenue END) AS Aug_Revenue,
    MAX(CASE WHEN month = 'Sep' THEN revenue END) AS Sep_Revenue,
    MAX(CASE WHEN month = 'Oct' THEN revenue END) AS Oct_Revenue,
    MAX(CASE WHEN month = 'Nov' THEN revenue END) AS Nov_Revenue,
    MAX(CASE WHEN month = 'Dec' THEN revenue END) AS Dec_Revenue
FROM Department
GROUP BY id
ORDER BY id;
```

`MAX()` works here because the LeetCode table has at most one record per department per month.

## 8. Important SQL Concepts

| Concept | Purpose |
|---|---|
| CASE | Selects revenue for a particular month |
| SUM() | Aggregates monthly revenue |
| MAX() | Alternative aggregation |
| GROUP BY | Produces one row per department |
| Conditional aggregation | Converts rows into columns |
| Pivoting | Changes the structure of the result |

## 9. Common Mistakes

1. Forgetting to group by department ID.
2. Using `ELSE 0` when NULL is required for missing months.
3. Forgetting one or more months.
4. Using incorrect column aliases.
5. Returning multiple rows for the same department.

## 10. Practice Questions

1. Pivot employee salaries by department.
2. Convert quarterly sales into four columns.
3. Calculate total annual revenue for each department.
4. Replace missing monthly revenue with zero.
5. Pivot product sales by region.

## 11. Key Takeaway

This problem teaches an important SQL pattern:

**CASE → Aggregate Function → GROUP BY → Pivoting**

Conditional aggregation is widely used in banking reports, financial dashboards, data warehousing and monthly business reporting.