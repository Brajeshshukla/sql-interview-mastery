# LeetCode 1132 – Reported Posts II

**Difficulty:** Hard  
**Topics:** SQL Aggregation, LEFT JOIN, DISTINCT, GROUP BY, AVG, ROUND
GitHub path: 06-LeetCode/Hard/1132-reported-posts-ii.sql

## 1. Problem Statement

Write an SQL query to find the average daily percentage of posts that were reported as spam and later removed.

For each date:

- Count the distinct posts reported as spam.
- Count how many of those posts were removed.
- Calculate the percentage of removed posts.

Finally, calculate the average of the daily percentages and round the result to 2 decimal places.

## 2. Table Structure

### Actions

| Column | Data type | Description |
|---|---|---|
| user_id | int | User ID |
| post_id | int | Post ID |
| action_date | date | Date of action |
| action | enum | Action type |
| extra | varchar | Additional information |

### Removals

| Column | Data type | Description |
|---|---|---|
| post_id | int | Removed post ID |
| remove_date | date | Removal date |

## 3. Sample Data

### Actions

| user_id | post_id | action_date | action | extra |
|---:|---:|---|---|---|
| 1 | 1 | 2019-07-01 | report | spam |
| 2 | 2 | 2019-07-01 | report | spam |
| 3 | 3 | 2019-07-01 | report | spam |
| 4 | 4 | 2019-07-02 | report | spam |
| 5 | 5 | 2019-07-02 | report | racism |
| 6 | 6 | 2019-07-02 | view | NULL |
| 7 | 7 | 2019-07-03 | report | spam |
| 8 | 8 | 2019-07-03 | report | spam |

### Removals

| post_id | remove_date |
|---:|---|
| 1 | 2019-07-02 |
| 3 | 2019-07-04 |
| 4 | 2019-07-05 |
| 7 | 2019-07-06 |

## 4. Expected Output

| average_daily_percent |
|---:|
| 72.22 |

## 5. Recommended SQL Solution

```sql
SELECT
    ROUND(AVG(daily_percentage), 2) AS average_daily_percent
FROM
(
    SELECT
        a.action_date,
        COUNT(DISTINCT r.post_id) * 100.0
            / COUNT(DISTINCT a.post_id) AS daily_percentage
    FROM Actions a
    LEFT JOIN Removals r
        ON a.post_id = r.post_id
    WHERE a.action = 'report'
      AND a.extra = 'spam'
    GROUP BY a.action_date
) daily_report;
```

## 6. Step-by-Step Explanation

### Step 1: Filter spam reports

```sql
SELECT *
FROM Actions
WHERE action = 'report'
  AND extra = 'spam';
```

Only spam reports are considered. Other actions and report reasons are excluded.

### Step 2: Join with Removals

```sql
SELECT
    a.action_date,
    a.post_id,
    r.post_id AS removed_post_id
FROM Actions a
LEFT JOIN Removals r
    ON a.post_id = r.post_id
WHERE a.action = 'report'
  AND a.extra = 'spam';
```

We use `LEFT JOIN` because we need to retain all spam-reported posts, including posts that were not removed.

A non-NULL `r.post_id` indicates that the post was removed.

### Step 3: Calculate daily percentages

```sql
SELECT
    a.action_date,
    COUNT(DISTINCT r.post_id) AS removed_posts,
    COUNT(DISTINCT a.post_id) AS reported_posts,
    COUNT(DISTINCT r.post_id) * 100.0
        / COUNT(DISTINCT a.post_id) AS daily_percentage
FROM Actions a
LEFT JOIN Removals r
    ON a.post_id = r.post_id
WHERE a.action = 'report'
  AND a.extra = 'spam'
GROUP BY a.action_date;
```

Intermediate results:

| Date | Reported posts | Removed posts | Daily percentage |
|---|---:|---:|---:|
| 2019-07-01 | 3 | 2 | 66.67 |
| 2019-07-02 | 1 | 1 | 100.00 |
| 2019-07-03 | 2 | 1 | 50.00 |

### Step 4: Calculate the average

```sql
SELECT
    ROUND(AVG(daily_percentage), 2)
FROM
(
    -- Daily percentage query
) t;
```

Calculation:

`(66.67 + 100.00 + 50.00) / 3 = 72.22`

## 7. Important SQL Concepts

| Concept | Purpose |
|---|---|
| LEFT JOIN | Keeps all spam-reported posts |
| COUNT(DISTINCT) | Counts unique posts |
| GROUP BY | Calculates daily percentages |
| AVG() | Calculates average daily percentage |
| ROUND() | Rounds the final result |
| 100.0 | Ensures decimal arithmetic |

## 8. Common Mistakes

1. Using INNER JOIN and excluding posts that were not removed.
2. Using COUNT(*) instead of COUNT(DISTINCT post_id).
3. Forgetting to filter `extra = 'spam'`.
4. Calculating an overall percentage instead of averaging daily percentages.
5. Using integer arithmetic and losing decimal precision.

## 9. Practice Questions

1. Find the total number of distinct spam-reported posts.
2. Find the number of removed posts for each date.
3. Explain why COUNT(DISTINCT) is required.
4. What would happen if INNER JOIN were used?
5. How would you calculate the daily percentage using conditional aggregation?

## 10. Key Takeaway

The core SQL pattern is:

**Filter → Join → Group → Calculate percentage → Average**

This pattern is useful in operational reporting, data-quality monitoring and analytical data warehousing.