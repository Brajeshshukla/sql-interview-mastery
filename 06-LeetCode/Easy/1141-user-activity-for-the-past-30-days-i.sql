# LeetCode 1141 – User Activity for the Past 30 Days I

**Difficulty:** Easy  
**Topics:** Date Filtering, COUNT DISTINCT, GROUP BY, Aggregate Functions
GitHub Path: 06-LeetCode/Easy/1141-user-activity-for-the-past-30-days-i.sql
## 1. Problem Statement

Write a SQL query to find the daily active user count for a 30-day period ending on **2019-07-27**, inclusive.

A user is considered active on a day if they performed at least one activity on that day.

Return:

- `day`: The activity date.
- `active_users`: Number of distinct users active on that date.

Only include dates with at least one activity.

## 2. Table Structure

### Activity

| Column | Data type | Description |
|---|---|---|
| user_id | int | User ID |
| session_id | int | Session ID |
| activity_date | date | Date of activity |
| activity_type | enum | Type of activity |

Possible activity types include:

- open_session
- end_session
- scroll_down
- send_message

## 3. Sample Data

### Activity

| user_id | session_id | activity_date | activity_type |
|---:|---:|---|---|
| 1 | 1 | 2019-07-20 | open_session |
| 1 | 1 | 2019-07-20 | scroll_down |
| 2 | 4 | 2019-07-20 | open_session |
| 2 | 4 | 2019-07-21 | send_message |
| 3 | 2 | 2019-06-25 | open_session |
| 3 | 2 | 2019-07-27 | end_session |
| 4 | 3 | 2019-07-27 | open_session |
| 4 | 3 | 2019-07-27 | scroll_down |

## 4. Expected Output

| day | active_users |
|---|---:|
| 2019-07-20 | 2 |
| 2019-07-21 | 1 |
| 2019-07-27 | 2 |

## 5. Recommended SQL Solution

```sql
SELECT
    activity_date AS day,
    COUNT(DISTINCT user_id) AS active_users
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27'
GROUP BY activity_date;
```

## 6. Step-by-Step Explanation

### Step 1: Understand the date range

The ending date is 2019-07-27.

We need the last 30 days, including the ending date.

Therefore:

- Start date: 2019-06-28
- End date: 2019-07-27

Both dates are included.

### Step 2: Filter activity records

```sql
SELECT *
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27';
```

This excludes the activity on 2019-06-25.

### Step 3: Group by activity date

```sql
SELECT
    activity_date,
    COUNT(DISTINCT user_id)
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27'
GROUP BY activity_date;
```

### Step 4: Understand COUNT(DISTINCT)

For 2019-07-20, user 1 performed two activities, but must be counted only once.

Therefore:

- User 1 = 1
- User 2 = 1
- Total active users = 2

## 7. Alternative SQL Solution Using Date Functions

```sql
SELECT
    activity_date AS day,
    COUNT(DISTINCT user_id) AS active_users
FROM Activity
WHERE activity_date > DATE_SUB('2019-07-27', INTERVAL 30 DAY)
  AND activity_date <= '2019-07-27'
GROUP BY activity_date;
```

This is a MySQL-specific alternative.

## 8. Important SQL Concepts

| SQL concept | Purpose |
|---|---|
| WHERE | Filters the 30-day period |
| BETWEEN | Includes both boundary dates |
| GROUP BY | Groups activity by date |
| COUNT(DISTINCT) | Counts each user once per day |
| DATE_SUB | Calculates a date relative to another date |

## 9. Common Mistakes

1. Using `COUNT(user_id)` instead of `COUNT(DISTINCT user_id)`.
2. Forgetting that the ending date is inclusive.
3. Including activity before the 30-day period.
4. Grouping only by user_id instead of activity_date.
5. Generating dates with zero activity even though the problem asks only for dates with activity.

## 10. Practice Questions

1. Find the total number of distinct users across the entire 30-day period.
2. Find the number of activity records for each date.
3. Find the date with the highest number of active users.
4. Find users who performed more than one activity on the same date.
5. Find the number of active users for each month.

## 11. Key Takeaway

This problem teaches an important SQL reporting pattern:

**Date filtering → GROUP BY date → COUNT DISTINCT users**

This pattern is commonly used in daily active user (DAU), monthly active user (MAU), application monitoring and business reporting.