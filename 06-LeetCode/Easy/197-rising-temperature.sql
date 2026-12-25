# LeetCode 197 – Rising Temperature

**Difficulty:** Easy  
**SQL Dialect:** MySQL  
**Category:** LeetCode SQL 50  
**Topics:** Self JOIN, DATEDIFF(), Date Comparison, WHERE

**File:** `06-LeetCode/Easy/197-rising-temperature.sql`

---

## 1. Problem Statement

Write a solution to find all dates' IDs where the temperature is higher than the temperature on the previous day.

Return the IDs of those dates.

**Important conditions:**

- Compare the temperature with the previous calendar day.
- The previous day must exist in the Weather table.
- Return the ID of the current day when its temperature is higher.

---

## 2. Table Structure

### Weather

| Column | Data Type |
|---|---|
| id | int |
| recordDate | date |
| temperature | int |

---

## 3. Sample Data

### Weather

| id | recordDate | temperature |
|---:|---|---:|
| 1 | 2015-01-01 | 10 |
| 2 | 2015-01-02 | 25 |
| 3 | 2015-01-03 | 20 |
| 4 | 2015-01-04 | 30 |

---

## 4. Expected Output

| id |
|---:|
| 2 |
| 4 |

**Explanation:**

- 2015-01-02: Temperature increased from 10 to 25. Include ID 2.
- 2015-01-03: Temperature decreased from 25 to 20. Exclude ID 3.
- 2015-01-04: Temperature increased from 20 to 30. Include ID 4.

ID 1 is excluded because there is no previous day in the table.

---

## 5. Solution 1 – Using Self JOIN and DATEDIFF()

This is the recommended solution for this problem.

```sql
SELECT
    w1.id
FROM Weather w1
INNER JOIN Weather w2
    ON DATEDIFF(w1.recordDate, w2.recordDate) = 1
WHERE w1.temperature > w2.temperature;
```

---

## 6. Understand the Query Step by Step

### Step 1 – Understand Self JOIN

A self JOIN means joining a table with itself.

Here, we use the Weather table twice:

- `w1` represents the current day.
- `w2` represents the previous day.

```sql
FROM Weather w1
INNER JOIN Weather w2
```

We need two records to compare temperatures between consecutive dates.

### Step 2 – Understand DATEDIFF()

```sql
DATEDIFF(w1.recordDate, w2.recordDate) = 1
```

`DATEDIFF()` calculates the difference in days between two dates.

Syntax:

```sql
DATEDIFF(date1, date2)
```

It returns:

`date1 - date2`

Example:

```sql
SELECT DATEDIFF('2015-01-02', '2015-01-01');
```

Output:

| DATEDIFF |
|---:|
| 1 |

Therefore:

```sql
DATEDIFF(w1.recordDate, w2.recordDate) = 1
```

means the date in w1 is exactly one calendar day after the date in w2.

### Step 3 – Understand the temperature condition

```sql
WHERE w1.temperature > w2.temperature;
```

This checks whether the current day's temperature is greater than the previous day's temperature.

If the condition is true, the current day's ID is returned.

### Step 4 – Understand the SELECT statement

```sql
SELECT w1.id
```

The problem asks for the ID of the current day, not the previous day.

Therefore, we return `w1.id`.

---

## 7. Understand the Self JOIN Result

Before applying the temperature condition, execute:

```sql
SELECT
    w1.id AS current_id,
    w1.recordDate AS current_date,
    w1.temperature AS current_temperature,
    w2.id AS previous_id,
    w2.recordDate AS previous_date,
    w2.temperature AS previous_temperature
FROM Weather w1
INNER JOIN Weather w2
    ON DATEDIFF(w1.recordDate, w2.recordDate) = 1;
```

Expected result:

| current_id | current_date | current_temperature | previous_id | previous_date | previous_temperature |
|---:|---|---:|---:|---|---:|
| 2 | 2015-01-02 | 25 | 1 | 2015-01-01 | 10 |
| 3 | 2015-01-03 | 20 | 2 | 2015-01-02 | 25 |
| 4 | 2015-01-04 | 30 | 3 | 2015-01-03 | 20 |

Now apply:

```sql
WHERE w1.temperature > w2.temperature;
```

The result becomes:

| current_id | current_temperature | previous_temperature |
|---:|---:|---:|
| 2 | 25 | 10 |
| 4 | 30 | 20 |

Therefore, the final output is:

| id |
|---:|
| 2 |
| 4 |

---

## 8. Solution 2 – Using DATE_SUB()

We can also compare the current date with the previous date using `DATE_SUB()`.

