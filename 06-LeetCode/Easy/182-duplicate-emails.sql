```sql
-- ============================================================
-- LeetCode Problem ID : 182
-- Problem Name        : Duplicate Emails
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topics              : GROUP BY, HAVING, COUNT(), Duplicates
-- Problem Link        : https://leetcode.com/problems/duplicate-emails/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Person.
--
-- Each record contains:
--
--    id       : Unique ID of the person
--    email    : Email address of the person
--
-- We need to find all email addresses that appear
-- more than once in the Person table.
--
-- Important:
--
-- If an email appears only once, it should not be returned.
--
-- If an email appears two or more times,
-- it should be returned only once.
--
-- Example:
--
-- Email             Occurrences
-- --------------------------------
-- john@example.com  2
-- mary@example.com  1
-- bob@example.com   3
--
-- Expected result:
--
-- john@example.com
-- bob@example.com


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================

-- Table Name: Person
--
-- Column       Data Type
-- -------------------------
-- id           INT (Primary Key)
-- email        VARCHAR
--
-- id uniquely identifies each person.
--
-- Email values may be duplicated.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================

-- id | email
-- --------------------------------
-- 1  | john@example.com
-- 2  | bob@example.com
-- 3  | john@example.com
-- 4  | alice@example.com
-- 5  | bob@example.com
-- 6  | bob@example.com
--
--
-- Let's count the email occurrences:
--
-- john@example.com  -> 2 times
-- bob@example.com   -> 3 times
-- alice@example.com -> 1 time
--
-- We need emails appearing more than once.


-- ============================================================
-- 4. EXPECTED OUTPUT
-- ============================================================

-- email
-- -----------------
-- john@example.com
-- bob@example.com


-- ============================================================
-- 5. UNDERSTANDING THE REQUIREMENT
-- ============================================================

-- We need to identify duplicate email addresses.
--
-- A duplicate means the same email exists
-- in multiple rows.
--
-- We must:
--
-- 1. Group rows having the same email.
-- 2. Count the number of rows in each group.
-- 3. Return groups having more than one row.
--
-- Example:
--
-- email             | COUNT(*)
-- --------------------------------
-- john@example.com  | 2
-- bob@example.com   | 3
-- alice@example.com | 1
--
-- Only groups with COUNT(*) > 1 qualify.


-- ============================================================
-- 6. SQL SOLUTION
-- ============================================================

SELECT
    email AS Email
FROM Person
GROUP BY email
HAVING COUNT(*) > 1;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT specifies which columns we want in the output.
--
-- Here we need only the email column.
--
-- SELECT email
-- FROM Person;
--
-- This would return all email values,
-- including duplicates.


-- STEP 2: FROM Person
--
-- FROM specifies the source table.
--
-- Here the table name is Person.
--
-- SQL reads email values from this table.


-- STEP 3: UNDERSTANDING GROUP BY
--
-- GROUP BY combines rows having the same value
-- into a group.
--
-- Syntax:
--
-- SELECT column_name
-- FROM table_name
-- GROUP BY column_name;
--
-- Example:
--
-- SELECT email
-- FROM Person
-- GROUP BY email;
--
-- Result:
--
-- email
-- -----------------
-- john@example.com
-- bob@example.com
-- alice@example.com
--
-- Notice:
--
-- Each email appears only once in the grouped result.
--
-- Important:
--
-- GROUP BY creates groups.
-- It does not directly tell us which groups
-- contain duplicates.


-- STEP 4: UNDERSTANDING COUNT()
--
-- COUNT() is an aggregate function.
--
-- It counts rows or non-NULL values.
--
-- Example:
--
-- SELECT
--     email,
--     COUNT(*) AS total_count
-- FROM Person
-- GROUP BY email;
--
-- Result:
--
-- email             | total_count
-- ---------------------------------
-- john@example.com  | 2
-- bob@example.com   | 3
-- alice@example.com | 1
--
-- Explanation:
--
-- COUNT(*) counts all rows in each email group.
--
-- john@example.com appears in two rows.
-- bob@example.com appears in three rows.
-- alice@example.com appears in one row.


-- STEP 5: UNDERSTANDING HAVING
--
-- HAVING filters groups created by GROUP BY.
--
-- Syntax:
--
-- GROUP BY column_name
-- HAVING aggregate_condition;
--
-- Our condition:
--
-- HAVING COUNT(*) > 1
--
-- This means:
--
-- Return only those email groups where
-- the number of rows is greater than one.
--
-- Example:
--
-- email             | COUNT(*) | COUNT(*) > 1
-- ------------------------------------------------
-- john@example.com  | 2        | TRUE
-- bob@example.com   | 3        | TRUE
-- alice@example.com | 1        | FALSE
--
-- Therefore:
--
-- john@example.com
-- bob@example.com
--
-- are returned.


-- ============================================================
-- 8. UNDERSTANDING GROUP BY AND HAVING TOGETHER
-- ============================================================

-- Let's break down the query:
--
-- SELECT email
-- FROM Person
-- GROUP BY email
-- HAVING COUNT(*) > 1;
--
--
-- First:
--
-- FROM Person
--
-- Reads all records.
--
--
-- Second:
--
-- GROUP BY email
--
-- Creates one group for each unique email.
--
--
-- Third:
--
-- HAVING COUNT(*) > 1
--
-- Filters groups containing more than one record.
--
--
-- Finally:
--
-- SELECT email
--
-- Displays the duplicate email addresses.


-- ============================================================
-- 9. DIFFERENCE BETWEEN WHERE AND HAVING
-- ============================================================

-- WHERE filters individual rows.
--
-- HAVING filters groups after GROUP BY.
--
--
-- Example of WHERE:
--
-- SELECT *
-- FROM Person
-- WHERE email = 'john@example.com';
--
-- This filters individual records.
--
--
-- Example of HAVING:
--
-- SELECT
--     email,
--     COUNT(*) AS total_count
-- FROM Person
-- GROUP BY email
-- HAVING COUNT(*) > 1;
--
-- This filters grouped email records.
--
--
-- IMPORTANT:
--
-- WHERE is used to filter rows.
-- HAVING is used to filter groups.
--
-- Aggregate conditions such as COUNT(*) > 1
-- are normally written in HAVING.


-- ============================================================
-- 10. DIFFERENCE BETWEEN COUNT(*) AND COUNT(email)
-- ============================================================

-- COUNT(*) counts all rows.
--
-- COUNT(email) counts only rows where email is NOT NULL.
--
-- Example:
--
-- id | email
-- ------------------
-- 1  | john@example.com
-- 2  | NULL
-- 3  | john@example.com
--
--
-- Query:
--
-- SELECT
--     COUNT(*) AS total_rows,
--     COUNT(email) AS non_null_emails
-- FROM Person;
--
-- Result:
--
-- total_rows | non_null_emails
-- ----------------------------
-- 3          | 2
--
--
-- In this problem, email values are guaranteed NOT NULL.
--
-- Therefore, both COUNT(*) and COUNT(email)
-- would give the same counts.


-- ============================================================
-- 11. ALTERNATIVE SOLUTION USING A SUBQUERY
-- ============================================================

-- We can also find duplicate emails using a subquery.

SELECT
    email
FROM
(
    SELECT
        email,
        COUNT(*) AS total_count
    FROM Person
    GROUP BY email
) AS EmailCounts
WHERE total_count > 1;


-- Explanation:
--
-- INNER QUERY:
--
-- SELECT email, COUNT(*) AS total_count
-- FROM Person
-- GROUP BY email
--
-- It creates email groups and calculates their counts.
--
--
-- OUTER QUERY:
--
-- WHERE total_count > 1
--
-- It filters the grouped result to find duplicates.
--
-- Both approaches return the same duplicate email values.


-- ============================================================
-- 12. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: USING DISTINCT ONLY
--
-- SELECT DISTINCT email
-- FROM Person;
--
-- Problem:
--
-- DISTINCT returns every unique email.
-- It does not identify which emails were duplicated.
--
-- alice@example.com would also appear.


-- MISTAKE 2: USING WHERE COUNT(*) > 1
--
-- SELECT email
-- FROM Person
-- WHERE COUNT(*) > 1
-- GROUP BY email;
--
-- Problem:
--
-- WHERE cannot directly filter aggregate results
-- like COUNT(*) in this way.
--
-- Use HAVING instead.


-- MISTAKE 3: FORGETTING GROUP BY
--
-- SELECT email, COUNT(*)
-- FROM Person
-- HAVING COUNT(*) > 1;
--
-- Problem:
--
-- We need to group records by email first.
--
-- Correct:
--
-- GROUP BY email
-- HAVING COUNT(*) > 1;


-- MISTAKE 4: USING COUNT(*) = 2
--
-- HAVING COUNT(*) = 2
--
-- Problem:
--
-- This returns only emails appearing exactly twice.
--
-- The requirement says more than once.
--
-- Correct:
--
-- HAVING COUNT(*) > 1;


-- ============================================================
-- 13. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Find emails that appear exactly twice.

-- Q2. Find emails that appear at least three times.

-- Q3. Display email and its occurrence count.

-- Q4. Find the email with the highest occurrence count.

-- Q5. Find emails that appear only once.

-- Q6. Explain the difference between WHERE and HAVING.

-- Q7. What is the difference between COUNT(*) and COUNT(email)?

-- Q8. Can we find duplicate records using a SELF JOIN?

-- Q9. Write a query to identify duplicate email addresses
--     without using GROUP BY.


-- ============================================================
-- 14. KEY TAKEAWAYS
-- ============================================================

-- 1. GROUP BY groups records having the same values.
-- 2. COUNT(*) counts rows in each group.
-- 3. HAVING filters groups.
-- 4. WHERE filters individual rows.
-- 5. DISTINCT returns unique values.
-- 6. COUNT(*) counts all rows.
-- 7. COUNT(column) ignores NULL values.
-- 8. COUNT(*) > 1 identifies duplicate groups.
--
-- Main learning:
--
-- When a problem asks you to find duplicate records:
--
--    1. Identify the column to check.
--    2. GROUP BY that column.
--    3. Use COUNT() to count occurrences.
--    4. Use HAVING COUNT(*) > 1.
--
-- ============================================================
```