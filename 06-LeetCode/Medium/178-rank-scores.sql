```sql
-- ============================================================
-- LeetCode Problem ID : 178
-- Problem Name        : Rank Scores
-- Difficulty          : Medium
-- SQL Language        : MySQL
-- Topics              : RANK(), DENSE_RANK(), Window Functions,
--                       ORDER BY
-- Problem Link        : https://leetcode.com/problems/rank-scores/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Scores.
--
-- Each record contains:
--
--    id    : Unique ID of the score
--    score : Score value
--
-- We need to rank all scores from highest to lowest.
--
-- Ranking requirements:
--
-- 1. The highest score gets rank 1.
-- 2. Equal scores must receive the same rank.
-- 3. After duplicate scores, the next rank must not
--    have a gap.
-- 4. The result must be sorted by score in descending order.
--
-- Important:
--
-- This problem requires DENSE RANKING.
--
-- Example:
--
-- Score | Rank
-- ------------
-- 100   | 1
-- 90    | 2
-- 90    | 2
-- 80    | 3
-- 70    | 4


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================

-- Table Name: Scores
--
-- Column       Data Type
-- -------------------------
-- id           INT (Primary Key)
-- score        DECIMAL(3,2)
--
-- The id column uniquely identifies each score record.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================

-- id | score
-- -----------
-- 1  | 3.50
-- 2  | 3.65
-- 3  | 4.00
-- 4  | 3.85
-- 5  | 4.00
-- 6  | 3.65
--
--
-- Notice:
--
-- Score 4.00 appears twice.
-- Score 3.65 appears twice.
--
-- Duplicate scores must receive the same rank.


-- ============================================================
-- 4. UNDERSTANDING THE REQUIREMENT
-- ============================================================

-- We need to sort scores from highest to lowest.
--
-- Sorted scores:
--
-- 4.00
-- 4.00
-- 3.85
-- 3.65
-- 3.65
-- 3.50
--
-- Now assign ranks:
--
-- 4.00 -> Rank 1
-- 4.00 -> Rank 1
-- 3.85 -> Rank 2
-- 3.65 -> Rank 3
-- 3.65 -> Rank 3
-- 3.50 -> Rank 4
--
-- Important:
--
-- Equal scores receive the same rank.
-- The next distinct score gets the next consecutive rank.


-- ============================================================
-- 5. EXPECTED OUTPUT
-- ============================================================

-- score | rank
-- ------------
-- 4.00  | 1
-- 4.00  | 1
-- 3.85  | 2
-- 3.65  | 3
-- 3.65  | 3
-- 3.50  | 4


-- ============================================================
-- 6. SQL SOLUTION USING DENSE_RANK()
-- ============================================================

SELECT
    score,
    DENSE_RANK() OVER (ORDER BY score DESC) AS `rank`
FROM Scores
ORDER BY score DESC;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT specifies which columns we want to display.
--
-- Here we need:
--
--    score
--    rank
--
-- The score column comes from the Scores table.
-- The rank column is calculated using a window function.


-- STEP 2: UNDERSTANDING WINDOW FUNCTIONS
--
-- A window function performs calculations across
-- a set of rows related to the current row.
--
-- Unlike aggregate functions such as MAX() or SUM(),
-- a window function does not normally collapse multiple
-- rows into one result.
--
-- Example:
--
-- SELECT
--     score,
--     DENSE_RANK() OVER (ORDER BY score DESC)
-- FROM Scores;
--
-- Every original score row remains in the result.
-- A rank is calculated for each row.


-- STEP 3: DENSE_RANK()
--
-- DENSE_RANK() is a ranking window function.
--
-- It assigns ranks to rows based on the specified ordering.
--
-- Syntax:
--
-- DENSE_RANK() OVER (ORDER BY column_name DESC)
--
-- Important behaviour:
--
-- 1. Equal values receive the same rank.
-- 2. The next distinct value receives the next rank.
-- 3. No ranking gaps are created.
--
-- Example:
--
-- score | DENSE_RANK
-- -----------------
-- 100   | 1
-- 90    | 2
-- 90    | 2
-- 80    | 3
-- 70    | 4


-- STEP 4: UNDERSTANDING OVER()
--
-- OVER() defines the window of rows used by
-- the window function.
--
-- In our query:
--
-- DENSE_RANK() OVER (ORDER BY score DESC)
--
-- ORDER BY score DESC tells the ranking function
-- how to arrange the scores before assigning ranks.
--
-- DESC means descending order.
--
-- Highest score comes first.


-- STEP 5: ORDER BY score DESC INSIDE OVER()
--
-- This determines the ranking order.
--
-- Example:
--
-- Scores:
-- 3.50, 3.65, 4.00, 3.85, 4.00, 3.65
--
-- Ranking order:
--
-- 4.00
-- 4.00
-- 3.85
-- 3.65
-- 3.65
-- 3.50
--
-- Ranks:
--
-- 1
-- 1
-- 2
-- 3
-- 3
-- 4


-- STEP 6: ORDER BY score DESC AT THE END
--
-- This ORDER BY controls the final output order.
--
-- Important:
--
-- ORDER BY inside OVER() controls ranking.
--
-- ORDER BY at the end controls how rows are displayed.
--
-- Both are used for different purposes.
--
-- In this problem, both use descending score order.


-- ============================================================
-- 8. DIFFERENCE BETWEEN RANK(), DENSE_RANK()
--    AND ROW_NUMBER()
-- ============================================================

-- Let's use this sample:
--
-- score:
-- 100
-- 90
-- 90
-- 80
-- 70
--
--
-- ROW_NUMBER()
--
-- Assigns a unique sequential number to every row.
--
-- score | ROW_NUMBER
-- ------------------
-- 100   | 1
-- 90    | 2
-- 90    | 3
-- 80    | 4
-- 70    | 5
--
-- Duplicate scores receive different row numbers.
--
--
-- RANK()
--
-- Equal values receive the same rank.
-- The next rank has a gap.
--
-- score | RANK
-- ------------
-- 100   | 1
-- 90    | 2
-- 90    | 2
-- 80    | 4
-- 70    | 5
--
--
-- DENSE_RANK()
--
-- Equal values receive the same rank.
-- The next rank has no gap.
--
-- score | DENSE_RANK
-- -----------------
-- 100   | 1
-- 90    | 2
-- 90    | 2
-- 80    | 3
-- 70    | 4
--
--
-- MAIN DIFFERENCE:
--
-- ROW_NUMBER() : Every row gets a unique number.
-- RANK()       : Duplicate ranks create gaps.
-- DENSE_RANK() : Duplicate ranks do not create gaps.


-- ============================================================
-- 9. WHY NOT USE RANK() FOR THIS PROBLEM?
-- ============================================================

-- If we use:
--
-- RANK() OVER (ORDER BY score DESC)
--
-- Result:
--
-- score | rank
-- ------------
-- 4.00  | 1
-- 4.00  | 1
-- 3.85  | 3
-- 3.65  | 4
-- 3.65  | 4
-- 3.50  | 6
--
-- Notice:
--
-- The ranks 2 and 5 are missing.
--
-- But the problem requires:
--
-- 4.00 -> 1
-- 4.00 -> 1
-- 3.85 -> 2
-- 3.65 -> 3
-- 3.65 -> 3
-- 3.50 -> 4
--
-- Therefore, DENSE_RANK() is correct.


-- ============================================================
-- 10. WHY NOT USE ROW_NUMBER()?
-- ============================================================

-- If we use:
--
-- ROW_NUMBER() OVER (ORDER BY score DESC)
--
-- Result:
--
-- score | row_number
-- -----------------
-- 4.00  | 1
-- 4.00  | 2
-- 3.85  | 3
-- 3.65  | 4
-- 3.65  | 5
-- 3.50  | 6
--
-- Problem:
--
-- Equal scores receive different numbers.
--
-- The requirement says equal scores must receive
-- the same rank.
--
-- Therefore, ROW_NUMBER() is not correct.


-- ============================================================
-- 11. UNDERSTANDING WINDOW FUNCTIONS VS GROUP BY
-- ============================================================

-- GROUP BY groups rows together.
--
-- Example:
--
-- SELECT
--     score,
--     COUNT(*) AS total_records
-- FROM Scores
-- GROUP BY score;
--
-- This returns one row per distinct score.
--
-- A window function calculates a value for each row
-- without removing the original rows.
--
-- Example:
--
-- SELECT
--     score,
--     DENSE_RANK() OVER (ORDER BY score DESC) AS `rank`
-- FROM Scores;
--
-- This retains all six original records.


-- ============================================================
-- 12. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: USING ROW_NUMBER()
--
-- ROW_NUMBER() gives different numbers to duplicate scores.
--
-- The problem requires equal scores to have equal ranks.


-- MISTAKE 2: USING RANK()
--
-- RANK() creates gaps after duplicate scores.
--
-- The problem requires ranking without gaps.


-- MISTAKE 3: FORGETTING DESC
--
-- DENSE_RANK() OVER (ORDER BY score)
--
-- This ranks the lowest score first.
--
-- The problem requires the highest score to get rank 1.
--
-- Therefore use DESC.


-- MISTAKE 4: FORGETTING FINAL ORDER BY
--
-- The window function calculates the rank.
--
-- It does not guarantee the order of the final output.
--
-- Use ORDER BY score DESC at the end.


-- MISTAKE 5: USING GROUP BY INSTEAD OF A WINDOW FUNCTION
--
-- GROUP BY may collapse duplicate rows.
--
-- The problem expects every score record to appear.
--
-- Use DENSE_RANK() to retain every row.


-- ============================================================
-- 13. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Write a query using ROW_NUMBER() to rank scores.

-- Q2. Write a query using RANK() to rank scores.

-- Q3. Write a query using DENSE_RANK() to rank scores.

-- Q4. Explain why RANK() creates gaps.

-- Q5. Find the highest score for each group using
--     PARTITION BY.

-- Q6. Find the second-highest distinct score using
--     DENSE_RANK().

-- Q7. What is the difference between GROUP BY
--     and window functions?

-- Q8. What is the difference between ORDER BY inside
--     OVER() and ORDER BY at the end of the query?


-- ============================================================
-- 14. KEY TAKEAWAYS
-- ============================================================

-- 1. Window functions calculate values across related rows.
-- 2. DENSE_RANK() assigns ranks without gaps.
-- 3. RANK() creates gaps after duplicate values.
-- 4. ROW_NUMBER() assigns a unique number to every row.
-- 5. OVER() defines the window for the ranking calculation.
-- 6. ORDER BY score DESC ranks the highest score first.
-- 7. Final ORDER BY controls output ordering.
-- 8. Window functions preserve the original rows.
--
-- Main learning:
--
-- When equal values must have the same rank
-- and ranking must not contain gaps,
-- use DENSE_RANK().
--
-- ============================================================
```