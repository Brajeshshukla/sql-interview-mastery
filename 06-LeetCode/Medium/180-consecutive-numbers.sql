```sql
-- ============================================================
-- LeetCode Problem ID : 180
-- Problem Name        : Consecutive Numbers
-- Difficulty          : Medium
-- SQL Language        : MySQL
-- Topics              : SELF JOIN, JOIN, GROUP BY, HAVING,
--                       Window Functions, COUNT()
-- Problem Link        : https://leetcode.com/problems/consecutive-numbers/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Logs.
--
-- The table contains:
--
--    id     : Unique ID of the record
--    num    : Number value
--
-- We need to find numbers that appear at least THREE
-- times consecutively.
--
-- Consecutively means:
--
-- The same number must appear in three adjacent rows
-- based on the id sequence.
--
-- Example:
--
-- id | num
-- --------
-- 1  | 1
-- 2  | 1
-- 3  | 1
--
-- Number 1 appears three times consecutively.
--
-- Therefore, 1 should be returned.
--
-- Important:
--
-- We are looking for three consecutive records,
-- not just a number that appears three times anywhere.


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================

-- Table Name: Logs
--
-- Column       Data Type
-- -------------------------
-- id           INT (Primary Key)
-- num          INT
--
-- id uniquely identifies each record.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================

-- id | num
-- --------
-- 1  | 1
-- 2  | 1
-- 3  | 1
-- 4  | 2
-- 5  | 1
-- 6  | 2
-- 7  | 2
--
--
-- Let's understand the records:
--
-- ID 1, 2, 3:
-- Number 1 appears three consecutive times.
--
-- ID 4, 5, 6:
-- Numbers are 2, 1, 2.
-- They are not the same.
--
-- ID 5, 6, 7:
-- Numbers are 1, 2, 2.
-- They are not the same.
--
-- Therefore, only number 1 qualifies.


-- ============================================================
-- 4. EXPECTED OUTPUT
-- ============================================================

-- ConsecutiveNums
-- --------------
-- 1


-- ============================================================
-- 5. UNDERSTANDING THE REQUIREMENT
-- ============================================================

-- We need to compare three consecutive records.
--
-- For example:
--
-- id | num
-- --------
-- 1  | 1
-- 2  | 1
-- 3  | 1
--
-- We compare:
--
-- Row 1 with Row 2
-- Row 2 with Row 3
--
-- If all three values are equal:
--
-- 1 = 1 = 1
--
-- Then number 1 qualifies.
--
--
-- Another example:
--
-- id | num
-- --------
-- 4  | 2
-- 5  | 1
-- 6  | 2
--
-- Comparison:
--
-- 2 = 1 = 2
--
-- FALSE.
--
-- Therefore, these records do not qualify.


-- ============================================================
-- 6. SQL SOLUTION USING SELF JOIN
-- ============================================================

SELECT DISTINCT
    l1.num AS ConsecutiveNums
FROM Logs l1
JOIN Logs l2
    ON l1.id = l2.id - 1
JOIN Logs l3
    ON l2.id = l3.id - 1
WHERE l1.num = l2.num
  AND l2.num = l3.num;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: WHAT IS A SELF JOIN?
--
-- A SELF JOIN means joining a table with itself.
--
-- We use the same table more than once in a query.
--
-- Why?
--
-- Sometimes we need to compare different rows
-- from the same table.
--
-- In this problem, we need to compare three records
-- from the Logs table.
--
-- Therefore, we reference Logs three times:
--
-- Logs l1
-- Logs l2
-- Logs l3
--
-- These are three aliases for the same table.


-- STEP 2: UNDERSTANDING TABLE ALIASES
--
-- l1, l2 and l3 are table aliases.
--
-- They represent:
--
-- l1 = First record
-- l2 = Second record
-- l3 = Third record
--
-- These are not separate physical tables.
--
-- They are three references to the same Logs table.
--
-- This allows us to compare records easily.


-- STEP 3: FIRST JOIN
--
-- JOIN Logs l2
--     ON l1.id = l2.id - 1
--
-- We join the Logs table with itself.
--
-- The condition:
--
-- l1.id = l2.id - 1
--
-- means:
--
-- l2.id = l1.id + 1
--
-- In simple words:
--
-- Find the next record after l1.
--
-- Example:
--
-- l1.id | l2.id
-- --------------
-- 1     | 2
-- 2     | 3
-- 3     | 4
-- 4     | 5
--
-- This creates pairs of consecutive IDs.


-- STEP 4: SECOND JOIN
--
-- JOIN Logs l3
--     ON l2.id = l3.id - 1
--
-- This finds the record immediately after l2.
--
-- In other words:
--
-- l3.id = l2.id + 1
--
-- Example:
--
-- l1.id | l2.id | l3.id
-- ---------------------
-- 1     | 2     | 3
-- 2     | 3     | 4
-- 3     | 4     | 5
-- 4     | 5     | 6
--
-- Now we have three consecutive IDs.


-- STEP 5: UNDERSTANDING WHERE CONDITIONS
--
-- WHERE l1.num = l2.num
--   AND l2.num = l3.num
--
-- This checks whether all three numbers are equal.
--
-- Example:
--
-- l1.num | l2.num | l3.num | Result
-- ---------------------------------
-- 1      | 1      | 1      | TRUE
-- 1      | 1      | 2      | FALSE
-- 2      | 1      | 2      | FALSE
-- 2      | 2      | 2      | TRUE
--
-- Both conditions must be TRUE.
--
-- Therefore, we use AND.


-- STEP 6: SELECT DISTINCT
--
-- SELECT DISTINCT l1.num
--
-- DISTINCT removes duplicate numbers from the output.
--
-- Imagine number 5 appears three times consecutively
-- in multiple places.
--
-- We need to return number 5 only once.
--
-- Therefore, DISTINCT is used.


-- ============================================================
-- 8. UNDERSTANDING THE COMPLETE JOIN RESULT
-- ============================================================

-- Sample Logs:
--
-- id | num
-- --------
-- 1  | 1
-- 2  | 1
-- 3  | 1
-- 4  | 2
-- 5  | 1
-- 6  | 2
-- 7  | 2
--
--
-- After joining l1, l2 and l3:
--
-- l1.id | l1.num | l2.id | l2.num | l3.id | l3.num
-- ------------------------------------------------
-- 1     | 1      | 2     | 1      | 3     | 1
-- 2     | 1      | 3     | 1      | 4     | 2
-- 3     | 1      | 4     | 2      | 5     | 1
-- 4     | 2      | 5     | 1      | 6     | 2
-- 5     | 1      | 6     | 2      | 7     | 2
--
--
-- Now apply:
--
-- l1.num = l2.num
-- AND
-- l2.num = l3.num
--
--
-- Only the first row qualifies:
--
-- 1 = 1 = 1
--
-- Final output:
--
-- ConsecutiveNums
-- --------------
-- 1


-- ============================================================
-- 9. ALTERNATIVE SOLUTION USING WINDOW FUNCTIONS
-- ============================================================

-- We can also solve this problem using LAG().
--
-- LAG() is a window function.
--
-- It retrieves a value from a previous row.
--
-- For example:
--
-- LAG(num, 1) gets the previous row's num.
--
-- LAG(num, 2) gets the value two rows before.
--
-- Example query:

WITH LogValues AS
(
    SELECT
        id,
        num,
        LAG(num, 1) OVER (ORDER BY id) AS previous_num,
        LAG(num, 2) OVER (ORDER BY id) AS previous_previous_num
    FROM Logs
)
SELECT DISTINCT
    num AS ConsecutiveNums
FROM LogValues
WHERE num = previous_num
  AND num = previous_previous_num;


-- Explanation:
--
-- LAG(num, 1):
-- Retrieves the number from the previous row.
--
-- LAG(num, 2):
-- Retrieves the number from two rows before.
--
-- If all three values match, the number is consecutive.
--
-- The first two rows will have NULL values for
-- the missing previous rows.
--
-- They will not satisfy the equality conditions.


-- ============================================================
-- 10. IMPORTANT: SELF JOIN VS LAG()
-- ============================================================

-- SELF JOIN:
--
-- Uses multiple references to the same table.
--
-- Useful when comparing multiple records
-- using join conditions.
--
--
-- LAG():
--
-- Retrieves values from previous rows.
--
-- Useful when analysing sequences and trends.
--
--
-- Both approaches can solve this problem.


-- ============================================================
-- 11. IMPORTANT: WHAT DOES CONSECUTIVE MEAN?
-- ============================================================

-- Consecutive means adjacent IDs in this problem.
--
-- Example 1:
--
-- id | num
-- --------
-- 1  | 5
-- 2  | 5
-- 3  | 5
--
-- This is consecutive.
--
--
-- Example 2:
--
-- id | num
-- --------
-- 1  | 5
-- 2  | 5
-- 4  | 5
--
-- This is NOT three consecutive IDs.
--
-- ID 3 is missing.
--
-- The JOIN conditions ensure that IDs differ by exactly 1.
--
-- Important:
-- Do not assume that consecutive means simply
-- three matching values anywhere in the table.


-- ============================================================
-- 12. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: USING COUNT() WITHOUT CHECKING CONSECUTIVE IDS
--
-- SELECT num
-- FROM Logs
-- GROUP BY num
-- HAVING COUNT(*) >= 3;
--
-- Problem:
--
-- This finds numbers appearing at least three times
-- anywhere in the table.
--
-- It does not check whether they appear consecutively.


-- MISTAKE 2: CHECKING ONLY TWO RECORDS
--
-- l1.num = l2.num
--
-- Problem:
--
-- The requirement is at least THREE consecutive records.
--
-- We must compare three values.


-- MISTAKE 3: FORGETTING THE ID CONDITION
--
-- Joining three table aliases without ensuring
-- consecutive IDs can create incorrect combinations.
--
-- Always check:
--
-- l1.id + 1 = l2.id
-- l2.id + 1 = l3.id


-- MISTAKE 4: FORGETTING DISTINCT
--
-- The same number may appear in multiple qualifying
-- groups.
--
-- DISTINCT ensures each number is returned only once.


-- ============================================================
-- 13. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Find numbers that appear at least two times
--     consecutively.

-- Q2. Find numbers that appear at least four times
--     consecutively using SELF JOIN.

-- Q3. Solve the problem using LAG().

-- Q4. Find numbers that appear consecutively
--     exactly three times.

-- Q5. Why is GROUP BY with COUNT(*) not sufficient
--     for this problem?

-- Q6. What happens if there is a gap in the ID sequence?

-- Q7. Explain the difference between SELF JOIN and LAG().

-- Q8. Can we solve this problem using LEAD() instead of LAG()?


-- ============================================================
-- 14. KEY TAKEAWAYS
-- ============================================================

-- 1. SELF JOIN joins a table with itself.
-- 2. Table aliases allow us to reference the same table
--    multiple times.
-- 3. JOIN conditions can compare adjacent records.
-- 4. AND checks that all conditions are TRUE.
-- 5. DISTINCT removes duplicate output values.
-- 6. LAG() retrieves values from previous rows.
-- 7. Consecutive IDs must differ by exactly one.
-- 8. COUNT(*) alone cannot identify consecutive values.
--
-- Main learning:
--
-- When a problem asks you to compare multiple consecutive
-- records from the same table, consider SELF JOIN,
-- LAG() or LEAD().
--
-- ============================================================
```