```sql
SELECT
    w1.id
FROM Weather w1
INNER JOIN Weather w2
    ON w1.recordDate = DATE_ADD(w2.recordDate, INTERVAL 1 DAY)
WHERE w1.temperature > w2.temperature;
```

Alternatively:

```sql
SELECT
    w1.id
FROM Weather w1
INNER JOIN Weather w2
    ON w2.recordDate = DATE_SUB(w1.recordDate, INTERVAL 1 DAY)
WHERE w1.temperature > w2.temperature;
```

Both approaches compare two consecutive calendar dates.

### Understand DATE_SUB()

```sql
SELECT DATE_SUB('2015-01-02', INTERVAL 1 DAY);
```

Output:

| DATE_SUB |
|---|
| 2015-01-01 |

It subtracts one day from the specified date.

---

## 9. Solution 3 – Using LAG()

We can also solve this problem using the `LAG()` window function in MySQL 8.0+.

```sql
SELECT id
FROM
(
    SELECT
        id,
        recordDate,
        temperature,
        LAG(temperature) OVER
        (
            ORDER BY recordDate
        ) AS previous_temperature,
        LAG(recordDate) OVER
        (
            ORDER BY recordDate
        ) AS previous_date
    FROM Weather
) weather_data
WHERE DATEDIFF(recordDate, previous_date) = 1
  AND temperature > previous_temperature;
```

### What is LAG()?

`LAG()` retrieves a value from a preceding row in the ordered result set.

Example:

```sql
LAG(temperature) OVER
(
    ORDER BY recordDate
)
```

It retrieves the temperature from the previous row based on recordDate ordering.

**Important:** The previous row is not necessarily the previous calendar day.

That is why we also check:

```sql
DATEDIFF(recordDate, previous_date) = 1
```

This ensures that the previous record belongs to the immediately preceding calendar day.

---

## 10. Important SQL Concepts

### Self JOIN

Joining a table with itself.

```sql
SELECT *
FROM Weather w1
JOIN Weather w2
    ON w1.id <> w2.id;
```

### DATEDIFF()

Returns the difference between two dates in days.

```sql
SELECT DATEDIFF('2015-01-04', '2015-01-01');
```

Output: `3`

### DATE_SUB()

Subtracts a specified interval from a date.

```sql
SELECT DATE_SUB('2015-01-04', INTERVAL 1 DAY);
```

Output: `2015-01-03`

### LAG()

Retrieves a value from a previous row in an ordered result set.

```sql
LAG(temperature) OVER (ORDER BY recordDate)
```

---

## 11. Common Mistakes

### Mistake 1 – Comparing IDs instead of dates

```sql
ON w1.id = w2.id + 1
```

This assumes consecutive IDs represent consecutive calendar dates.

That assumption is not always valid.

Always compare dates for this problem.

### Mistake 2 – Using DATEDIFF() in the wrong order

Incorrect:

```sql
DATEDIFF(w2.recordDate, w1.recordDate) = 1
```

This checks whether w2 is one day after w1, which reverses the intended comparison.

Correct:

```sql
DATEDIFF(w1.recordDate, w2.recordDate) = 1
```

### Mistake 3 – Comparing only temperatures

```sql
WHERE w1.temperature > w2.temperature
```

This condition alone is not sufficient.

We must first ensure the dates are consecutive calendar days.

### Mistake 4 – Using LAG() without checking dates

```sql
LAG(temperature) OVER (ORDER BY recordDate)
```

The previous row may be several calendar days earlier.

Always verify the date difference when using LAG().

---

## 12. Practice Questions

Use the same Weather table.

1. Find IDs where today's temperature is lower than the previous day's temperature.
2. Find IDs where today's temperature is equal to the previous day's temperature.
3. Find the maximum temperature for each date.
4. Find dates where temperature increased by more than 10 degrees compared with the previous day.
5. Find consecutive dates where temperature increased for two days continuously.
6. Find the temperature difference between the current day and previous calendar day.

---

## 13. Key Takeaways

1. Self JOIN allows us to compare records within the same table.
2. `DATEDIFF()` helps identify consecutive calendar dates.
3. `w1` represents the current day and `w2` represents the previous day.
4. `WHERE w1.temperature > w2.temperature` identifies increasing temperatures.
5. Do not assume IDs are consecutive or that the previous row is always the previous calendar day.
6. `LAG()` is another useful window function for accessing previous-row values.

**Recommended approach:** Understand the Self JOIN + DATEDIFF() solution first. Then practise the LAG() alternative.

