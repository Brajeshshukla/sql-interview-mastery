# LeetCode 511 – Game Play Analysis I

**Difficulty:** Easy  
**SQL Dialect:** MySQL  
**Category:** LeetCode SQL 50  
**Topics:** GROUP BY, MIN(), Aggregate Functions, Subquery, ROW_NUMBER()

**File:** `06-LeetCode/Easy/511-game-play-analysis-i.sql`

---

## 1. Problem Statement

Write a solution to report the first login date for each player.

Return the following columns:

- `player_id` – The player's ID.
- `first_login` – The first date when the player logged in.

The result can be returned in any order.

**Important:** A player can have multiple login records. We need to find the earliest login date for each player.

---

## 2. Table Structure

### Activity

| Column | Data Type |
|---|---|
| player_id | int |
| device_id | int |
| event_date | date |
| games_played | int |

**Column explanation:**

- `player_id`: Unique identifier of a player.
- `device_id`: Device used by the player.
- `event_date`: Date when the player logged in and played games.
- `games_played`: Number of games played on that date.

**Important:** A player can use multiple devices and can have multiple activity records.

We only need `player_id` and `event_date` for this problem.

---

## 3. Sample Data

### Activity

| player_id | device_id | event_date | games_played |
|---:|---:|---|---:|
| 1 | 2 | 2016-03-01 | 5 |
| 1 | 2 | 2016-05-02 | 6 |
| 2 | 3 | 2017-06-25 | 1 |
| 3 | 1 | 2016-03-02 | 0 |
| 3 | 4 | 2018-07-03 | 5 |

Let's understand the data.

**Player 1:**

- First login: 2016-03-01
- Second login: 2016-05-02

We need to return 2016-03-01.

**Player 2:**

- Only one activity record.
- First login: 2017-06-25.

**Player 3:**

- First login: 2016-03-02
- Second login: 2018-07-03

We need to return 2016-03-02.

---

## 4. Expected Output

| player_id | first_login |
|---:|---|
| 1 | 2016-03-01 |
| 2 | 2017-06-25 |
| 3 | 2016-03-02 |

**Explanation:**

For every player, we return the earliest event_date.

Player 1 has two activity records, so we select the earlier date.

Player 2 has only one activity record, so that date is automatically the first login.

Player 3 also has two records, and we select the earlier date.

---

## 5. Solution 1 – Using GROUP BY and MIN()

This is the recommended and simplest solution.

```sql
SELECT
    player_id,
    MIN(event_date) AS first_login
FROM Activity
GROUP BY player_id;
```

---

## 6. Understand the Query Step by Step

### Step 1 – Understand GROUP BY

```sql
GROUP BY player_id
```

This groups all activity records belonging to the same player.

For example, consider Player 1:

| player_id | event_date |
|---:|---|
| 1 | 2016-03-01 |
| 1 | 2016-05-02 |

Both records belong to Player 1, so they form one group.

Similarly, all records belonging to Player 2 form another group.

All records belonging to Player 3 form another group.

### Step 2 – Understand MIN()

```sql
MIN(event_date)
```

`MIN()` returns the smallest value from the specified column.

When applied to a DATE column, it returns the earliest date.

Example:

```sql
SELECT
    MIN(event_date)
FROM Activity
WHERE player_id = 1;
```

Output:

| MIN(event_date) |
|---|
| 2016-03-01 |

Because 2016-03-01 is earlier than 2016-05-02.

### Step 3 – Combine GROUP BY and MIN()

```sql
SELECT
    player_id,
    MIN(event_date) AS first_login
FROM Activity
GROUP BY player_id;
```

Here:

1. GROUP BY creates a separate group for every player.
2. MIN(event_date) finds the earliest login date in each group.
3. The result contains one row per player.
4. `AS first_login` gives the calculated column its required output name.

---

## 7. Understand the Execution with Sample Data

Let's examine the input:

| player_id | event_date |
|---:|---|
| 1 | 2016-03-01 |
| 1 | 2016-05-02 |
| 2 | 2017-06-25 |
| 3 | 2016-03-02 |
| 3 | 2018-07-03 |

After grouping by player_id:

**Player 1**

| player_id | event_date |
|---:|---|
| 1 | 2016-03-01 |
| 1 | 2016-05-02 |

MIN(event_date) = 2016-03-01

**Player 2**

| player_id | event_date |
|---:|---|
| 2 | 2017-06-25 |

MIN(event_date) = 2017-06-25

**Player 3**

| player_id | event_date |
|---:|---|
| 3 | 2016-03-02 |
| 3 | 2018-07-03 |

MIN(event_date) = 2016-03-02

Final result:

| player_id | first_login |
|---:|---|
| 1 | 2016-03-01 |
| 2 | 2017-06-25 |
| 3 | 2016-03-02 |

---

## 8. Solution 2 – Using ROW_NUMBER()

We can also solve the problem using the ROW_NUMBER() window function.

```sql
SELECT
    player_id,
    event_date AS first_login
FROM
(
    SELECT
        player_id,
        event_date,
        ROW_NUMBER() OVER
        (
            PARTITION BY player_id
            ORDER BY event_date ASC
        ) AS rn
    FROM Activity
) ranked_activity
WHERE rn = 1;
```

### What is ROW_NUMBER()?

`ROW_NUMBER()` assigns a unique sequential number to each row.

### Understand PARTITION BY

