```sql
-- ============================================================
-- LeetCode Problem ID : 595
-- Problem Name        : Big Countries
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topic               : SELECT, WHERE, OR, Comparison Operators
-- Problem Link        : https://leetcode.com/problems/big-countries/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- A country is considered BIG if it satisfies at least
-- ONE of the following conditions:
--
--    1. Its area is greater than or equal to 3,000,000.
--    OR
--    2. Its population is greater than or equal to 25,000,000.
--
-- We need to display:
--    - name
--    - population
--    - area
--
-- Important:
-- A country does not need to satisfy both conditions.
-- Satisfying either one is enough.


-- 2. TABLE STRUCTURE
--
-- Table Name: World
--
-- Column       Data Type
-- -------------------------
-- name         VARCHAR
-- continent    VARCHAR
-- area         INT
-- population   INT
-- gdp          BIGINT


-- 3. SAMPLE DATA
--
-- name         | continent     | area    | population
-- ----------------------------------------------------
-- Afghanistan  | Asia          | 652230  | 25500100
-- Albania      | Europe        | 28748   | 2831741
-- Algeria      | Africa        | 2381741 | 37100000
-- Andorra      | Europe        | 468     | 78115
-- Brazil       | South America | 8515767 | 212559417


-- 4. EXPECTED OUTPUT
--
-- name         | population | area
-- -----------------------------------
-- Afghanistan  | 25500100   | 652230
-- Algeria      | 37100000   | 2381741
-- Brazil       | 212559417  | 8515767


-- 5. SQL SOLUTION
--
-- Find countries where:
--    Area >= 3000000
--    OR
--    Population >= 25000000

SELECT
    name,
    population,
    area
FROM World
WHERE area >= 3000000
   OR population >= 25000000;


-- ============================================================
-- 6. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT tells the database which columns we want
-- to display in the result.
--
-- Here we need three columns:
--
--    name
--    population
--    area
--
-- We are not selecting continent or gdp because
-- the problem does not ask for those columns.


-- STEP 2: FROM World
--
-- FROM tells SQL where to get the data.
--
-- Here our data is stored in the World table.
--
-- SQL will check records from this table.


-- STEP 3: WHERE
--
-- WHERE is used to filter records.
--
-- We only want countries that qualify as BIG.
--
-- So we apply two conditions.


-- STEP 4: FIRST CONDITION
--
-- area >= 3000000
--
-- The >= operator means greater than or equal to.
--
-- It checks whether the country's area is at least
-- 3,000,000.
--
-- Example:
--
-- Afghanistan : 652230  >= 3000000  = FALSE
-- Algeria     : 2381741 >= 3000000  = FALSE
-- Brazil      : 8515767 >= 3000000  = TRUE
--
-- Only Brazil satisfies this condition.


-- STEP 5: SECOND CONDITION
--
-- population >= 25000000
--
-- This checks whether the country's population is
-- at least 25,000,000.
--
-- Example:
--
-- Afghanistan : 25500100  >= 25000000 = TRUE
-- Albania     : 2831741   >= 25000000 = FALSE
-- Algeria     : 37100000  >= 25000000 = TRUE
-- Andorra     : 78115     >= 25000000 = FALSE
-- Brazil      : 212559417 >= 25000000 = TRUE


-- STEP 6: UNDERSTANDING OR
--
-- OR is a logical operator.
--
-- It returns TRUE if at least ONE condition is TRUE.
--
-- Let's understand using our sample data:
--
-- Country      Area Condition  Population Condition  Result
-- -----------------------------------------------------------
-- Afghanistan  FALSE           TRUE                  SELECTED
-- Albania      FALSE           FALSE                 NOT SELECTED
-- Algeria      FALSE           TRUE                  SELECTED
-- Andorra      FALSE           FALSE                 NOT SELECTED
-- Brazil       TRUE            TRUE                  SELECTED
--
-- Therefore, the final output contains:
--
-- Afghanistan
-- Algeria
-- Brazil


-- ============================================================
-- 7. IMPORTANT: DIFFERENCE BETWEEN AND AND OR
-- ============================================================


-- AND:
-- Both conditions must be TRUE.
--
-- Example:
--
-- WHERE area >= 3000000
--   AND population >= 25000000;
--
-- This returns only countries satisfying BOTH conditions.
-- In our sample data, only Brazil qualifies.


-- OR:
-- At least one condition must be TRUE.
--
-- Example:
--
-- WHERE area >= 3000000
--    OR population >= 25000000;
--
-- This returns Afghanistan, Algeria and Brazil.


-- ============================================================
-- 8. COMMON MISTAKE
-- ============================================================


-- Incorrect for this problem:
--
-- WHERE area >= 3000000
--   AND population >= 25000000;
--
-- Why is it incorrect?
--
-- Because the problem says a country is BIG when
-- either condition is satisfied.
--
-- Using AND makes both conditions mandatory.
--
-- Always understand the requirement before choosing
-- a logical operator.


-- ============================================================
-- 9. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Write a query to find countries having an area
--     greater than or equal to 3,000,000 only.

-- Q2. Write a query to find countries having population
--     greater than or equal to 25,000,000 only.

-- Q3. Write a query to find countries where BOTH
--     conditions are satisfied.

-- Q4. What is the difference between:
--
--     WHERE area >= 3000000 AND population >= 25000000
--
--     and
--
--     WHERE area >= 3000000 OR population >= 25000000
--
-- Q5. What will happen if we use > instead of >=?


-- ============================================================
-- 10. KEY TAKEAWAYS
-- ============================================================

-- 1. SELECT specifies which columns to display.
-- 2. FROM specifies the source table.
-- 3. WHERE filters records.
-- 4. >= means greater than or equal to.
-- 5. OR requires at least one condition to be TRUE.
-- 6. AND requires all conditions to be TRUE.
--
-- Main learning:
-- Understand the business requirement first.
-- Then decide whether to use AND or OR.
--
-- ============================================================
```