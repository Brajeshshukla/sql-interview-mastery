

# LeetCode 1050 – Actors and Directors Who Cooperated At Least Three Times

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1050-actors-and-directors-who-cooperated-at-least-three-times.sql`  

---

## 1. Problem Understanding

We are given a table named `ActorDirector`.

It contains information about actors and directors who have worked together on different projects.

Our task is to find all pairs of actors and directors who have cooperated **at least three times**.

Return the `actor_id` and `director_id` for each qualifying pair.

## 2. Table Structure

**Table: ActorDirector**

| Column | Data Type | Description |
|---|---|---|
| actor_id | INT | Actor's ID |
| director_id | INT | Director's ID |
| timestamp | INT | Unique record identifier |

The combination of `actor_id`, `director_id`, and `timestamp` is the primary key.

## 3. Sample Data

| actor_id | director_id | timestamp |
|---:|---:|---:|
| 1 | 1 | 0 |
| 1 | 1 | 1 |
| 1 | 1 | 2 |
| 1 | 2 | 3 |
| 1 | 2 | 4 |
| 2 | 1 | 5 |
| 2 | 1 | 6 |

## 4. Expected Output

| actor_id | director_id |
|---:|---:|
| 1 | 1 |

**Explanation:**

Let's count how many times each actor-director pair worked together.

| actor_id | director_id | Cooperation count |
|---:|---:|---:|
| 1 | 1 | 3 |
| 1 | 2 | 2 |
| 2 | 1 | 2 |

Only actor 1 and director 1 have cooperated three times.

Therefore, the output contains:

`actor_id = 1, director_id = 1`

## 5. Understand the Logic Before Writing SQL

We need to perform three operations:

1. Group records by `actor_id` and `director_id`.
2. Count how many records exist for each pair.
3. Return only pairs whose count is at least 3.

Which SQL concepts can solve this?

- `GROUP BY` groups the actor-director combinations.
- `COUNT(*)` counts their cooperation records.
- `HAVING` filters the grouped results.

Remember:

**WHERE filters individual rows, whereas HAVING filters groups after aggregation.**

## 6. Recommended SQL Solution

```sql
SELECT
    actor_id,
    director_id
FROM ActorDirector
GROUP BY
    actor_id,
    director_id
HAVING COUNT(*) >= 3;
```

## 7. Step-by-Step Explanation

### Step 1: Select the required columns

```sql
SELECT
    actor_id,
    director_id
```

We need to return the actor and director IDs.

### Step 2: Group by both columns

```sql
FROM ActorDirector
GROUP BY
    actor_id,
    director_id
```

This creates a separate group for every unique actor-director combination.

For our sample data, the groups are:

**Group 1:** Actor 1 and Director 1

| actor_id | director_id | timestamp |
|---:|---:|---:|
| 1 | 1 | 0 |
| 1 | 1 | 1 |
| 1 | 1 | 2 |

**Group 2:** Actor 1 and Director 2

| actor_id | director_id | timestamp |
|---:|---:|---:|
| 1 | 2 | 3 |
| 1 | 2 | 4 |

**Group 3:** Actor 2 and Director 1

| actor_id | director_id | timestamp |
|---:|---:|---:|
| 2 | 1 | 5 |
| 2 | 1 | 6 |

### Step 3: Count records in each group

```sql
COUNT(*)
```

This counts the number of rows in each actor-director group.

Intermediate result:

| actor_id | director_id | COUNT(*) |
|---:|---:|---:|
| 1 | 1 | 3 |
| 1 | 2 | 2 |
| 2 | 1 | 2 |

### Step 4: Filter using HAVING

```sql
HAVING COUNT(*) >= 3
```

This condition retains only groups with three or more records.

| actor_id | director_id | COUNT(*) | Condition |
|---:|---:|---:|---|
| 1 | 1 | 3 | TRUE |
| 1 | 2 | 2 | FALSE |
| 2 | 1 | 2 | FALSE |

Only actor 1 and director 1 qualify.

## 8. Alternative SQL Solution – Using a CTE

We can also write the query using a Common Table Expression.

```sql
WITH cooperation_count AS
(
    SELECT
        actor_id,
        director_id,
        COUNT(*) AS total_cooperations
    FROM ActorDirector
    GROUP BY
        actor_id,
        director_id
)
SELECT
    actor_id,
    director_id
FROM cooperation_count
WHERE total_cooperations >= 3;
```

**Explanation:**

1. The CTE calculates the cooperation count for every pair.
2. The outer query reads the aggregated result.
3. The WHERE condition filters pairs with at least three cooperations.

This approach is useful when we want to reuse the aggregated result in a larger query.

## 9. Common Mistakes

**Mistake 1: Grouping only by actor_id**

```sql
GROUP BY actor_id
```

This combines records for different directors. We need to count each actor-director pair separately.

**Mistake 2: Using WHERE with COUNT()**

```sql
WHERE COUNT(*) >= 3
```

Aggregate conditions cannot be placed directly in WHERE at the same query level. Use HAVING.

**Mistake 3: Grouping by timestamp**

If we group by timestamp as well, each record becomes its own group because timestamp is unique.

**Mistake 4: Using COUNT(DISTINCT actor_id)**

We need to count cooperation records for each pair, not the number of distinct actors.

## 10. SQL Concepts Learned

1. GROUP BY with multiple columns
2. COUNT() aggregate function
3. HAVING clause
4. WHERE versus HAVING
5. Common Table Expression (CTE)
6. Filtering aggregated results

## 11. Practical Data Engineering Example

Imagine a banking system that records collaboration between employees and project managers.

A table might contain:

| employee_id | manager_id | project_id |
|---|---|---|

Suppose we need to identify employees who have worked with the same manager on at least three projects.

The same SQL pattern can be applied:

```sql
SELECT
    employee_id,
    manager_id,
    COUNT(*) AS total_projects
FROM EmployeeProjects
GROUP BY
    employee_id,
    manager_id
HAVING COUNT(*) >= 3;
```

This is a common aggregation pattern in reporting and data warehouse analysis.

## 12. Practice Questions

1. Find actor-director pairs who cooperated exactly three times.
2. Find pairs who cooperated more than three times.
3. Find the total number of cooperations for every actor-director pair.
4. Find actors who have cooperated with at least two different directors.
5. Find the director who has cooperated with the highest number of different actors.

## 13. Final Takeaways

- Use `GROUP BY` when counting records for unique combinations of columns.
- Use `COUNT(*)` to count records in each group.
- Use `HAVING` to filter aggregated results.
- When a problem asks for a minimum number of occurrences, think about `GROUP BY` and `HAVING`.

**Recommended solution:** GROUP BY with HAVING COUNT(*) >= 3.


