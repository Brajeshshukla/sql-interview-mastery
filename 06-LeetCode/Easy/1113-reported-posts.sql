

# LeetCode 1113 – Reported Posts

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1113-reported-posts.sql`  
---

## 1. Problem Understanding

We are given a table named `Actions`.

It contains information about user actions on social media posts.

A user can perform different actions, such as:

- View a post.
- Like a post.
- Report a post.
- Share a post.

Our task is to find the **number of distinct posts reported on each day**.

Important requirements:

1. Consider only records where `action = 'report'`.
2. Count each post only once per day.
3. Ignore the `extra` column for this problem.
4. Return the report date and the number of reported posts.

## 2. Table Structure

**Table: Actions**

| Column | Data Type | Description |
|---|---|---|
| user_id | INT | User identifier |
| post_id | INT | Post identifier |
| action_date | DATE | Date when action occurred |
| action | ENUM | Type of action |
| extra | VARCHAR | Additional information |

The primary key is the combination of `user_id`, `post_id`, `action_date`, and `action`.

## 3. Sample Data

| user_id | post_id | action_date | action | extra |
|---:|---:|---|---|---|
| 1 | 1 | 2019-07-01 | view | NULL |
| 1 | 1 | 2019-07-01 | report | spam |
| 2 | 2 | 2019-07-04 | view | NULL |
| 2 | 2 | 2019-07-04 | report | spam |
| 3 | 4 | 2019-07-04 | view | NULL |
| 3 | 4 | 2019-07-04 | report | spam |
| 4 | 3 | 2019-07-02 | view | NULL |
| 4 | 3 | 2019-07-02 | report | spam |
| 5 | 2 | 2019-07-04 | report | spam |

## 4. Expected Output

| action_date | report_count |
|---|---:|
| 2019-07-01 | 1 |
| 2019-07-02 | 1 |
| 2019-07-04 | 2 |

**Explanation:**

Let's consider the report records only.

| user_id | post_id | action_date | action |
|---:|---:|---|---|
| 1 | 1 | 2019-07-01 | report |
| 2 | 2 | 2019-07-04 | report |
| 3 | 4 | 2019-07-04 | report |
| 4 | 3 | 2019-07-02 | report |
| 5 | 2 | 2019-07-04 | report |

On July 4, post 2 was reported by two users. However, it must be counted only once.

Therefore:

| action_date | Distinct reported posts | Count |
|---|---|---:|
| 2019-07-01 | 1 | 1 |
| 2019-07-02 | 3 | 1 |
| 2019-07-04 | 2, 4 | 2 |

## 5. Understand the Logic Before Writing SQL

We need to perform three operations:

1. Filter records where the action is `report`.
2. Group records by `action_date`.
3. Count distinct `post_id` values within each date.

The important SQL concept is:

`COUNT(DISTINCT post_id)`

Why do we need DISTINCT?

Because the same post may be reported by multiple users on the same day. We must count that post only once for that day.

## 6. Recommended SQL Solution

```sql id="p8m4qx"
SELECT
    action_date,
    COUNT(DISTINCT post_id) AS report_count
FROM Actions
WHERE action = 'report'
GROUP BY action_date;
```

## 7. Step-by-Step Explanation

### Step 1: Read the Actions table

```sql id="m3v8kp"
FROM Actions
```

We read the user activity records.

### Step 2: Filter only report actions

```sql id="q7n2wx"
WHERE action = 'report'
```

This removes view, like, and other actions.

Intermediate result:

| user_id | post_id | action_date | action |
|---:|---:|---|---|
| 1 | 1 | 2019-07-01 | report |
| 2 | 2 | 2019-07-04 | report |
| 3 | 4 | 2019-07-04 | report |
| 4 | 3 | 2019-07-02 | report |
| 5 | 2 | 2019-07-04 | report |

### Step 3: Group by action date

```sql id="n6w9zr"
GROUP BY action_date
```

This creates one group for every date on which a report occurred.

### Step 4: Count distinct posts

```sql id="v4k8my"
COUNT(DISTINCT post_id)
```

For July 4, the post IDs are:

`2, 4, 2`

After removing duplicates:

`2, 4`

The count is 2.

### Step 5: Final result

| action_date | report_count |
|---|---:|
| 2019-07-01 | 1 |
| 2019-07-02 | 1 |
| 2019-07-04 | 2 |

## 8. Alternative SQL Solution – Using a CTE

We can separate filtering and aggregation using a CTE.

```sql id="b5n8qx"
WITH reported_posts AS
(
    SELECT
        action_date,
        post_id
    FROM Actions
    WHERE action = 'report'
)
SELECT
    action_date,
    COUNT(DISTINCT post_id) AS report_count
FROM reported_posts
GROUP BY action_date;
```

**Explanation:**

1. The CTE selects only report records.
2. The outer query groups them by date.
3. COUNT(DISTINCT) counts unique posts for each date.

## 9. Alternative SQL Solution – Using a DISTINCT Subquery

We can remove duplicates first and then count the rows.

```sql id="r6m2vz"
SELECT
    action_date,
    COUNT(*) AS report_count
FROM
(
    SELECT DISTINCT
        action_date,
        post_id
    FROM Actions
    WHERE action = 'report'
) reported_posts
GROUP BY action_date;
```

**Explanation:**

The inner query returns unique combinations of date and post ID.

The outer query counts those combinations for each date.

This produces the same result as the recommended solution.

## 10. Common Mistakes

**Mistake 1: Using COUNT(*) directly**

```sql id="k4p8nx"
COUNT(*)
```

This counts all report records, including repeated reports for the same post on the same date.

**Mistake 2: Forgetting the action filter**

Without `WHERE action = 'report'`, views and likes would also be counted.

**Mistake 3: Using DISTINCT on the wrong column**

We need distinct post IDs within each date, not distinct users.

**Mistake 4: Grouping by post_id and action_date**

That would return separate rows for individual posts instead of one row per date.

**Mistake 5: Counting distinct posts across all dates**

The count must restart for each action date.

## 11. SQL Concepts Learned

1. WHERE clause
2. GROUP BY
3. COUNT()
4. COUNT(DISTINCT)
5. CTE
6. DISTINCT subquery
7. Filtering before aggregation
8. Aggregation at multiple levels

## 12. Practical Data Engineering Example

In a banking application, we may maintain a customer complaint or fraud-reporting activity table.

We might need to calculate the number of unique transactions reported on each day.

For example:

```sql id="w7m3qp"
SELECT
    report_date,
    COUNT(DISTINCT transaction_id) AS reported_transactions
FROM CUSTOMER_REPORTS
WHERE report_type = 'FRAUD'
GROUP BY report_date;
```

This pattern is useful for daily operational dashboards and fraud monitoring reports.

## 13. Practice Questions

1. Count the total number of report records per day.
2. Count distinct users who reported posts each day.
3. Find the date with the highest number of reported posts.
4. Count distinct posts reported for each report type.
5. Find posts reported by more than one user on the same day.

## 14. Final Takeaways

- Filter report records using WHERE.
- Group records by action date.
- Use COUNT(DISTINCT post_id) to avoid duplicate post counting.
- DISTINCT is especially important when multiple users can report the same post.
- Apply filtering before aggregation.

**Recommended solution:** WHERE + GROUP BY + COUNT(DISTINCT).



