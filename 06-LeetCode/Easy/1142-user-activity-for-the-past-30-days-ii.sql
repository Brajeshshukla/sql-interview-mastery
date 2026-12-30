# LeetCode 1142 – User Activity for the Past 30 Days II

**Difficulty:** Easy  
**Topics:** COUNT DISTINCT, Aggregate Functions, Date Filtering, NULL Handling
GitHub Path: 06-LeetCode/Easy/1142-user-activity-for-the-past-30-days-ii.sql

## 1. Problem Statement

Write an SQL query to find the average number of sessions per user for the 30-day period ending on 2019-07-27, inclusive.

A session is identified by `session_id`.

Calculate:

Average sessions per user = Total distinct sessions / Total distinct users

Return the result rounded to 2 decimal places.

If there is no activity during the period, return 0.00.

## 2. Table Structure

### Activity

| Column | Data type | Description |
|---|---|---|
| user_id | int | User ID |
| session_id | int | Session ID |
| activity_date | date | Activity date |
| activity_type | enum | Type of activity |

Possible activity types:

- open_session
- end_session
- scroll_down
- send_message

## 3. Sample Data

### Activity

| user_id | session_id | activity_date | activity_type |
|---:|---:|---|---|
| 1 | 101 | 2019-07-20 | open_session |
| 1 | 101 | 2019-07-20 | scroll_down |
| 1 | 102 | 2019-07-21 | open_session |
| 1 | 102 | 2019-07-21 | end_session |
| 2 | 201 | 2019-07-22 | open_session |
| 2 | 201 | 2019-07-22 | send_message |
| 3 | 301 | 2019-06-25 | open_session |

## 4. Expected Output

| average_sessions_per_user |
|---:|
| 1.50 |

## 5. Recommended SQL Solution

```sql
SELECT
    IFNULL(
        ROUND(
            COUNT(DISTINCT session_id) /
            COUNT(DISTINCT user_id),
            2
        ),
        0.00
    ) AS average_sessions_per_user
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27';
```

## 6. Step-by-Step Explanation

### Step 1: Filter the last 30 days

```sql
SELECT *
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27';
```

The date range is inclusive.

- Start date: 2019-06-28
- End date: 2019-07-27

The activity on 2019-06-25 is excluded.

### Step 2: Count distinct sessions

```sql
SELECT
    COUNT(DISTINCT session_id) AS total_sessions
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27';
```

Result:

| total_sessions |
|---:|
| 3 |

Why 3?

- Session 101
- Session 102
- Session 201

Multiple activity records belonging to the same session should count only once.

### Step 3: Count distinct users

```sql
SELECT
    COUNT(DISTINCT user_id) AS total_users
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27';
```

Result:

| total_users |
|---:|
| 2 |

Users 1 and 2 are active during the specified period.

### Step 4: Calculate average sessions per user

Calculation:

3 distinct sessions / 2 distinct users = 1.50

### Step 5: Handle NULL using IFNULL

If there are no activity records, both counts are zero and division produces NULL.

`IFNULL()` ensures that the result is returned as 0.00.

## 7. Alternative SQL Solution

Using a CASE expression:

```sql
SELECT
    CASE
        WHEN COUNT(DISTINCT user_id) = 0
            THEN 0.00
        ELSE ROUND(
            COUNT(DISTINCT session_id) /
            COUNT(DISTINCT user_id),
            2
        )
    END AS average_sessions_per_user
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27';
```

## 8. Important SQL Concepts

| Concept | Purpose |
|---|---|
| COUNT(DISTINCT session_id) | Counts unique sessions |
| COUNT(DISTINCT user_id) | Counts unique users |
| ROUND() | Rounds the average to 2 decimal places |
| IFNULL() | Returns 0 when the result is NULL |
| BETWEEN | Filters the inclusive date range |

## 9. Difference Between LeetCode 1141 and 1142

| Feature | Problem 1141 | Problem 1142 |
|---|---|---|
| Objective | Daily active users | Average sessions per user |
| GROUP BY | Activity date | Not required |
| COUNT DISTINCT | User ID per day | Session ID and user ID |
| Aggregate | Daily user count | Overall average |
| Main concept | Daily active users | Average sessions |

## 10. Common Mistakes

1. Using COUNT(*) instead of COUNT(DISTINCT session_id).
2. Counting activity records rather than unique sessions.
3. Counting users without DISTINCT.
4. Forgetting the inclusive date range.
5. Not handling the case where no activity exists.
6. Calculating the average per day instead of average sessions per user.

## 11. Practice Questions

1. Calculate the total distinct sessions for each user.
2. Find the user with the maximum number of sessions.
3. Find the average sessions per user for each month.
4. Find users who have more than two distinct sessions.
5. Calculate the total activity records and compare them with distinct sessions.

## 12. Key Takeaway

This problem teaches an important analytical SQL pattern:

**Date filtering → COUNT DISTINCT → Division → ROUND → NULL handling**

This approach is useful for application analytics, customer engagement reporting and session-based metrics.