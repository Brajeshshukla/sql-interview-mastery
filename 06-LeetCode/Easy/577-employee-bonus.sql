# LeetCode 577 – Employee Bonus

**Difficulty:** Easy  
**SQL Dialect:** MySQL  
**Category:** LeetCode SQL 50  
**Topics:** LEFT JOIN, NULL, WHERE, OR, IS NULL, Subquery

**File:** `06-LeetCode/Easy/577-employee-bonus.sql`

---

## 1. Problem Statement

Write a solution to report the name and bonus amount of each employee who satisfies either of the following conditions:

1. The employee's bonus is less than 1000.
2. The employee does not have any bonus record.

Return the following columns:

- `name` – Employee name.
- `bonus` – Employee bonus amount.

The result can be returned in any order.

**Important:** We must include employees who do not have a corresponding record in the Bonus table.

---

## 2. Table Structures

### Employee

| Column | Data Type |
|---|---|
| empId | int |
| name | varchar |
| supervisor | int |
| salary | int |

### Bonus

| Column | Data Type |
|---|---|
| empId | int |
| bonus | int |

**Relationship:**

`Employee.empId = Bonus.empId`

An employee may or may not have a corresponding record in the Bonus table.

---

## 3. Sample Data

### Employee

| empId | name | supervisor | salary |
|---:|---|---:|---:|
| 3 | Brad | NULL | 4000 |
| 1 | John | 3 | 1000 |
| 2 | Dan | 3 | 2000 |
| 4 | Thomas | 3 | 4000 |

### Bonus

| empId | bonus |
|---:|---:|
| 2 | 500 |
| 4 | 2000 |

Let's understand the data.

- Brad does not have a bonus record.
- John does not have a bonus record.
- Dan has a bonus of 500.
- Thomas has a bonus of 2000.

The requirement is to return employees whose bonus is below 1000 or who have no bonus record.

---

## 4. Expected Output

| name | bonus |
|---|---:|
| Brad | NULL |
| John | NULL |
| Dan | 500 |

**Explanation:**

| Employee | Bonus | Condition | Result |
|---|---:|---|---|
| Brad | NULL | No bonus record | Included |
| John | NULL | No bonus record | Included |
| Dan | 500 | Bonus less than 1000 | Included |
| Thomas | 2000 | Bonus is not less than 1000 | Excluded |

Notice that Brad and John are included even though they do not have matching records in the Bonus table.

This is the main reason we need LEFT JOIN.

---

## 5. Solution 1 – Using LEFT JOIN and NULL

This is the recommended solution for LeetCode 577.

```sql
SELECT
    e.name,
    b.bonus
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId
WHERE b.bonus < 1000
   OR b.bonus IS NULL;
```

---

## 6. Understand the Query Step by Step

### Step 1 – Understand LEFT JOIN

```sql
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId
```

We are joining two tables:

- Employee is the left table.
- Bonus is the right table.

LEFT JOIN returns:

1. All records from the Employee table.
2. Matching records from the Bonus table.
3. NULL values for Bonus columns when no matching record exists.

This is important because we must retain employees who do not have bonus records.

### Step 2 – Understand the JOIN result

Before applying the WHERE condition, let's execute:

```sql
SELECT
    e.empId,
    e.name,
    b.empId AS bonus_empId,
    b.bonus
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId;
```

Expected output:

| empId | name | bonus_empId | bonus |
|---:|---|---:|---:|
| 3 | Brad | NULL | NULL |
| 1 | John | NULL | NULL |
| 2 | Dan | 2 | 500 |
| 4 | Thomas | 4 | 2000 |

Observe the result:

- Brad has no matching record in Bonus.
- John has no matching record in Bonus.
- Dan has a matching bonus record of 500.
- Thomas has a matching bonus record of 2000.

For Brad and John, MySQL returns NULL for the Bonus table columns because no matching record exists.

### Step 3 – Understand the first WHERE condition

```sql
WHERE b.bonus < 1000
```

This condition selects employees whose bonus is less than 1000.

For example:

| Employee | Bonus | b.bonus < 1000 |
|---|---:|---|
| Brad | NULL | UNKNOWN |
| John | NULL | UNKNOWN |
| Dan | 500 | TRUE |
| Thomas | 2000 | FALSE |

Dan satisfies the condition.

Thomas does not satisfy the condition.

Brad and John produce UNKNOWN because NULL cannot be compared using ordinary comparison operators.

### Step 4 – Understand IS NULL

```sql
OR b.bonus IS NULL
```

This condition selects employees whose bonus value is NULL.

Brad and John satisfy this condition.

**Important:** We use `IS NULL`, not `= NULL`.

Incorrect:

```sql
WHERE b.bonus = NULL
```

Correct:

```sql
WHERE b.bonus IS NULL
```

### Step 5 – Understand the complete WHERE condition

```sql
WHERE b.bonus < 1000
   OR b.bonus IS NULL;
```

The OR operator means at least one condition must be TRUE.

| Employee | Bonus | Bonus < 1000 | Bonus IS NULL | Included |
|---|---:|---|---|---|
| Brad | NULL | UNKNOWN | TRUE | Yes |
| John | NULL | UNKNOWN | TRUE | Yes |
| Dan | 500 | TRUE | FALSE | Yes |
| Thomas | 2000 | FALSE | FALSE | No |

Final output:

| name | bonus |
|---|---:|
| Brad | NULL |
| John | NULL |
| Dan | 500 |

---

## 7. Why LEFT JOIN Instead of INNER JOIN?

This is one of the most important concepts in this problem.

### Using INNER JOIN

```sql
SELECT
    e.name,
    b.bonus
FROM Employee e
INNER JOIN Bonus b
    ON e.empId = b.empId;
```

Output:

| name | bonus |
|---|---:|
| Dan | 500 |
| Thomas | 2000 |

Brad and John are missing because they do not have matching records in the Bonus table.

INNER JOIN returns only matching records.

### Using LEFT JOIN

```sql
SELECT
    e.name,
    b.bonus
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId;
```

Output:

| name | bonus |
|---|---:|
| Brad | NULL |
| John | NULL |
| Dan | 500 |
| Thomas | 2000 |

LEFT JOIN retains all employees, including those without a matching bonus record.

**Conclusion:** Since the problem explicitly asks for employees without bonus records, LEFT JOIN is the correct choice.

---

## 8. Solution 2 – Using NOT EXISTS

We can also write the solution using NOT EXISTS.

```sql
SELECT
    e.name,
    NULL AS bonus
FROM Employee e
WHERE NOT EXISTS
(
    SELECT 1
    FROM Bonus b
    WHERE b.empId = e.empId
)

UNION ALL

SELECT
    e.name,
    b.bonus
FROM Employee e
INNER JOIN Bonus b
    ON e.empId = b.empId
WHERE b.bonus < 1000;
```

### Understand NOT EXISTS

```sql
WHERE NOT EXISTS
(
    SELECT 1
    FROM Bonus b
    WHERE b.empId = e.empId
)
```

NOT EXISTS checks whether the inner query returns any matching record.

For Brad:

- No matching Bonus record exists.
- NOT EXISTS evaluates to TRUE.
- Brad is included.

For Dan:

- A matching Bonus record exists.
- NOT EXISTS evaluates to FALSE.
- Dan is not included by this part of the query.

The second SELECT retrieves employees who have a matching bonus below 1000.

UNION ALL combines the two result sets.

**Note:** This is an alternative for understanding NOT EXISTS. The LEFT JOIN solution is simpler and preferable for this problem.

---

## 9. Solution 3 – Using a Subquery with IN

We can also identify employees without bonus records using a subquery.

```sql
SELECT
    e.name,
    b.bonus
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId
WHERE e.empId NOT IN
(
    SELECT empId
    FROM Bonus
)
OR b.bonus < 1000;
```

This approach identifies employees whose IDs are absent from the Bonus table, or employees whose bonus is less than 1000.

**Important:** NOT IN can behave unexpectedly if the subquery returns NULL. In this problem, `Bonus.empId` is a primary key and cannot be NULL.

---

## 10. Important SQL Concepts

### LEFT JOIN

Returns all rows from the left table and matching rows from the right table.

```sql
SELECT *
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId;
```

### IS NULL

Checks whether a column contains a NULL value.

```sql
SELECT *
FROM Employee
WHERE supervisor IS NULL;
```

### IS NOT NULL

Checks whether a column does not contain a NULL value.

```sql
SELECT *
FROM Employee
WHERE supervisor IS NOT NULL;
```

### OR

Returns TRUE when at least one condition is TRUE.

```sql
SELECT *
FROM Bonus
WHERE bonus < 1000
   OR bonus IS NULL;
```

### NOT EXISTS

Checks whether no matching record exists in a subquery.

```sql
SELECT *
FROM Employee e
WHERE NOT EXISTS
(
    SELECT 1
    FROM Bonus b
    WHERE b.empId = e.empId
);
```

---

## 11. Common Mistakes

### Mistake 1 – Using INNER JOIN

```sql
SELECT
    e.name,
    b.bonus
FROM Employee e
INNER JOIN Bonus b
    ON e.empId = b.empId
WHERE b.bonus < 1000;
```

This excludes employees without bonus records.

Use LEFT JOIN.

### Mistake 2 – Using only the bonus condition

```sql
WHERE b.bonus < 1000;
```

This excludes Brad and John because their bonus values are NULL.

Correct:

```sql
WHERE b.bonus < 1000
   OR b.bonus IS NULL;
```

### Mistake 3 – Using = NULL

Incorrect:

```sql
WHERE b.bonus = NULL;
```

Correct:

```sql
WHERE b.bonus IS NULL;
```

### Mistake 4 – Using AND instead of OR

Incorrect:

```sql
WHERE b.bonus < 1000
  AND b.bonus IS NULL;
```

A NULL bonus cannot simultaneously satisfy the less-than comparison and be a valid numeric value below 1000.

The problem requires either condition, so use OR.

### Mistake 5 – Filtering the right table in WHERE incorrectly

Consider:

```sql
SELECT
    e.name,
    b.bonus
FROM Employee e
LEFT JOIN Bonus b
    ON e.empId = b.empId
WHERE b.bonus < 1000;
```

This removes unmatched rows because their bonus values are NULL.

If we need to retain employees without bonus records, explicitly include `b.bonus IS NULL`.

---

## 12. Practice Questions

Use the same Employee and Bonus tables.

1. Find employees who have a bonus greater than 1000.
2. Find employees who do not have any bonus record.
3. Find employees whose bonus is exactly 500.
4. Find employees whose bonus is between 500 and 1500.
5. Find employees who have a bonus record but whose bonus is NULL.
6. Find employees who have no matching record in another table using LEFT JOIN.
7. Write the same query using NOT EXISTS instead of LEFT JOIN.

---

## 13. Key Takeaways

1. LEFT JOIN retains all records from the left table.
2. When no matching right-side record exists, its columns return NULL.
3. Use IS NULL to check for NULL values.
4. Use OR when either of two conditions can qualify a record.
5. INNER JOIN removes employees without matching bonus records.
6. NOT EXISTS is another useful technique for identifying unmatched records.
7. Always understand the difference between a missing joined record and a NULL value stored in an existing record.

**Recommended approach:** Master LEFT JOIN + IS NULL first. These concepts are frequently tested in SQL interviews and are particularly useful for identifying missing records in data quality checks.

