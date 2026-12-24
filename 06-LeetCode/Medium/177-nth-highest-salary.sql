```sql
-- ============================================================
-- LeetCode Problem ID : 177
-- Problem Name        : Nth Highest Salary
-- Difficulty          : Medium
-- SQL Language        : MySQL
-- Topics              : Stored Function, Parameters, DENSE_RANK,
--                       DISTINCT, Subquery, NULL
-- Problem Link        : https://leetcode.com/problems/nth-highest-salary/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have an Employee table containing employee salaries.
--
-- We need to write a function getNthHighestSalary(N)
-- that returns the Nth highest DISTINCT salary.
--
-- Important requirements:
--
-- 1. Salaries must be considered DISTINCT.
-- 2. Duplicate salaries should count only once.
-- 3. If the Nth highest salary does not exist,
--    the function should return NULL.
--
-- Example:
--
-- Salaries:
-- 100, 200, 300, 200, 400
--
-- Unique salaries in descending order:
--
-- 400  -> 1st highest
-- 300  -> 2nd highest
-- 200  -> 3rd highest
-- 100  -> 4th highest
--
-- Therefore:
--
-- getNthHighestSalary(1) = 400
-- getNthHighestSalary(2) = 300
-- getNthHighestSalary(3) = 200
-- getNthHighestSalary(4) = 100
-- getNthHighestSalary(5) = NULL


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
-- 5  | 400
--
-- Original salary values:
--
-- 100
-- 200
-- 300
-- 200
-- 400
--
-- After removing duplicates:
--
-- 100
-- 200
-- 300
-- 400
--
-- Sorted in descending order:
--
-- 400
-- 300
-- 200
-- 100


-- ============================================================
-- 4. UNDERSTANDING THE REQUIREMENT
-- ============================================================

-- The function receives an integer N.
--
-- N represents the position of the salary we want.
--
-- For example:
--
-- N = 1 : Highest salary
-- N = 2 : Second highest salary
-- N = 3 : Third highest salary
-- N = 4 : Fourth highest salary
--
-- The function should return the salary at that position.
--
-- If that position does not exist, return NULL.


-- ============================================================
-- 5. EXPECTED RESULTS
-- ============================================================

-- Function call                    Expected result
-- ------------------------------------------------
-- getNthHighestSalary(1)            400
-- getNthHighestSalary(2)            300
-- getNthHighestSalary(3)            200
-- getNthHighestSalary(4)            100
-- getNthHighestSalary(5)            NULL


-- ============================================================
-- 6. SQL SOLUTION USING STORED FUNCTION
-- ============================================================

-- LeetCode expects the following function structure.

CREATE FUNCTION getNthHighestSalary(N INT) RETURNS INT
BEGIN
    RETURN (
        SELECT DISTINCT salary
        FROM Employee
        ORDER BY salary DESC
        LIMIT 1 OFFSET N - 1
    );
END;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: CREATE FUNCTION
--
-- CREATE FUNCTION is used to create a stored function.
--
-- Syntax:
--
-- CREATE FUNCTION function_name(parameter datatype)
-- RETURNS return_datatype
-- BEGIN
--     SQL statements
-- END;
--
-- Our function:
--
-- CREATE FUNCTION getNthHighestSalary(N INT) RETURNS INT
--
-- Function name:
-- getNthHighestSalary
--
-- Input parameter:
-- N INT
--
-- Return type:
-- INT
--
-- This means:
-- The function accepts an integer N and returns
-- an integer salary.


-- STEP 2: UNDERSTANDING FUNCTION PARAMETERS
--
-- N is an input parameter.
--
-- The caller supplies a value when calling the function.
--
-- Example:
--
-- getNthHighestSalary(2)
--
-- Here:
-- N = 2
--
-- The function must return the second-highest
-- distinct salary.
--
-- Another example:
--
-- getNthHighestSalary(3)
--
-- Here:
-- N = 3
--
-- The function must return the third-highest
-- distinct salary.


-- STEP 3: SELECT DISTINCT salary
--
-- DISTINCT removes duplicate salary values.
--
-- Sample salaries:
--
-- 100
-- 200
-- 300
-- 200
-- 400
--
-- After DISTINCT:
--
-- 100
-- 200
-- 300
-- 400
--
-- Why is DISTINCT important?
--
-- Because the problem asks for the Nth HIGHEST DISTINCT
-- salary.
--
-- If we do not use DISTINCT, duplicate salaries
-- may occupy multiple positions.


-- STEP 4: ORDER BY salary DESC
--
-- ORDER BY sorts the salary values.
--
-- DESC means descending order.
--
-- Example:
--
-- Before sorting:
-- 100, 200, 300, 400
--
-- After sorting:
-- 400, 300, 200, 100
--
-- Now the highest salary appears first.


-- STEP 5: UNDERSTANDING LIMIT
--
-- LIMIT restricts the number of rows returned.
--
-- Syntax:
--
-- LIMIT number_of_rows;
--
-- Example:
--
-- SELECT salary
-- FROM Employee
-- ORDER BY salary DESC
-- LIMIT 1;
--
-- This returns only the highest salary.
--
-- LIMIT 1 means return one row.


-- STEP 6: UNDERSTANDING OFFSET
--
-- OFFSET skips a specified number of rows.
--
-- Example:
--
-- LIMIT 1 OFFSET 0
--
-- Skip zero rows and return one row.
-- This gives the highest salary.
--
--
-- LIMIT 1 OFFSET 1
--
-- Skip one row and return the next row.
-- This gives the second-highest salary.
--
--
-- LIMIT 1 OFFSET 2
--
-- Skip two rows and return the next row.
-- This gives the third-highest salary.


-- STEP 7: WHY OFFSET N - 1?
--
-- We need to calculate the position dynamically.
--
-- The first position starts with OFFSET 0.
--
-- Therefore:
--
-- N = 1 -> OFFSET 0
-- N = 2 -> OFFSET 1
-- N = 3 -> OFFSET 2
-- N = 4 -> OFFSET 3
--
-- Formula:
--
-- OFFSET = N - 1
--
-- Therefore:
--
-- LIMIT 1 OFFSET N - 1
--
-- returns the Nth highest salary.


-- ============================================================
-- 8. COMPLETE EXECUTION EXAMPLE
-- ============================================================

-- Consider:
--
-- N = 3
--
-- Query becomes:
--
-- SELECT DISTINCT salary
-- FROM Employee
-- ORDER BY salary DESC
-- LIMIT 1 OFFSET 2;
--
-- Step 1: DISTINCT
--
-- 100, 200, 300, 400
--
-- Step 2: ORDER BY DESC
--
-- 400, 300, 200, 100
--
-- Step 3: OFFSET 2
--
-- Skip:
-- 400
-- 300
--
-- Remaining:
-- 200
-- 100
--
-- Step 4: LIMIT 1
--
-- Return only the first row.
--
-- Final result:
-- 200
--
-- Therefore:
-- getNthHighestSalary(3) = 200


-- ============================================================
-- 9. WHAT IF THE NTH HIGHEST SALARY DOES NOT EXIST?
-- ============================================================

-- Consider:
--
-- id | salary
-- ------------
-- 1  | 100
-- 2  | 200
--
-- Unique salaries:
--
-- 200
-- 100
--
-- Now call:
--
-- getNthHighestSalary(3)
--
-- The query becomes:
--
-- SELECT DISTINCT salary
-- FROM Employee
-- ORDER BY salary DESC
-- LIMIT 1 OFFSET 2;
--
-- There are only two rows.
--
-- OFFSET 2 skips both rows.
--
-- No row remains.
--
-- A scalar subquery returning no rows produces NULL.
--
-- Therefore:
--
-- getNthHighestSalary(3) = NULL
--
-- This is exactly what the problem requires.


-- ============================================================
-- 10. ALTERNATIVE SOLUTION USING DENSE_RANK()
-- ============================================================

-- DENSE_RANK() is a window function.
--
-- It assigns ranking numbers to rows.
--
-- Equal salary values receive the same rank.
--
-- The next distinct salary receives the next rank.
--
-- Example:
--
-- salary | DENSE_RANK
-- -------------------
-- 400    | 1
-- 300    | 2
-- 200    | 3
-- 200    | 3
-- 100    | 4
--
-- This is useful when duplicate salaries exist.


-- Example query for third-highest salary:

WITH SalaryRanking AS
(
    SELECT
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
    FROM Employee
)
SELECT salary
FROM SalaryRanking
WHERE salary_rank = 3;


-- Important:
--
-- This is an alternative query for finding the
-- third-highest salary.
--
-- If no third-highest salary exists, this query returns
-- zero rows, not a single row containing NULL.
--
-- The LeetCode function requirement needs a scalar result
-- with NULL when the requested rank does not exist.


-- ============================================================
-- 11. DIFFERENCE BETWEEN RANKING FUNCTIONS
-- ============================================================

-- Sample salaries:
--
-- 400
-- 300
-- 300
-- 200
-- 100
--
--
-- ROW_NUMBER():
--
-- salary | row_number
-- -------------------
-- 400    | 1
-- 300    | 2
-- 300    | 3
-- 200    | 4
-- 100    | 5
--
-- Every row receives a different number.
--
--
-- RANK():
--
-- salary | rank
-- --------------
-- 400    | 1
-- 300    | 2
-- 300    | 2
-- 200    | 4
-- 100    | 5
--
-- Duplicate values receive the same rank.
-- The next rank has a gap.
--
--
-- DENSE_RANK():
--
-- salary | dense_rank
-- -------------------
-- 400    | 1
-- 300    | 2
-- 300    | 2
-- 200    | 3
-- 100    | 4
--
-- Duplicate values receive the same rank.
-- The next rank does not have a gap.
--
-- For Nth HIGHEST DISTINCT salary,
-- DENSE_RANK() is the appropriate ranking function.


-- ============================================================
-- 12. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: FORGETTING DISTINCT
--
-- SELECT salary
-- FROM Employee
-- ORDER BY salary DESC
-- LIMIT 1 OFFSET N - 1;
--
-- Problem:
-- Duplicate salary values may occupy multiple positions.


-- MISTAKE 2: USING OFFSET N
--
-- LIMIT 1 OFFSET N
--
-- Problem:
-- OFFSET starts counting from zero.
--
-- Correct formula:
--
-- LIMIT 1 OFFSET N - 1


-- MISTAKE 3: USING ROW_NUMBER()
--
-- ROW_NUMBER() assigns a different number to every row.
--
-- It does not identify distinct salary positions
-- when duplicate salaries exist.


-- MISTAKE 4: FORGETTING NULL HANDLING
--
-- If the requested Nth salary does not exist,
-- the function must return NULL.
--
-- A scalar subquery naturally provides NULL
-- when no row is returned.


-- ============================================================
-- 13. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Find the highest distinct salary using LIMIT.

-- Q2. Find the second-highest distinct salary using LIMIT.

-- Q3. Find the third-highest distinct salary using DENSE_RANK().

-- Q4. Find the fourth-highest distinct salary using a subquery.

-- Q5. What happens if all employees have the same salary?

-- Q6. What is the difference between RANK() and DENSE_RANK()?

-- Q7. Why do we use OFFSET N - 1 instead of OFFSET N?

-- Q8. What is the difference between a stored procedure
--     and a stored function?

-- Q9. Why is DISTINCT important in this problem?


-- ============================================================
-- 14. KEY TAKEAWAYS
-- ============================================================

-- 1. CREATE FUNCTION creates a stored function.
-- 2. Parameters allow us to pass values to a function.
-- 3. RETURNS defines the function's return data type.
-- 4. DISTINCT removes duplicate salaries.
-- 5. ORDER BY DESC sorts salaries from highest to lowest.
-- 6. LIMIT restricts the number of rows returned.
-- 7. OFFSET skips rows.
-- 8. OFFSET N - 1 retrieves the Nth position.
-- 9. DENSE_RANK() is useful for ranking distinct values.
-- 10. A scalar subquery returns NULL when it returns no row.
--
-- Main learning:
--
-- For Nth highest DISTINCT salary:
--
--    1. Remove duplicates.
--    2. Sort in descending order.
--    3. Skip N - 1 rows.
--    4. Return one row.
--
-- ============================================================
```