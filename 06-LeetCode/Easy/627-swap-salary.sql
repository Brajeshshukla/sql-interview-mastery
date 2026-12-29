

# LeetCode 627 – Swap Salary

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/627-swap-salary.sql`  


---

## 1. Problem Understanding

You are given a table named `Salary` containing employee information.

Each employee has:
- An employee ID.
- A name.
- A sex value (`m` or `f`).
- A salary.

Your task is to **swap all `m` values with `f` and all `f` values with `m`**.

You must update the table directly.

## 2. Table Structure

**Table: Salary**

| Column | Data Type | Description |
|---|---|---|
| id | INT | Employee ID (Primary Key) |
| name | VARCHAR | Employee name |
| sex | CHAR(1) | Employee gender value (`m` or `f`) |
| salary | INT | Employee salary |

## 3. Sample Data

| id | name | sex | salary |
|---:|---|:---:|---:|
| 1 | A | m | 2500 |
| 2 | B | f | 1500 |
| 3 | C | m | 5500 |
| 4 | D | f | 500 |

## 4. Expected Output

| id | name | sex | salary |
|---:|---|:---:|---:|
| 1 | A | f | 2500 |
| 2 | B | m | 1500 |
| 3 | C | f | 5500 |
| 4 | D | m | 500 |

**Explanation:**

- Employee A: `m` becomes `f`.
- Employee B: `f` becomes `m`.
- Employee C: `m` becomes `f`.
- Employee D: `f` becomes `m`.

The employee names and salaries remain unchanged.

## 5. Understand the Logic Before Writing SQL

We need to update only the `sex` column.

The rule is simple:

| Existing value | New value |
|---|---|
| m | f |
| f | m |

We can achieve this using a SQL `UPDATE` statement with a `CASE` expression.

## 6. Recommended SQL Solution

```sql
UPDATE Salary
SET sex =
    CASE
        WHEN sex = 'm' THEN 'f'
        WHEN sex = 'f' THEN 'm'
    END;
```

## 7. Step-by-Step Explanation

### Step 1: Understand UPDATE

```sql
UPDATE Salary
```

This tells the database that we want to modify records in the `Salary` table.

### Step 2: Identify the column to update

```sql
SET sex =
```

Only the `sex` column will be changed. Other columns remain unchanged.

### Step 3: Apply CASE conditions

```sql
CASE
    WHEN sex = 'm' THEN 'f'
    WHEN sex = 'f' THEN 'm'
END
```

The CASE expression checks each row:

- If the current value is `m`, replace it with `f`.
- If the current value is `f`, replace it with `m`.

### Step 4: Understand the transformation

| id | Original sex | CASE result |
|---:|:---:|:---:|
| 1 | m | f |
| 2 | f | m |
| 3 | m | f |
| 4 | f | m |

The update is applied to all rows.

## 8. Alternative SQL Solution – Using IF()

MySQL also supports the `IF()` function.

```sql
UPDATE Salary
SET sex = IF(sex = 'm', 'f', 'm');
```

**Explanation:**

`IF(condition, value_if_true, value_if_false)`

- If `sex = 'm'`, return `f`.
- Otherwise, return `m`.

This is concise, but the CASE solution is more explicit and easier to extend when there are additional conditions.

## 9. Alternative SQL Solution – Using REPLACE()

Another MySQL-specific approach:

```sql
UPDATE Salary
SET sex = REPLACE(REPLACE(sex, 'm', 'x'), 'f', 'm'),
    sex = REPLACE(sex, 'x', 'f');
```

This is not a valid way to perform two sequential assignments to the same column in a single MySQL `SET` clause as written. Prefer the CASE or IF solution above.

## 10. Common Mistakes

**Mistake 1: Using SELECT instead of UPDATE**

A SELECT statement only displays transformed values. The problem requires modifying the table.

**Mistake 2: Updating only one value**

If you only write `WHERE sex = 'm'`, employees with `f` will not be changed.

**Mistake 3: Changing other columns unnecessarily**

The problem only asks to change `sex`. Names and salaries should remain the same.

**Mistake 4: Forgetting that UPDATE modifies data**

In a real database, execute updates carefully and verify the affected rows before committing.

## 11. SQL Concepts Learned

1. UPDATE statement
2. SET clause
3. CASE expression
4. Conditional transformation
5. MySQL IF() function
6. Data modification

## 12. Practical Data Engineering Example

In a data-cleaning process, you may need to standardize or transform categorical values.

For example:
- Convert `Y` to `N` and `N` to `Y`.
- Change status codes based on business rules.
- Normalize source-system values before loading a target table.

The CASE expression is commonly useful for these transformations.

## 13. Practice Questions

1. Swap employee status values `A` and `I`.
2. Convert all lowercase department codes to uppercase.
3. Increase salary by 10% for employees earning less than 3,000.
4. Update employee status to `Senior` when salary is greater than 5,000.
5. Write a SELECT query to display swapped values without changing the original table.

## 14. Final Takeaways

- `UPDATE` modifies existing records.
- `CASE` applies conditional transformations.
- Only the specified column is modified.
- Always verify data before committing an UPDATE in production.

