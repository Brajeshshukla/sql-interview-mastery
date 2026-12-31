# LeetCode 1270 – All People Report to the Given Manager

**Difficulty:** Medium  
**Topics:** Self JOIN, Recursive CTE, UNION ALL, Hierarchical Queries
GitHub Path: 06-LeetCode/Medium/1270-all-people-report-to-the-given-manager.sql
## 1. Problem Statement

We are given a table named `Employees` containing employee details and their manager relationships.

Write a SQL query to find all employees who directly or indirectly report to the manager with:

`manager_id = 1`

An employee reports to manager 1 if:

- They directly report to manager 1.
- Their manager reports to manager 1.
- Their reporting chain eventually reaches manager 1.

Return the employee IDs of all qualifying employees.

**Important:** Do not include manager 1 in the result.

## 2. Table Structure

### Employees

| Column | Data type | Description |
|---|---|---|
| employee_id | int | Employee ID |
| employee_name | varchar | Employee name |
| manager_id | int | Employee's direct manager |

**Primary key:** `employee_id`

## 3. Sample Data

### Employees

| employee_id | employee_name | manager_id |
|---:|---|---:|
| 1 | Boss | NULL |
| 2 | Alice | 1 |
| 3 | Bob | 1 |
| 4 | Charlie | 2 |
| 5 | David | 2 |
| 6 | Emma | 3 |
| 7 | Frank | 4 |
| 8 | Grace | 5 |
| 9 | Henry | 6 |
| 10 | John | 9 |
| 11 | Kevin | 10 |

## 4. Expected Output

| employee_id |
|---:|
| 2 |
| 3 |
| 4 |
| 5 |
| 6 |
| 7 |
| 8 |
| 9 |
| 10 |
| 11 |

All employees except manager 1 report directly or indirectly to manager 1 in this sample.

## 5. Recommended SQL Solution Using Recursive CTE

```sql
WITH RECURSIVE employee_hierarchy AS
(
    -- Level 1: Employees reporting directly to manager 1
    SELECT
        employee_id,
        manager_id
    FROM Employees
    WHERE manager_id = 1

    UNION ALL

    -- Find employees reporting to employees already in the hierarchy
    SELECT
        e.employee_id,
        e.manager_id
    FROM Employees e
    INNER JOIN employee_hierarchy h
        ON e.manager_id = h.employee_id
)
SELECT employee_id
FROM employee_hierarchy
ORDER BY employee_id;
```

## 6. Step-by-Step Explanation

### Step 1: Find direct reports

```sql
SELECT
    employee_id,
    manager_id
FROM Employees
WHERE manager_id = 1;
```

Result:

| employee_id | manager_id |
|---:|---:|
| 2 | 1 |
| 3 | 1 |

These are the employees directly reporting to manager 1.

### Step 2: Find second-level reports

The recursive part joins employees to the employees already found.

```sql
SELECT
    e.employee_id,
    e.manager_id
FROM Employees e
JOIN employee_hierarchy h
    ON e.manager_id = h.employee_id;
```

Result:

| employee_id | manager_id |
|---:|---:|
| 4 | 2 |
| 5 | 2 |
| 6 | 3 |

These employees report to employees 2 and 3.

### Step 3: Continue recursively

The recursion continues until no more employees are found.

| Level | Employee IDs |
|---|---|
| 1 | 2, 3 |
| 2 | 4, 5, 6 |
| 3 | 7, 8, 9 |
| 4 | 10 |
| 5 | 11 |

### Step 4: Return all employee IDs

The recursive CTE combines employees from all levels.

## 7. Alternative SQL Solution Using Multiple Self JOINs

If the maximum hierarchy depth is known to be three levels:

```sql
SELECT employee_id
FROM Employees
WHERE manager_id = 1

UNION

SELECT e2.employee_id
FROM Employees e1
JOIN Employees e2
    ON e2.manager_id = e1.employee_id
WHERE e1.manager_id = 1

UNION

SELECT e3.employee_id
FROM Employees e1
JOIN Employees e2
    ON e2.manager_id = e1.employee_id
JOIN Employees e3
    ON e3.manager_id = e2.employee_id
WHERE e1.manager_id = 1;
```

This approach is less flexible because additional self-joins are needed for deeper hierarchies.

## 8. Alternative SQL Solution Using EXISTS

```sql
WITH RECURSIVE employee_hierarchy AS
(
    SELECT employee_id
    FROM Employees
    WHERE manager_id = 1

    UNION ALL

    SELECT e.employee_id
    FROM Employees e
    WHERE EXISTS
    (
        SELECT 1
        FROM employee_hierarchy h
        WHERE h.employee_id = e.manager_id
    )
)
SELECT employee_id
FROM employee_hierarchy;
```

The recursive CTE is still responsible for traversing the hierarchy, while EXISTS checks whether the employee's manager is already in the reporting hierarchy.

## 9. Important SQL Concepts

| Concept | Purpose |
|---|---|
| Self JOIN | Connects employees with their managers |
| Recursive CTE | Traverses multiple reporting levels |
| UNION ALL | Combines hierarchy levels |
| Anchor query | Finds direct reports |
| Recursive query | Finds indirect reports |
| Hierarchical query | Retrieves organizational relationships |

## 10. Common Mistakes

1. Finding only employees directly reporting to manager 1.
2. Forgetting the recursive part.
3. Including manager 1 in the output.
4. Joining on the wrong employee or manager column.
5. Assuming the hierarchy has a fixed number of levels.
6. Using UNION instead of UNION ALL without understanding duplicate handling.

## 11. Practice Questions

1. Find all employees reporting to manager 2.
2. Find employees who report directly to manager 1.
3. Find the number of employees at each hierarchy level.
4. Find the maximum reporting depth.
5. Find all employees under a given manager using a recursive CTE.

## 12. Key Takeaway

This problem teaches an important SQL pattern:

**Anchor query → Recursive JOIN → Traverse hierarchy → Return all levels**

Recursive CTEs are particularly useful in enterprise data architecture, banking organizational structures, reporting hierarchies, account relationships and bill-of-material structures.