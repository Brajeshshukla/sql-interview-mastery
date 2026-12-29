# LeetCode 184 – Department Highest Salary

**Difficulty:** Medium  
**SQL Dialect:** MySQL  
**Topics:** GROUP BY, MAX(), INNER JOIN, Subquery, Correlated Subquery

---

## 1. Problem Statement

Write a solution to find employees who have the highest salary in each department.

Return the following columns:

- `Department` – Department name
- `Employee` – Employee name
- `Salary` – Employee salary

If multiple employees have the highest salary in a department, include all of them.

---

## 2. Table Structures

### Employee

| id | name | salary | departmentId |
|---:|---|---:|---:|
| 1 | Joe | 70000 | 1 |
| 2 | Jim | 90000 | 1 |
| 3 | Henry | 80000 | 2 |
| 4 | Sam | 60000 | 2 |
| 5 | Max | 90000 | 1 |

### Department

| id | name |
|---:|---|
| 1 | IT |
| 2 | Sales |

### Relationship

`Employee.departmentId` references `Department.id`.

---

## 3. Expected Output

| Department | Employee | Salary |
|---|---|---:|
| IT | Jim | 90000 |
| Sales | Henry | 80000 |
| IT | Max | 90000 |

**Why are Jim and Max both returned?**

Both employees belong to IT and both earn 90000, which is the highest salary in IT.

The solution must return both employees.

---

## 4. Main Solution – GROUP BY + MAX() + JOIN

```sql
SELECT
    d.name AS Department,
    e.name AS Employee,
    e.salary AS Salary
FROM Employee e
INNER JOIN Department d
    ON e.departmentId = d.id
INNER JOIN
(
    SELECT
        departmentId,
        MAX(salary) AS max_salary
    FROM Employee
    GROUP BY departmentId
) dept_max
    ON e.departmentId = dept_max.departmentId
   AND e.salary = dept_max.max_salary;
```

---

## 5. Understand the Query Step by Step

### Step 1 – Find the maximum salary in each department

```sql
SELECT
    departmentId,
    MAX(salary) AS max_salary
FROM Employee
GROUP BY departmentId;
```

Expected result:

| departmentId | max_salary |
|---:|---:|
| 1 | 90000 |
| 2 | 80000 |

**What does GROUP BY do?**

`GROUP BY departmentId` creates one group for each department.

`MAX(salary)` calculates the highest salary within each group.

For department 1:

- Joe earns 70000.
- Jim earns 90000.
- Max earns 90000.
- Maximum salary = 90000.

For department 2:

- Henry earns 80000.
- Sam earns 60000.
- Maximum salary = 80000.

### Step 2 – Join Employee with Department

```sql
SELECT
    d.name,
    e.name,
    e.salary
FROM Employee e
INNER JOIN Department d
    ON e.departmentId = d.id;
```

This gives employee details along with department names.

### Step 3 – Join the maximum salary result

```sql
INNER JOIN
(
    SELECT
        departmentId,
        MAX(salary) AS max_salary
    FROM Employee
    GROUP BY departmentId
) dept_max
    ON e.departmentId = dept_max.departmentId
   AND e.salary = dept_max.max_salary
```

There are two join conditions:

1. Employee's department must match the department in the maximum salary result.
2. Employee's salary must equal that department's maximum salary.

Only the highest-paid employees remain.

**Important:** We compare both department ID and salary. If we compare only salary, an employee from another department with the same salary could incorrectly match.

---

## 6. Alternative Solution – Correlated Subquery

We can solve the same problem using a correlated subquery.

```sql
SELECT
    d.name AS Department,
    e.name AS Employee,
    e.salary AS Salary
FROM Employee e
INNER JOIN Department d
    ON e.departmentId = d.id
WHERE e.salary =
(
    SELECT MAX(e2.salary)
    FROM Employee e2
    WHERE e2.departmentId = e.departmentId
);
```

### How does the correlated subquery work?

The inner query is:

```sql
SELECT MAX(e2.salary)
FROM Employee e2
WHERE e2.departmentId = e.departmentId;
```

Notice this condition:

```sql
e2.departmentId = e.departmentId
```

The inner query references `e.departmentId` from the outer query.

This makes it a **correlated subquery**.

Conceptually, the database evaluates the maximum salary for the department of each outer employee row.

Example:

| Employee | Department | Salary | Department Maximum |
|---|---|---:|---:|
| Joe | IT | 70000 | 90000 |
| Jim | IT | 90000 | 90000 |
| Henry | Sales | 80000 | 80000 |
| Sam | Sales | 60000 | 80000 |
| Max | IT | 90000 | 90000 |

The WHERE condition retains only rows where:

`Employee Salary = Department Maximum`

Therefore, Joe and Sam are excluded, while Jim, Henry and Max are returned.

---

## 7. Alternative Solution – Tuple IN with GROUP BY

MySQL also supports comparing multiple columns using a row constructor.

```sql
SELECT
    d.name AS Department,
    e.name AS Employee,
    e.salary AS Salary
FROM Employee e
INNER JOIN Department d
    ON e.departmentId = d.id
WHERE (e.departmentId, e.salary) IN
(
    SELECT
        departmentId,
        MAX(salary)
    FROM Employee
    GROUP BY departmentId
);
```

Here, we compare two values together:

- departmentId
- salary

This ensures the salary belongs to the correct department.

---

## 8. Why MAX(salary) Alone Is Not Enough

Consider this query:

```sql
SELECT
    departmentId,
    MAX(salary)
FROM Employee
GROUP BY departmentId;
```

It returns:

| departmentId | MAX(salary) |
|---:|---:|
| 1 | 90000 |
| 2 | 80000 |

But the requirement asks for employee names too.

`MAX(salary)` returns the maximum salary, not the employee who earns it.

We need to connect the maximum salary back to the Employee table to retrieve the employee details.

That is why we use a JOIN or correlated subquery.

---

## 9. Important SQL Concepts

### GROUP BY

Groups rows having the same value.

```sql
SELECT departmentId
FROM Employee
GROUP BY departmentId;
```

### MAX()

Returns the largest value in a group or result set.

```sql
SELECT MAX(salary)
FROM Employee;
```

### INNER JOIN

Returns matching rows from both tables.

```sql
SELECT *
FROM Employee e
INNER JOIN Department d
    ON e.departmentId = d.id;
```

### Correlated Subquery

A subquery that refers to a column from its outer query.

```sql
SELECT e.name
FROM Employee e
WHERE e.salary =
(
    SELECT MAX(e2.salary)
    FROM Employee e2
    WHERE e2.departmentId = e.departmentId
);
```

---

## 10. Common Mistakes

### Mistake 1 – Using MAX without GROUP BY

```sql
SELECT departmentId, MAX(salary)
FROM Employee;
```

This does not correctly calculate the maximum salary for each department. Use `GROUP BY departmentId`.

### Mistake 2 – Returning only one employee

Using `LIMIT 1` may return only one employee even when multiple employees tie for the highest salary.

Do not use it here.

### Mistake 3 – Joining only by salary

```sql
ON e.salary = dept_max.max_salary
```

This is incomplete. Always match the department as well.

### Mistake 4 – Using GROUP BY with employee name incorrectly

```sql
SELECT
    departmentId,
    name,
    MAX(salary)
FROM Employee
GROUP BY departmentId;
```

This does not reliably identify the employee earning the maximum salary. The name is not necessarily associated with the maximum salary.

Use a JOIN or correlated subquery instead.

---

## 11. Practice Questions

Try answering these without looking at the solutions.

1. Find the maximum salary in the entire Employee table.
2. Find the minimum salary in each department.
3. Find the average salary in each department.
4. Find the number of employees in each department.
5. Find all employees earning more than the average salary of their department.
6. Find the second-highest salary in each department.
7. Find departments where the maximum salary is greater than 80000.

---

## 12. Key Takeaways

1. `GROUP BY` creates groups based on department.
2. `MAX()` finds the highest salary within each group.
3. JOIN connects the maximum salary back to employee details.
4. A correlated subquery can calculate the maximum salary for each outer employee's department.
5. Always handle ties when a problem asks for all employees earning the highest salary.

**Recommended approach:** Understand the GROUP BY + MAX() + JOIN solution first. Then practise the correlated subquery approach.

---

## 13. GitHub Check-in

Save this file as:

`06-LeetCode/Medium/184-department-highest-salary.sql`

Then run these commands in the VS Code integrated PowerShell terminal:

```powershell
git status

git add 06-LeetCode/Medium/184-department-highest-salary.sql

git commit -m "Added LeetCode 184 Department Highest Salary with detailed explanation"

git push origin main
```

GitHub file URL:

https://github.com/Brajeshshukla/sql-interview-mastery/blob/main/06-LeetCode/Medium/184-department-highest-salary.sql