```sql
PARTITION BY player_id
```

This divides the records into separate groups for each player.

### Understand ORDER BY

```sql
ORDER BY event_date ASC
```

This sorts activity records from the earliest date to the latest date.

### Understand ROW_NUMBER()

```sql
ROW_NUMBER() OVER
(
    PARTITION BY player_id
    ORDER BY event_date ASC
)
```

For Player 1:

| player_id | event_date | rn |
|---:|---|---:|
| 1 | 2016-03-01 | 1 |
| 1 | 2016-05-02 | 2 |

For Player 3:

| player_id | event_date | rn |
|---:|---|---:|
| 3 | 2016-03-02 | 1 |
| 3 | 2018-07-03 | 2 |

Finally:

```sql
WHERE rn = 1
```

This returns only the first activity record for each player.

**Difference between MIN() and ROW_NUMBER():**

- MIN() returns the earliest date.
- ROW_NUMBER() identifies the entire first row after sorting.

For this problem, MIN() is simpler because we only need the first login date.

---

## 9. Solution 3 – Using Correlated Subquery

We can also solve the problem using a correlated subquery.

```sql
SELECT
    a.player_id,
    a.event_date AS first_login
FROM Activity a
WHERE a.event_date =
(
    SELECT MIN(a2.event_date)
    FROM Activity a2
    WHERE a2.player_id = a.player_id
);
```

### How does the correlated subquery work?

Look at the inner query:

```sql
SELECT MIN(a2.event_date)
FROM Activity a2
WHERE a2.player_id = a.player_id;
```

Notice this condition:

```sql
a2.player_id = a.player_id
```

- `a2` belongs to the inner query.
- `a` belongs to the outer query.

The inner query finds the minimum event_date for the player in the current outer row.

For Player 1:

```sql
SELECT MIN(event_date)
FROM Activity
WHERE player_id = 1;
```

Result: 2016-03-01.

The outer query retains the row whose event_date equals this minimum date.

The same process applies to every player.

**Important:** This solution returns all rows matching the minimum date. In this problem, the LeetCode Activity table has one record per player per date.

---

## 10. Important SQL Concepts

### GROUP BY

Groups records based on one or more columns.

```sql
SELECT
    player_id
FROM Activity
GROUP BY player_id;
```

### MIN()

Returns the smallest value from a column.

```sql
SELECT
    MIN(event_date)
FROM Activity;
```

### MAX()

Returns the largest value from a column.

```sql
SELECT
    MAX(event_date)
FROM Activity;
```

### ROW_NUMBER()

Assigns a unique sequence number to each row within the specified ordering.

```sql
ROW_NUMBER() OVER
(
    PARTITION BY player_id
    ORDER BY event_date
)
```

### Correlated Subquery

An inner query that refers to a column from the outer query.

```sql
SELECT *
FROM Activity a
WHERE event_date =
(
    SELECT MIN(event_date)
    FROM Activity a2
    WHERE a2.player_id = a.player_id
);
```

---

## 11. Common Mistakes

### Mistake 1 – Using MAX() instead of MIN()

```sql
SELECT
    player_id,
    MAX(event_date)
FROM Activity
GROUP BY player_id;
```

This returns the latest login date, not the first login date.

Correct:

```sql
SELECT
    player_id,
    MIN(event_date)
FROM Activity
GROUP BY player_id;
```

### Mistake 2 – Forgetting GROUP BY

```sql
SELECT
    player_id,
    MIN(event_date)
FROM Activity;
```

This does not calculate the minimum date separately for each player. In MySQL with ONLY_FULL_GROUP_BY enabled, the query is invalid.

Correct:

```sql
SELECT
    player_id,
    MIN(event_date)
FROM Activity
GROUP BY player_id;
```

### Mistake 3 – Using ORDER BY without GROUP BY or a row filter

```sql
SELECT *
FROM Activity
ORDER BY event_date;
```

This sorts all activity records, but it does not return only the first login for each player.

### Mistake 4 – Using ROW_NUMBER() without PARTITION BY

```sql
ROW_NUMBER() OVER
(
    ORDER BY event_date
)
```

This ranks all players together.

We need to restart the ranking separately for each player.

Correct:

```sql
ROW_NUMBER() OVER
(
    PARTITION BY player_id
    ORDER BY event_date
)
```

### Mistake 5 – Confusing first login with first device

The problem asks for the earliest login date, not the first device used.

We do not need `device_id` for this solution.

---

## 12. Practice Questions

Use the same Activity table.

1. Find the last login date for each player.
2. Find the total number of activity records for each player.
3. Find the total games played by each player.
4. Find the first and last login dates for every player.
5. Find players who logged in on more than one date.
6. Find players who played more than 10 games in total.
7. Find the number of distinct devices used by each player.
8. Find the player with the earliest first login date.

Try solving these using GROUP BY and aggregate functions.

---

## 13. Key Takeaways

1. `GROUP BY player_id` creates one group for every player.
2. `MIN(event_date)` identifies the earliest login date.
3. `MAX(event_date)` can be used to identify the latest login date.
4. `ROW_NUMBER()` can identify the first complete row within each player's activity.
5. `PARTITION BY` restarts window-function calculations for each player.
6. Correlated subqueries can calculate the earliest date for each outer player row.

**Recommended approach:** Master GROUP BY + MIN() first. It is the simplest and most efficient way to express the requirement of this problem.
