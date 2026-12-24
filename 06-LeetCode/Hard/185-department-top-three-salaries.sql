# LeetCode 185 – Department Top Three Salaries

**Difficulty:** Hard  
**SQL Dialect:** MySQL  
**Category:** LeetCode SQL 50  
**Topics:** DENSE_RANK(), Window Functions, PARTITION BY, ORDER BY, Subqueries

**File:** `06-LeetCode/Hard/185-department-top-three-salaries.sql`

---

## 1. Problem Statement

Find employees who earn the top three unique salaries in each department.

Return the following columns:

- Department – Department name
- Employee – Employee name
- Salary – Employee salary

If multiple employees share the same salary, return all of them.

**Important:** Top three means the top three distinct salary values, not necessarily three employees.

---

## 2. Table Structures

### Employee

| Column | Data Type |
|---|---|
| id | int |
| name | varchar |
| salary | int |
| departmentId | int |

### Department

| Column | Data Type |
|---|---|
| id | int |
| name | varchar |

Relationship:

`Employee.departmentId = Department.id`

---

## 3. Sample Data

### Employee

| id | name | salary | departmentId |
|---:|---|---:|---:|
| 1 | Joe | 85000 | 1 |
| 2 | Henry | 80000 | 2 |
| 3 | Sam | 60000 | 2 |
| 4 | Max | 90000 | 1 |
| 5 | Janet | 69000 | 1 |
| 6 | Randy | 85000 | 1 |
| 7 | Will | 70000 | 1 |

### Department

| id | name |
|---:|---|
| 1 | IT |
| 2 | Sales |

---

## 4. Expected Output

| Department | Employee | Salary |
|---|---|---:|
| IT | Max | 90000 |
| IT | Joe | 85000 |
| IT | Randy | 85000 |
| IT | Will | 70000 |
| Sales | Henry | 80000 |
| Sales | Sam | 60000 |

Why are both Joe and Randy included?

Because both earn 85000, which is the second-highest distinct salary in IT.

Why is Janet excluded?

Janet earns 69000, which is the fourth-highest distinct salary in IT.

---

## 5. Solution 1 – Using DENSE_RANK() and Subquery

This is the recommended solution.

```sql
SELECT
    Department,
    Employee,
    Salary
FROM
(
    SELECT
        d.name AS Department,
        e.name AS Employee,
        e.salary AS Salary,
        DENSE_RANK() OVER
        (
            PARTITION BY e.departmentId
            ORDER BY e.salary DESC
        ) AS salary_rank
    FROM Employee e
    INNER JOIN Department d
        ON e.departmentId = d.id
) ranked_employees
WHERE salary_rank <= 3;
```

---

## 6. Understand the Query Step by Step

### Step 1 – Understand DENSE_RANK()

`DENSE_RANK()` assigns a rank to each row based on the specified ordering.

Example:

| Employee | Salary | DENSE_RANK |
|---|---:|---:|
| Max | 90000 | 1 |
| Joe | 85000 | 2 |
| Randy | 85000 | 2 |
| Will | 70000 | 3 |
| Janet | 69000 | 4 |

Notice:

Joe and Randy both receive rank 2 because their salaries are equal.

The next salary receives rank 3, not rank 4.

### Step 2 – Understand PARTITION BY

```sql
PARTITION BY e.departmentId
```

This separates employees into different departments before ranking.

For example:

- IT employees are ranked separately.
- Sales employees are ranked separately.

Ranking starts again from 1 for every department.

Without `PARTITION BY`, employees across all departments would be ranked together.

### Step 3 – Understand ORDER BY

```sql
ORDER BY e.salary DESC
```

`DESC` sorts salary from highest to lowest.

The highest salary receives rank 1.

### Step 4 – Understand the complete window function

```sql
DENSE_RANK() OVER
(
    PARTITION BY e.departmentId
    ORDER BY e.salary DESC
) AS salary_rank
```

This means:

1. Divide employees by department.
2. Sort employees within each department by salary descending.
3. Assign dense ranks.
4. Give equal salaries the same rank.

### Step 5 – Filter the top three ranks

```sql
WHERE salary_rank <= 3
```

This condition returns ranks 1, 2 and 3.

We use an outer query because MySQL does not allow a window-function result alias to be used directly in the WHERE clause of the same SELECT query block.

---

## 7. Understand the Ranking Output

Let's examine the ranking separately.

```sql
SELECT
    e.departmentId,
    e.name,
    e.salary,
    DENSE_RANK() OVER
    (
        PARTITION BY e.departmentId
        ORDER BY e.salary DESC
    ) AS salary_rank
FROM Employee e;
```

Expected ranking:

| departmentId | Employee | Salary | salary_rank |
|---:|---|---:|---:|
| 1 | Max | 90000 | 1 |
| 1 | Joe | 85000 | 2 |
| 1 | Randy | 85000 | 2 |
| 1 | Will | 70000 | 3 |
| 1 | Janet | 69000 | 4 |
| 2 | Henry | 80000 | 1 |
| 2 | Sam | 60000 | 2 |

Now apply:

```sql
WHERE salary_rank <= 3
```

Janet is removed because her rank is 4.

All other employees remain.

---

## 8. Difference Between RANK(), DENSE_RANK() and ROW_NUMBER()

This is one of the most important SQL interview topics.

Consider these salaries:

| Employee | Salary |
|---|---:|
| A | 100000 |
| B | 90000 |
| C | 90000 |
| D | 80000 |

### RANK()

```sql
RANK() OVER (ORDER BY salary DESC)
```

