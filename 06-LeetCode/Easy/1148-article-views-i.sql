

```sql
-- ============================================================
-- LeetCode Problem ID : 1148
-- Problem Name        : Article Views I
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topics              : SELECT, WHERE, DISTINCT, ORDER BY
-- Problem Link        : https://leetcode.com/problems/article-views-i/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Views.
--
-- Each record represents a person viewing an article.
--
-- The table contains:
--    article_id : ID of the article
--    author_id  : ID of the author
--    viewer_id  : ID of the person viewing the article
--    view_date  : Date when the article was viewed
--
-- Find all authors who viewed at least one of their
-- own articles.
--
-- In other words:
--
--    author_id = viewer_id
--
-- Return the author IDs only.
--
-- If an author viewed multiple articles or viewed
-- their own article multiple times, display their ID
-- only once.
--
-- Sort the result in ascending order.


-- 2. TABLE STRUCTURE
--
-- Table Name: Views
--
-- Column       Data Type
-- -------------------------
-- article_id   INT
-- author_id    INT
-- viewer_id    INT
-- view_date    DATE


-- 3. SAMPLE DATA
--
-- article_id | author_id | viewer_id | view_date
-- ------------------------------------------------
-- 1          | 3         | 5         | 2019-08-01
-- 1          | 3         | 3         | 2019-08-02
-- 2          | 7         | 7         | 2019-08-01
-- 2          | 7         | 6         | 2019-08-02
-- 4          | 7         | 1         | 2019-07-22
-- 3          | 4         | 4         | 2019-07-21
-- 3          | 4         | 4         | 2019-07-21


-- 4. UNDERSTANDING THE REQUIREMENT
--
-- We need to find authors who viewed their own articles.
--
-- Compare these two columns:
--
--    author_id
--    viewer_id
--
-- If both values are equal, the author viewed their
-- own article.
--
-- Let's check some sample records:
--
-- article_id | author_id | viewer_id | Own Article View?
-- --------------------------------------------------------
-- 1          | 3         | 5         | NO
-- 1          | 3         | 3         | YES
-- 2          | 7         | 7         | YES
-- 2          | 7         | 6         | NO
-- 4          | 7         | 1         | NO
-- 3          | 4         | 4         | YES
-- 3          | 4         | 4         | YES
--
-- Authors who viewed their own articles:
--
-- 3, 7, 4, 4
--
-- But we need unique author IDs only.


-- 5. EXPECTED OUTPUT
--
-- id
-- --
-- 3
-- 4
-- 7


-- 6. SQL SOLUTION
--
-- DISTINCT removes duplicate author IDs.
-- WHERE checks whether the author viewed their own article.
-- ORDER BY sorts the result in ascending order.

SELECT DISTINCT
    author_id AS id
FROM Views
WHERE author_id = viewer_id
ORDER BY id ASC;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT tells SQL which column we want in the output.
--
-- Here we need author_id.
--
-- SELECT author_id
-- FROM Views;


-- STEP 2: DISTINCT
--
-- DISTINCT removes duplicate records from the result.
--
-- Consider this data:
--
-- author_id
-- ----------
-- 3
-- 7
-- 4
-- 4
--
-- Without DISTINCT, author 4 appears twice.
--
-- With DISTINCT:
--
-- 3
-- 7
-- 4
--
-- Each author ID appears only once.
--
-- Important:
-- DISTINCT applies to the selected column or combination
-- of selected columns.


-- STEP 3: AS id
--
-- AS is used to give a column an alias.
--
-- author_id AS id
--
-- This means:
-- Display the author_id column with the output name id.
--
-- The original table column is still named author_id.
-- The alias changes only the output column heading.


-- STEP 4: FROM Views
--
-- FROM tells SQL which table contains the data.
--
-- Here the source table is Views.


-- STEP 5: WHERE author_id = viewer_id
--
-- WHERE filters the rows.
--
-- The equality operator (=) checks whether two values
-- are equal.
--
-- Here:
--
-- author_id = viewer_id
--
-- If the author ID and viewer ID are equal,
-- that row represents the author viewing their own article.
--
-- Example:
--
-- author_id | viewer_id | Condition
-- ----------------------------------
-- 3         | 5         | FALSE
-- 3         | 3         | TRUE
-- 7         | 7         | TRUE
-- 7         | 6         | FALSE
-- 4         | 4         | TRUE
--
-- Only TRUE records are returned.


-- STEP 6: ORDER BY id ASC
--
-- ORDER BY sorts the result.
--
-- ASC means ascending order.
--
-- Example:
--
-- Before sorting:
-- 7
-- 3
-- 4
--
-- After sorting:
-- 3
-- 4
-- 7
--
-- ASC is the default sorting direction.
-- Therefore, ORDER BY id also works.


-- ============================================================
-- 8. WHAT HAPPENS WITHOUT DISTINCT?
-- ============================================================

SELECT
    author_id AS id
FROM Views
WHERE author_id = viewer_id
ORDER BY id ASC;

-- Possible output:
--
-- id
-- --
-- 3
-- 4
-- 4
-- 7
--
-- Author 4 appears twice because there are two matching rows.
--
-- The problem asks for unique author IDs.
-- Therefore, DISTINCT is required.


-- ============================================================
-- 9. COMMON MISTAKES
-- ============================================================

-- MISTAKE 1:
--
-- SELECT author_id
-- FROM Views
-- WHERE author_id = viewer_id;
--
-- Problem:
-- Duplicate author IDs may appear.


-- MISTAKE 2:
--
-- SELECT DISTINCT author_id, viewer_id
-- FROM Views;
--
-- Problem:
-- This returns unique combinations of author_id and viewer_id.
-- It does not filter for authors viewing their own articles.


-- MISTAKE 3:
--
-- SELECT DISTINCT author_id AS id
-- FROM Views
-- WHERE author_id = viewer_id;
--
-- This is logically correct, but it does not explicitly
-- sort the result.
--
-- Add ORDER BY id ASC to satisfy the sorting requirement.


-- ============================================================
-- 10. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Write a query to display all author IDs without duplicates.

-- Q2. Find all records where author_id is equal to viewer_id.

-- Q3. Find unique viewer IDs from the Views table.

-- Q4. Display all author IDs in descending order.

-- Q5. What is the difference between DISTINCT and GROUP BY?

-- Q6. What happens if we remove DISTINCT from the solution?


-- ============================================================
-- 11. KEY TAKEAWAYS
-- ============================================================

-- 1. DISTINCT removes duplicate values.
-- 2. WHERE filters rows based on a condition.
-- 3. The equality operator (=) compares two values.
-- 4. AS creates a column alias.
-- 5. ORDER BY sorts the output.
-- 6. ASC means ascending order.
--
-- Main learning:
-- When a question asks for unique values,
-- consider using DISTINCT.
--
-- ============================================================
```

