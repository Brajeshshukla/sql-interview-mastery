

# LeetCode 1076 – Project Employees II

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1076-project-employees-ii.sql`  
---

## 1. Problem Understanding

We are given a table named `Project`.

Each record represents an employee assigned to a project.

Our task is to find the **project or projects that have the maximum number of employees**.

If multiple projects have the same maximum employee count, return all of them.

The output should contain only:

- `project_id`

## 2. Table Structure

**Table: Project**

| Column | Data Type | Description |
|---|---|---|
| project_id | INT | Project identifier |
| employee_id | INT | Employee identifier |

The combination of `project_id` and `employee_id` is the primary key.

## 3. Sample Data

| project_id | employee_id |
|---:|---:|
| 1 | 1 |
| 1 | 2 |
| 1 | 3 |
| 2 | 1 |
| 2 | 2 |
| 3 | 1 |
| 3 | 2 |

## 4. Expected Output

| project_id |
|---:|
| 1 |

**Explanation:**

Count the employees assigned to each project.

| project_id | Employee count |
|---:|---:|
| 1 | 3 |
| 2 | 2 |
| 3 | 2 |

Project 1 has the maximum number of employees: 3.

Therefore, the output is project 1.

**Important:** If projects 1 and 2 both had 3 employees, the output would contain both project IDs.

## 5. Understand the Logic Before Writing SQL

We need to perform two operations:

1. Count the number of employees in each project.
2. Find the maximum employee count and return every project matching it.

We can use:

- `GROUP BY` to group records by project.
- `COUNT(*)` to count employees.
- `MAX()` to find the highest count.
- A subquery to compare each project's count with the maximum count.

## 6. Recommended SQL Solution

```sql id="p7v4nx"
SELECT
    project_id
FROM Project
GROUP BY project_id
HAVING COUNT(employee_id) =
(
    SELECT MAX(employee_count)
    FROM
    (
        SELECT
            COUNT(employee_id) AS employee_count
        FROM Project
        GROUP BY project_id
    ) project_counts
);
```

## 7. Step-by-Step Explanation

### Step 1: Count employees in each project

```sql id="k3m8qy"
SELECT
    project_id,
    COUNT(employee_id) AS employee_count
FROM Project
GROUP BY project_id;
```

Intermediate result:

| project_id | employee_count |
|---:|---:|
| 1 | 3 |
| 2 | 2 |
| 3 | 2 |

We now know how many employees are assigned to each project.

### Step 2: Find the maximum employee count

```sql id="v9x2bc"
SELECT MAX(employee_count)
FROM
(
    SELECT
        COUNT(employee_id) AS employee_count
    FROM Project
    GROUP BY project_id
) project_counts;
```

The inner query calculates the count for each project.

The outer query calculates the maximum of those counts.

Result:

| MAX(employee_count) |
|---:|
| 3 |

### Step 3: Compare each project count with the maximum

```sql id="m5r8dz"
HAVING COUNT(employee_id) = 3
```

Only projects with three employees qualify.

### Step 4: Final result

| project_id | Employee count | Selected |
|---:|---:|---|
| 1 | 3 | Yes |
| 2 | 2 | No |
| 3 | 2 | No |

Final output:

| project_id |
|---:|
| 1 |

## 8. Alternative SQL Solution – Using CTE

A CTE makes the query easier to read and understand.

```sql id="q6n2wt"
WITH project_counts AS
(
    SELECT
        project_id,
        COUNT(employee_id) AS employee_count
    FROM Project
    GROUP BY project_id
),
maximum_count AS
(
    SELECT
        MAX(employee_count) AS max_employee_count
    FROM project_counts
)
SELECT
    pc.project_id
FROM project_counts pc
CROSS JOIN maximum_count mc
WHERE pc.employee_count = mc.max_employee_count;
```

**Explanation:**

1. `project_counts` calculates employee counts for each project.
2. `maximum_count` finds the highest employee count.
3. The final query returns every project whose count equals the maximum.

This approach naturally handles ties.

## 9. Alternative SQL Solution – Using ORDER BY and LIMIT

```sql id="w4k9sa"
SELECT
    project_id
FROM Project
GROUP BY project_id
ORDER BY COUNT(employee_id) DESC
LIMIT 1;
```

**Important:** This query returns only one project.

It is not fully correct for the original problem because multiple projects may share the maximum employee count.

Use the recommended solution or the CTE solution to return all tied projects.

## 10. Common Mistakes

**Mistake 1: Using LIMIT 1**

This may exclude other projects having the same maximum employee count.

**Mistake 2: Grouping by project_id and employee_id**

The primary key combination would create one row per employee assignment rather than one row per project.

**Mistake 3: Using MAX(employee_id)**

We need the maximum employee count, not the largest employee ID.

**Mistake 4: Forgetting GROUP BY**

Employee counts must be calculated separately for each project.

**Mistake 5: Returning only the maximum count**

The problem asks for project IDs, not the count itself.

## 11. SQL Concepts Learned

1. GROUP BY
2. COUNT() aggregate function
3. MAX() aggregate function
4. HAVING clause
5. Nested subqueries
6. Common Table Expressions (CTE)
7. CROSS JOIN
8. Handling ties in SQL

## 12. Practical Data Engineering Example

Imagine an enterprise banking system where employees are assigned to different data migration projects.

Management wants to identify the projects with the largest teams.

The same query pattern can help identify:

- Projects with the highest employee count.
- Departments with the most employees.
- Applications with the most assigned developers.
- Teams with the largest number of resources.

## 13. Practice Questions

1. Find the project with the minimum number of employees.
2. Find all projects having more than two employees.
3. Find the total number of employees across all projects.
4. Find projects having exactly three employees.
5. Find the top two projects by employee count, including ties.

## 14. Final Takeaways

- GROUP BY calculates employee counts for each project.
- COUNT() counts employee assignments.
- MAX() identifies the highest employee count.
- HAVING filters grouped results.
- Always consider ties when finding maximum or minimum values.

**Recommended solution:** GROUP BY + COUNT() + HAVING + MAX() subquery.


