```sql
-- ============================================================
-- LeetCode Problem ID : 1683
-- Problem Name        : Invalid Tweets
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topics              : SELECT, WHERE, LENGTH(), String Functions
-- Problem Link        : https://leetcode.com/problems/invalid-tweets/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Tweets.
--
-- Each record represents a tweet posted by a user.
--
-- The table contains:
--
--    tweet_id : Unique ID of the tweet
--    content  : Text content of the tweet
--
-- A tweet is considered INVALID if its content contains
-- MORE THAN 15 characters.
--
-- We need to find the IDs of all invalid tweets.
--
-- Important:
-- If the content length is greater than 15,
-- the tweet is invalid.
--
-- If the content length is exactly 15,
-- the tweet is valid.


-- 2. TABLE STRUCTURE
--
-- Table Name: Tweets
--
-- Column       Data Type
-- -------------------------
-- tweet_id     INT
-- content      VARCHAR(255)


-- 3. SAMPLE DATA
--
-- tweet_id | content
-- ------------------------------------------------
-- 1        | Vote for Biden
-- 2        | Let us make America great again!
--
--
-- Let's count the characters:
--
-- Tweet ID 1:
-- Content: Vote for Biden
-- Length : 14 characters
-- Status : VALID
--
-- Tweet ID 2:
-- Content: Let us make America great again!
-- Length : 34 characters
-- Status : INVALID


-- 4. EXPECTED OUTPUT
--
-- tweet_id
-- --------
-- 2


-- 5. SQL SOLUTION
--
-- LENGTH() calculates the length of the content.
--
-- WHERE filters tweets whose content length
-- is greater than 15.

SELECT
    tweet_id
FROM Tweets
WHERE LENGTH(content) > 15;


-- ============================================================
-- 6. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT tells SQL which columns we want to display.
--
-- Here the problem asks us to return only tweet IDs.
--
-- Therefore:
--
-- SELECT tweet_id
--
-- We do not need to display the content column.


-- STEP 2: FROM Tweets
--
-- FROM specifies the table from which we want
-- to retrieve the data.
--
-- Here the table name is Tweets.
--
-- SQL will read the records from this table.


-- STEP 3: LENGTH(content)
--
-- LENGTH() is a built-in string function in MySQL.
--
-- It returns the length of a string in BYTES.
--
-- Syntax:
--
-- LENGTH(string)
--
-- Example:
--
-- SELECT LENGTH('Hello');
--
-- Result:
-- 5
--
-- Another example:
--
-- SELECT LENGTH('SQL');
--
-- Result:
-- 3
--
-- In our problem:
--
-- LENGTH(content)
--
-- calculates the length of each tweet's content.


-- STEP 4: WHERE LENGTH(content) > 15
--
-- WHERE filters records based on a condition.
--
-- Here the condition is:
--
-- LENGTH(content) > 15
--
-- This means:
--
-- Calculate the length of the content.
-- Check whether the result is greater than 15.
-- Return only those records where the condition is TRUE.


-- STEP 5: UNDERSTANDING THE CONDITION
--
-- Let's evaluate the sample data:
--
-- tweet_id | content                         | Length | Result
-- ------------------------------------------------------------
-- 1        | Vote for Biden                  | 14     | VALID
-- 2        | Let us make America great again!| 34     | INVALID
--
-- Tweet 1:
--
-- LENGTH(content) = 14
--
-- 14 > 15 is FALSE.
--
-- Therefore, tweet 1 is not returned.
--
--
-- Tweet 2:
--
-- LENGTH(content) = 34
--
-- 34 > 15 is TRUE.
--
-- Therefore, tweet 2 is returned.


-- ============================================================
-- 7. UNDERSTANDING > AND >=
-- ============================================================

-- The problem says MORE THAN 15 characters.
--
-- Therefore, we must use:
--
-- LENGTH(content) > 15
--
-- Let's understand the difference:
--
-- Length | > 15 | >= 15
-- -----------------------
-- 10     | FALSE| FALSE
-- 14     | FALSE| FALSE
-- 15     | FALSE| TRUE
-- 16     | TRUE | TRUE
-- 20     | TRUE | TRUE
--
-- Important:
--
-- >  means strictly greater than.
-- >= means greater than or equal to.
--
-- If the requirement says MORE THAN 15,
-- use > 15.
--
-- If the requirement says AT LEAST 15,
-- use >= 15.


-- ============================================================
-- 8. UNDERSTANDING LENGTH() AND CHAR_LENGTH()
-- ============================================================

-- MySQL provides two functions:
--
-- 1. LENGTH()
-- 2. CHAR_LENGTH()
--
-- LENGTH():
-- Returns the number of bytes.
--
-- CHAR_LENGTH():
-- Returns the number of characters.
--
-- Example:
--
-- SELECT
--     LENGTH('Hello') AS byte_length,
--     CHAR_LENGTH('Hello') AS character_length;
--
-- Expected output:
--
-- byte_length | character_length
-- -------------------------------
-- 5           | 5
--
--
-- For ordinary English characters, both usually return
-- the same result.
--
-- For multi-byte characters, the results can differ.
--
-- Example:
--
-- SELECT
--     LENGTH('é') AS byte_length,
--     CHAR_LENGTH('é') AS character_length;
--
-- Under UTF-8 (utf8mb4):
-- LENGTH() may return 2 bytes.
-- CHAR_LENGTH() returns 1 character.
--
-- Important:
-- LeetCode 1683 expects the MySQL LENGTH() solution.
-- Use the requested function for this problem.


-- ============================================================
-- 9. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1:
--
-- SELECT tweet_id
-- FROM Tweets
-- WHERE LENGTH(content) >= 15;
--
-- Why is this incorrect?
--
-- Because >= 15 also includes tweets having exactly 15
-- characters.
--
-- The problem asks for MORE THAN 15 characters.


-- MISTAKE 2:
--
-- SELECT tweet_id
-- FROM Tweets
-- WHERE content > 15;
--
-- Why is this incorrect?
--
-- Because content contains text.
-- We must calculate its length before comparing it
-- with the number 15.


-- MISTAKE 3:
--
-- SELECT content
-- FROM Tweets
-- WHERE LENGTH(content) > 15;
--
-- Why is this not the requested output?
--
-- Because the problem asks for tweet_id,
-- not the content of the tweet.


-- MISTAKE 4:
--
-- SELECT tweet_id
-- FROM Tweets
-- WHERE LENGTH(content) < 15;
--
-- Why is this incorrect?
--
-- This returns tweets having fewer than 15 characters.
-- We need tweets having more than 15 characters.


-- ============================================================
-- 10. ALTERNATIVE: USING CHAR_LENGTH()
-- ============================================================

-- This is another valid way to count characters
-- in MySQL.
--
-- CHAR_LENGTH() returns the number of characters
-- rather than the number of bytes.

SELECT
    tweet_id
FROM Tweets
WHERE CHAR_LENGTH(content) > 15;

-- For the ordinary English text in this LeetCode problem,
-- this gives the same expected result.


-- ============================================================
-- 11. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Write a query to display tweets having fewer
--     than 15 characters.

-- Q2. Write a query to display tweets having exactly
--     15 characters.

-- Q3. Display tweet_id and content length for every tweet.

-- Q4. Find tweets having content length greater than
--     or equal to 20.

-- Q5. What is the difference between LENGTH()
--     and CHAR_LENGTH() in MySQL?

-- Q6. What is the difference between > and >=?

-- Q7. Write a query to find tweets whose content
--     length is between 10 and 15 characters.


-- ============================================================
-- 12. KEY TAKEAWAYS
-- ============================================================

-- 1. LENGTH() is a MySQL string function.
-- 2. LENGTH() returns the number of bytes.
-- 3. CHAR_LENGTH() returns the number of characters.
-- 4. WHERE filters records based on a condition.
-- 5. > means strictly greater than.
-- 6. >= means greater than or equal to.
-- 7. Understand the exact requirement before selecting
--    a comparison operator.
--
-- Main learning:
-- When a problem asks you to filter data based on
-- text length, use an appropriate string-length function.
--
-- ============================================================
```