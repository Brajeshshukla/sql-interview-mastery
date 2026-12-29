

# LeetCode 1077 – Project Employees III

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Medium/1077-project-employees-iii.sql`  
---

## 1. Problem Understanding

We are given two tables:

- `Project`: Contains project and employee assignment information.
- `Employee`: Contains employee details, including experience years.

Our task is to find the employee or employees with the **maximum experience in each project**.

If multiple employees in the same project have the same maximum experience, return all of them.

The output should contain:

- `project_id`
- `employee_id`

## 2. Table Structure

**Table: Project**

| Column | Data Type | Description |
|---|---|---|
| project_id | INT | Project identifier |
| employee_id | INT | Employee identifier |

The combination of `project_id` and `employee_id` is the primary key.

**Table: Employee**

| Column | Data Type | Description |
|---|---|---|
| employee_id | INT | Employee identifier |
| name | VARCHAR | Employee name |
| experience_years | INT | Employee experience in years |

`employee_id` is the primary key.

## 3. Sample Data

**Project**

| project_id | employee_id |
|---:|---:|
| 1 | 1 |
| 1 | 2 |
| 1 | 3 |
| 2 | 1 |
| 2 | 4 |
| 2 | 5 |

**Employee**

| employee_id | name | experience_years |
|---:|---|---:|
| 1 | Khaled | 3 |
| 2 | Ali | 2 |
| 3 | John | 3 |
| 4 | Doe | 2 |
| 5 | Jane | 5 |

## 4. Expected Output

| project_id | employee_id |
|---:|---:|
| 1 | 1 |
| 1 | 3 |
| 2 | 5 |

**Explanation:**

For project 1:

| employee_id | experience_years |
|---:|---:|
| 1 | 3 |
| 2 | 2 |
| 3 | 3 |

Maximum experience = 3 years.

Employees 1 and 3 both have 3 years of experience, so both must be returned.

For project 2:

| employee_id | experience_years |
|---:|---:|
| 1 | 3 |
| 4 | 2 |
| 5 | 5 |

Maximum experience = 5 years.

Employee 5 is returned.

## 5. Understand the Logic Before Writing SQL

We need to find the maximum employee experience separately for each project.

The process is:

1. Join `Project` and `Employee` using `employee_id`.
2. Group the records by `project_id`.
3. Find the maximum experience for each project.
4. Return all employees whose experience matches that maximum.

Important: We cannot simply use `MAX(experience_years)` in the SELECT list and expect to get the employee ID automatically. We need to identify the employee records that match the maximum value.

## 6. Recommended SQL Solution – Using CTE and RANK()

We can use the `RANK()` window function to rank employees within each project.

```sql id="m7q4vz"
WITH employee_ranking AS
(
    SELECT
        p.project_id,
        p.employee_id,
        e.experience_years,
        RANK() OVER
        (
            PARTITION BY p.project_id
            ORDER BY e.experience_years DESC
        ) AS experience_rank
    FROM Project p
    INNER JOIN Employee e
        ON p.employee_id = e.employee_id
)
SELECT
    project_id,
    employee_id
FROM employee_ranking
WHERE experience_rank = 1;
```

## 7. Step-by-Step Explanation

### Step 1: Join Project and Employee

```sql id="x3n8kp"
FROM Project p
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
```

We need the experience years from the Employee table.

The join matches each project assignment with the corresponding employee.

Intermediate result:

| project_id | employee_id | experience_years |
|---:|---:|---:|
| 1 | 1 | 3 |
| 1 | 2 | 2 |
| 1 | 3 | 3 |
| 2 | 1 | 3 |
| 2 | 4 | 2 |
| 2 | 5 | 5 |

### Step 2: Understand PARTITION BY

```sql id="n4w7cy"
PARTITION BY p.project_id
```

This divides the data into separate groups for each project.

The ranking starts again for every project.

### Step 3: Understand ORDER BY DESC

```sql id="b9k2mv"
ORDER BY e.experience_years DESC
```

Employees are sorted from highest to lowest experience within each project.

### Step 4: Understand RANK()

```sql id="w5r8qx"
RANK() OVER (...)
```

RANK assigns a ranking based on experience.

Intermediate result:

| project_id | employee_id | experience_years | experience_rank |
|---:|---:|---:|---:|
| 1 | 1 | 3 | 1 |
| 1 | 3 | 3 | 1 |
| 1 | 2 | 2 | 3 |
| 2 | 5 | 5 | 1 |
| 2 | 1 | 3 | 2 |
| 2 | 4 | 2 | 3 |

Notice that employees 1 and 3 both receive rank 1 in project 1 because they have the same maximum experience.

### Step 5: Filter rank 1

```sql id="c8m3py"
WHERE experience_rank = 1
```

This returns all employees with the highest experience in each project.

Final output:

| project_id | employee_id |
|---:|---:|
| 1 | 1 |
| 1 | 3 |
| 2 | 5 |

## 8. Alternative SQL Solution – Using GROUP BY and MAX()

We can solve this problem without window functions.

```sql id="k6p9wt"
SELECT
    p.project_id,
    p.employee_id