| Employee | Salary | Rank |
|---|---:|---:|
| A | 100000 | 1 |
| B | 90000 | 2 |
| C | 90000 | 2 |
| D | 80000 | 4 |

RANK skips rank 3 after a tie.

### DENSE_RANK()

```sql
DENSE_RANK() OVER (ORDER BY salary DESC)
```

| Employee | Salary | Dense Rank |
|---|---:|---:|
| A | 100000 | 1 |
| B | 90000 | 2 |
| C | 90000 | 2 |
| D | 80000 | 3 |

DENSE_RANK does not skip ranks.

### ROW_NUMBER()

```sql
ROW_NUMBER() OVER (ORDER BY salary DESC)
```

| Employee | Salary | Row Number |
|---|---:|---:|
| A | 100000 | 1 |
| B | 90000 | 2 |
| C | 90000 | 3 |
| D | 80000 | 4 |

ROW_NUMBER assigns a unique number to every row, even when salaries are equal. Which tied employee gets which number can be nondeterministic unless a tie-breaker is added.

### Comparison

| Function | Handles ties | Skips ranks |
|---|---|---|
| RANK() | Same rank | Yes |
| DENSE_RANK() | Same rank | No |
| ROW_NUMBER() | Different row numbers | No |

**Why DENSE_RANK() here?**

Because the problem asks for the top three distinct salaries and requires all employees who share those salaries.

---

## 9. Solution 2 – Using CTE

We can also write the same solution using a Common Table Expression.

```sql
WITH ranked_employees AS
(
    SELECT
        d.name AS Department,
        e.name AS Employee,
        e.salary AS Salary,
        DENSE_RANK() OVER
        (
            PARTITION BY e.departmentId
            ORDER BY e.salary DESC
        ) AS salary_rank
    FROM Employee e
    INNER JOIN Department d
        ON e.departmentId = d.id
)
SELECT
    Department,
    Employee,
    Salary
FROM ranked_employees
WHERE salary_rank <= 3;
```

### What is a CTE?

CTE stands for Common Table Expression.

It allows us to define a named temporary result set using `WITH`.

Here:

```sql
WITH ranked_employees AS
(
    ...
)
```

We create a temporary named result called `ranked_employees`.

Then we query it:

```sql
SELECT *
FROM ranked_employees
WHERE salary_rank <= 3;
```

CTEs make complex SQL easier to read and maintain.

---

## 10. Solution 3 – Using Correlated Subquery

We can also solve the problem without window functions, using a correlated subquery.

```sql
SELECT
    d.name AS Department,
    e.name AS Employee,
    e.salary AS Salary
FROM Employee e
INNER JOIN Department d
    ON e.departmentId = d.id
WHERE
(
    SELECT COUNT(DISTINCT e2.salary)
    FROM Employee e2
    WHERE e2.departmentId = e.departmentId
      AND e2.salary > e.salary
) < 3;
```

### How does it work?

For every employee, the inner query counts how many distinct salaries in the same department are higher than that employee's salary.

Example for Joe:

- Joe's salary = 85000.
- Higher distinct salaries in IT = 90000.
- Count = 1.
- 1 is less than 3, so Joe is included.

Example for Janet:

- Janet's salary = 69000.
- Higher distinct salaries in IT = 90000, 85000 and 70000.
- Count = 3.
- 3 is not less than 3, so Janet is excluded.

This approach also handles ties correctly.

---

## 11. Common Mistakes

### Mistake 1 – Using ROW_NUMBER()

```sql
ROW_NUMBER() OVER
(
    PARTITION BY departmentId
    ORDER BY salary DESC
)
```

This assigns different row numbers to employees with equal salaries.

It may exclude some employees who share one of the top three salaries.

### Mistake 2 – Forgetting PARTITION BY

```sql
DENSE_RANK() OVER
(
    ORDER BY salary DESC
)
```

This ranks all employees together rather than ranking them separately by department.

### Mistake 3 – Using RANK() instead of DENSE_RANK()

RANK skips numbers after ties.

For example:

1, 2, 2, 4.

The requirement is based on the top three distinct salaries, so DENSE_RANK is the natural choice.

### Mistake 4 – Filtering window function in the same WHERE clause

```sql
SELECT
    name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM Employee
WHERE salary_rank <= 3;
```

This is invalid in MySQL because the WHERE clause is evaluated before the window function result is available.

Use a CTE or subquery.

### Mistake 5 – Forgetting ties

The solution must return every employee who earns one of the top three distinct salaries.

Do not arbitrarily limit the output to three employees per department.

---

## 12. Practice Questions

Try these using the same Employee and Department tables.

1. Find the highest-paid employee in each department.
2. Find the top two distinct salaries in each department.
3. Find the bottom two distinct salaries in each department.
4. Find the second-highest distinct salary in each department.
5. Find employees who earn more than the third-highest salary in their department.
6. Display employee salary rank within each department.
7. Find departments where at least three distinct salary levels exist.

---

## 13. Key Takeaways

1. `DENSE_RANK()` assigns ranks without skipping numbers.
2. `PARTITION BY` restarts ranking for every department.
3. `ORDER BY salary DESC` gives the highest salary rank 1.
4. Use a CTE or subquery to filter window-function results.
5. Ties are important: all employees sharing a qualifying salary must be returned.
6. A correlated subquery can solve the same problem using `COUNT(DISTINCT ...)`.

**Recommended approach:** Master DENSE_RANK() with PARTITION BY first. This is a frequently tested SQL interview concept.

