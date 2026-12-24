```sql
-- ============================================================
-- LeetCode Problem ID : 176
-- Problem Name        : Second Highest Salary
-- Difficulty          : Medium
-- SQL Language        : MySQL
-- Topics              : MAX(), DISTINCT, Subquery, NULL
-- Problem Link        : https://leetcode.com/problems/second-highest-salary/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Employee.
--
-- The table contains employee information:
--
--    id     : Employee ID
--    salary : Employee salary
--
-- We need to find the SECOND HIGHEST DISTINCT salary.
--
-- Important:
--
-- 1. If multiple employees have the same salary,
--    consider that salary only once.
--
-- 2. If there is no second-highest distinct salary,
--    return NULL.
--
-- Example:
--
-- Salaries: 100, 200, 300
-- Second highest salary = 200
--
-- Salaries: 100, 200, 200, 300
-- Second highest salary = 200
--
-- Salaries: 100, 100
-- Second highest salary = NULL


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================

-- Table Name: Employee
--
-- Column       Data Type
-- -------------------------
-- id           INT
-- salary       INT
--
-- id is the primary key.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================

-- id | salary
-- ------------
-- 1  | 100
-- 2  | 200
-- 3  | 300
-- 4  | 200
--
-- Notice:
--
-- Employee 2 and Employee 4 have the same salary.
--
-- We need the second-highest DISTINCT salary.
--
-- Unique salaries:
--
-- 100
-- 200
-- 300
--
-- Highest salary        = 300
-- Second highest salary = 200


-- ============================================================
-- 4. EXPECTED OUTPUT
-- ============================================================

-- SecondHighestSalary
-- -------------------
-- 200


-- ============================================================
-- 5. SQL SOLUTION
-- ============================================================

SELECT
    MAX(salary) AS SecondHighestSalary
FROM Employee
WHERE salary < (
    SELECT MAX(salary)
    FROM Employee
);


-- ============================================================
-- 6. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: UNDERSTAND MAX()
--
-- MAX() is an aggregate function.
--
-- It returns the maximum value from a column.
--
-- Example:
--
-- SELECT MAX(salary)
-- FROM Employee;
--
-- Sample salaries:
--
-- 100
-- 200
-- 300
-- 200
--
-- Result:
--
-- MAX(salary) = 300
--
-- The highest salary is 300.


-- STEP 2: UNDERSTAND THE SUBQUERY
--
-- A subquery is a SQL query written inside another query.
--
-- Example:
--
-- SELECT MAX(salary)
-- FROM Employee;
--
-- This is our inner query:
--
-- SELECT MAX(salary)
-- FROM Employee;
--
-- It returns:
--
-- 300
--
-- We use this value in the outer query.
--
-- This is called a scalar subquery because it returns
-- one value.


-- STEP 3: UNDERSTAND WHERE salary < (SUBQUERY)
--
-- Our condition is:
--
-- WHERE salary < (
--     SELECT MAX(salary)
--     FROM Employee
-- )
--
-- The inner query returns 300.
--
-- Therefore, the outer condition becomes:
--
-- WHERE salary < 300
--
-- Now SQL filters the Employee table.
--
-- Original salaries:
--
-- 100
-- 200
-- 300
-- 200
--
-- After applying salary < 300:
--
-- 100
-- 200
-- 200
--
-- The highest salary has been excluded.


-- STEP 4: APPLY MAX() AGAIN
--
-- Now look at the outer query:
--
-- SELECT MAX(salary)
-- FROM Employee
-- WHERE salary < 300;
--
-- Remaining salaries:
--
-- 100
-- 200
-- 200
--
-- MAX(salary) = 200
--
-- Therefore, the second-highest distinct salary is 200.


-- ============================================================
-- 7. HOW THE COMPLETE QUERY WORKS
-- ============================================================

-- Complete query:
--
-- SELECT
--     MAX(salary) AS SecondHighestSalary
-- FROM Employee
-- WHERE salary < (
--     SELECT MAX(salary)
--     FROM Employee
-- );
--
--
-- Execution logic:
--
-- 1. Execute the inner query.
-- 2. Find the highest salary.
-- 3. Exclude that highest salary from the outer query.
-- 4. Find the maximum salary among the remaining records.
-- 5. Return that value as SecondHighestSalary.
--
-- Inner query result = 300
--
-- Outer query input = 100, 200, 200
--
-- Outer query result = 200


-- ============================================================
-- 8. WHY DOES THIS QUERY HANDLE DUPLICATE SALARIES?
-- ============================================================

-- Consider:
--
-- id | salary
-- -----------
-- 1  | 100
-- 2  | 200
-- 3  | 300
-- 4  | 300
--
-- Highest salary = 300
--
-- WHERE salary < 300
--
-- Remaining salaries:
--
-- 100
-- 200
--
-- MAX(salary) = 200
--
-- Even though 300 appears twice, both rows are excluded.
--
-- Therefore, the answer is still 200.
--
-- We do not need DISTINCT in this particular solution.


-- ============================================================
-- 9. IMPORTANT: WHAT IF THERE IS NO SECOND-HIGHEST SALARY?
-- ============================================================

-- Consider:
--
-- id | salary
-- -----------
-- 1  | 100
-- 2  | 100
--
-- Inner query:
--
-- SELECT MAX(salary)
-- FROM Employee;
--
-- Result = 100
--
-- Outer condition:
--
-- WHERE salary < 100
--
-- No rows satisfy this condition.
--
-- Outer query:
--
-- SELECT MAX(salary)
-- FROM Employee
-- WHERE salary < 100;
--
-- Result = NULL
--
-- Why?
--
-- MAX() returns NULL when there are no non-NULL values
-- to aggregate.
--
-- This is exactly what the problem requires.


-- ============================================================
-- 10. UNDERSTANDING NULL
-- ============================================================

-- NULL represents a missing or unknown value.
--
-- In this problem, NULL means that a second-highest
-- distinct salary does not exist.
--
-- Example:
--
-- Salary values:
--
-- 100
-- 100
--
-- There is only one distinct salary.
--
-- Therefore, the second-highest salary is NULL.
--
-- Important:
--
-- NULL is not the same as zero.
--
-- NULL is also not the string 'NULL'.
--
-- To check for NULL, use:
--
-- IS NULL
--
-- Example:
--
-- SELECT MAX(salary)
-- FROM Employee
-- WHERE salary < (
--     SELECT MAX(salary)
--     FROM Employee
-- );
--
-- This query naturally returns NULL when no second
-- distinct salary exists.


-- ============================================================
-- 11. ALTERNATIVE SOLUTION USING DISTINCT AND LIMIT
-- ============================================================

-- We can also solve the problem using DISTINCT,
-- ORDER BY and LIMIT.

SELECT
    (
        SELECT DISTINCT salary
        FROM Employee
        ORDER BY salary DESC
        LIMIT 1 OFFSET 1
    ) AS SecondHighestSalary;


-- Explanation:
--
-- DISTINCT salary:
-- Removes duplicate salary values.
--
-- ORDER BY salary DESC:
-- Sorts salaries from highest to lowest.
--
-- LIMIT 1 OFFSET 1:
-- Skips the first row and returns the next row.
--
-- Example:
--
-- Original salaries:
-- 100, 200, 300, 200
--
-- After DISTINCT:
-- 100, 200, 300
--
-- After ORDER BY DESC:
-- 300, 200, 100
--
-- OFFSET 1 skips 300.
--
-- LIMIT 1 returns 200.
--
-- If no second row exists, the scalar subquery
-- returns NULL.


-- ============================================================
-- 12. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: USING MAX() ONLY
--
-- SELECT MAX(salary)
-- FROM Employee;
--
-- Problem:
-- This returns the highest salary, not the second highest.


-- MISTAKE 2: USING MIN() AFTER EXCLUDING MAX()
--
-- SELECT MIN(salary)
-- FROM Employee
-- WHERE salary < (
--     SELECT MAX(salary)
--     FROM Employee
-- );
--
-- Problem:
-- This returns the lowest salary among the remaining
-- salaries, not the second highest.


-- MISTAKE 3: USING ROW_NUMBER() WITHOUT HANDLING DUPLICATES
--
-- ROW_NUMBER() assigns a different row number
-- to every row.
--
-- If two employees have the same salary,
-- they may receive different row numbers.
--
-- The problem asks for the second-highest DISTINCT salary.
--
-- DENSE_RANK() is more suitable when solving this
-- problem with window functions.


-- MISTAKE 4: FORGETTING THE DISTINCT REQUIREMENT
--
-- The problem asks for the second-highest DISTINCT salary.
--
-- Always consider duplicate values when solving
-- ranking problems.


-- ============================================================
-- 13. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Find the highest salary using MAX().

-- Q2. Find the lowest salary using MIN().

-- Q3. Find the second-highest salary without using MAX().

-- Q4. Find the third-highest DISTINCT salary.

-- Q5. What happens when all employees have the same salary?

-- Q6. What is the difference between MAX() and ORDER BY DESC?

-- Q7. What is a scalar subquery?

-- Q8. What is the difference between ROW_NUMBER(),
--     RANK() and DENSE_RANK()?


-- ============================================================
-- 14. KEY TAKEAWAYS
-- ============================================================

-- 1. MAX() returns the maximum value.
-- 2. Subqueries allow one query to use another query's result.
-- 3. A scalar subquery returns a single value.
-- 4. WHERE filters records.
-- 5. DISTINCT removes duplicate values.
-- 6. ORDER BY DESC sorts values from highest to lowest.
-- 7. LIMIT and OFFSET can retrieve a particular row.
-- 8. MAX() returns NULL when there are no non-NULL
--    values to aggregate.
--
-- Main learning:
--
-- When a problem asks for the second-highest DISTINCT value,
-- first identify the highest value, exclude it,
-- and then find the maximum of the remaining values.
--
-- ============================================================
```