FROM Project p
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
INNER JOIN
(
    SELECT
        p.project_id,
        MAX(e.experience_years) AS max_experience
    FROM Project p
    INNER JOIN Employee e
        ON p.employee_id = e.employee_id
    GROUP BY p.project_id
) max_exp
    ON p.project_id = max_exp.project_id
   AND e.experience_years = max_exp.max_experience;
```

**Explanation:**

1. The inner query calculates maximum experience for every project.
2. The outer query joins the calculated maximum back to employee records.
3. Both project ID and experience must match.
4. All employees tied for maximum experience are returned.

## 9. Alternative SQL Solution – Using NOT EXISTS

Another approach is to check whether an employee has another employee in the same project with greater experience.

```sql id="q2v7mx"
SELECT
    p.project_id,
    p.employee_id
FROM Project p
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
WHERE NOT EXISTS
(
    SELECT 1
    FROM Project p2
    INNER JOIN Employee e2
        ON p2.employee_id = e2.employee_id
    WHERE p2.project_id = p.project_id
      AND e2.experience_years > e.experience_years
);
```

**Explanation:**

- The subquery searches for a more experienced employee in the same project.
- If such an employee exists, the current employee is excluded.
- If no more experienced employee exists, the current employee is returned.

This approach also handles ties correctly.

## 10. Common Mistakes

**Mistake 1: Using ROW_NUMBER() instead of RANK()**

ROW_NUMBER assigns a unique sequence number even when employees have equal experience.

This could exclude employees who share the maximum experience.

**Mistake 2: Forgetting PARTITION BY**

Without PARTITION BY project_id, employees would be ranked across all projects together.

**Mistake 3: Using ORDER BY ASC**

ASC ranks the least experienced employee first. We need the highest experience, so use DESC.

**Mistake 4: Filtering rank greater than 1**

We need only the highest-experience employees, so filter `experience_rank = 1`.

**Mistake 5: Grouping only by employee_id**

The maximum experience must be calculated separately for every project.

## 11. SQL Concepts Learned

1. INNER JOIN
2. RANK() window function
3. PARTITION BY
4. ORDER BY DESC
5. CTE
6. GROUP BY
7. MAX() aggregate function
8. NOT EXISTS
9. Handling ties in ranking queries

## 12. Practical Data Engineering Example

In an enterprise banking data warehouse, multiple employees may be assigned to different migration projects.

Management may want to identify the most experienced employee in every project.

The same SQL pattern can be used to find:

- Most experienced employee in each project.
- Highest-performing team member in each department.
- Employee with the highest transaction-processing experience in each application team.
- Highest-rated resource in each business unit.

## 13. Practice Questions

1. Find the least experienced employee in each project.
2. Find the top two experienced employees in each project, including ties.
3. Find the second-highest experience in each project.
4. Find the average experience of employees in each project.
5. Find projects where all employees have the same experience.

## 14. Final Takeaways

- Use JOIN to combine employee assignments with experience details.
- Use PARTITION BY to rank employees separately within each project.
- Use ORDER BY DESC to rank the highest experience first.
- Use RANK() when ties must be retained.
- Filter rank 1 to retrieve all employees with maximum experience.

**Recommended solution:** CTE + RANK() + PARTITION BY.

