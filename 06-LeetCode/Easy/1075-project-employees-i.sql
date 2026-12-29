

# LeetCode 1075 – Project Employees I

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1075-project-employees-i.sql`  
---

## 1. Problem Understanding

We are given two tables:

- `Project`: Contains project and employee assignment information.
- `Employee`: Contains employee details, including experience years.

Our task is to report the **average experience years of employees working on each project**.

The average experience must be rounded to **two decimal places**.

Return:

- `project_id`
- `average_years`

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

**Employee**

| employee_id | name | experience_years |
|---:|---|---:|
| 1 | Khaled | 3 |
| 2 | Ali | 2 |
| 3 | John | 1 |
| 4 | Doe | 2 |

## 4. Expected Output

| project_id | average_years |
|---:|---:|
| 1 | 2.00 |
| 2 | 2.50 |

**Explanation:**

For project 1:

Employees have 3, 2, and 1 years of experience.

\[
\text{Average} = \frac{3+2+1}{3} = 2.00
\]

For project 2:

Employees have 3 and 2 years of experience.

\[
\text{Average} = \frac{3+2}{2} = 2.50
\]

## 5. Understand the Logic Before Writing SQL

We need to calculate the average experience for every project.

The `Project` table tells us which employees are assigned to each project.

The `Employee` table provides the experience years for each employee.

Therefore, we need to:

1. Join the two tables using `employee_id`.
2. Group the records by `project_id`.
3. Calculate the average experience using `AVG()`.
4. Round the result to two decimal places using `ROUND()`.

## 6. Recommended SQL Solution

```sql id="f7k2pa"
SELECT
    p.project_id,
    ROUND(AVG(e.experience_years), 2) AS average_years
FROM Project p
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
GROUP BY
    p.project_id;
```

## 7. Step-by-Step Explanation

### Step 1: Start with the Project table

```sql id="a4k2mv"
FROM Project p
```

We use Project as the driving table because we need to calculate an average for each project.

### Step 2: Join the Employee table

```sql id="v5m3rx"
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
```

This matches each project assignment with the corresponding employee record.

Intermediate joined result:

| project_id | employee_id | experience_years |
|---:|---:|---:|
| 1 | 1 | 3 |
| 1 | 2 | 2 |
| 1 | 3 | 1 |
| 2 | 1 | 3 |
| 2 | 4 | 2 |

Now we have the experience years for every employee assigned to a project.

### Step 3: Group records by project

```sql id="b6n8qy"
GROUP BY p.project_id
```

This creates a separate group for each project.

**Project 1**

| employee_id | experience_years |
|---:|---:|
| 1 | 3 |
| 2 | 2 |
| 3 | 1 |

**Project 2**

| employee_id | experience_years |
|---:|---:|
| 1 | 3 |
| 4 | 2 |

### Step 4: Calculate average experience

```sql id="w9j3kc"
AVG(e.experience_years)
```

For project 1:

\[
(3+2+1)/3 = 2
\]

For project 2:

\[
(3+2)/2 = 2.5
\]

### Step 5: Round the average

```sql id="m2r5vt"
ROUND(AVG(e.experience_years), 2)
```

The second argument specifies two decimal places.

Final output:

| project_id | average_years |
|---:|---:|
| 1 | 2.00 |
| 2 | 2.50 |

## 8. Alternative SQL Solution – Using a CTE

We can separate the joining operation from the aggregation using a CTE.

```sql id="c4n7px"
WITH project_experience AS
(
    SELECT
        p.project_id,
        e.experience_years
    FROM Project p
    INNER JOIN Employee e
        ON p.employee_id = e.employee_id
)
SELECT
    project_id,
    ROUND(AVG(experience_years), 2) AS average_years
FROM project_experience
GROUP BY project_id;
```

**Explanation:**

1. The CTE joins Project and Employee.
2. It retrieves project IDs and employee experience.
3. The outer query groups the data by project.
4. AVG() calculates the average and ROUND() formats it to two decimal places.

## 9. Alternative SQL Solution – Using a Derived Table

```sql id="p8v4nz"
SELECT
    project_id,
    ROUND(AVG(experience_years), 2) AS average_years
FROM
(
    SELECT
        p.project_id,
        e.experience_years
    FROM Project p
    JOIN Employee e
        ON p.employee_id = e.employee_id
) project_data
GROUP BY project_id;
```

The inner query prepares the joined data, while the outer query calculates the average.

## 10. Common Mistakes

**Mistake 1: Joining on project_id**

The common column between Project and Employee is `employee_id`, not `project_id`.

**Mistake 2: Grouping by employee_id**

We need one average per project, so group by `project_id`.

**Mistake 3: Using SUM() instead of AVG()**

SUM() adds experience values but does not calculate the average.

**Mistake 4: Forgetting ROUND()**

The problem specifically asks for two decimal places.

**Mistake 5: Using DISTINCT unnecessarily**

An employee can work on multiple projects. Each project assignment must contribute to that project's average.

## 11. SQL Concepts Learned

1. INNER JOIN
2. AVG() aggregate function
3. ROUND() mathematical function
4. GROUP BY
5. Table aliases
6. Common Table Expressions (CTE)
7. Derived tables
8. Aggregation after joining tables

## 12. Practical Data Engineering Example

In an enterprise project management system, we may need to calculate the average experience of employees assigned to each project.

For example, a project staffing report can show whether a project team has sufficient experience.

A similar query can be used in a data warehouse:

```sql id="z3k6wb"
SELECT
    project_id,
    ROUND(AVG(experience_years), 2) AS average_experience
FROM FACT_PROJECT_EMPLOYEE
GROUP BY project_id;
```

## 13. Practice Questions

1. Find the maximum employee experience for each project.
2. Find the minimum employee experience for each project.
3. Find the total experience of employees assigned to each project.
4. Find projects whose average experience is greater than 3 years.
5. Find the number of employees assigned to each project.

## 14. Final Takeaways

- JOIN connects project assignments with employee details.
- GROUP BY calculates results separately for each project.
- AVG() calculates average experience.
- ROUND() controls decimal precision.
- Aggregation after joining tables is a common SQL interview pattern.

**Recommended solution:** INNER JOIN + GROUP BY + AVG() + ROUND().


