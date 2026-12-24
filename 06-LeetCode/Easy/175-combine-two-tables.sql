```sql
-- ============================================================
-- LeetCode Problem ID : 175
-- Problem Name        : Combine Two Tables
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topics              : LEFT JOIN, NULL, JOIN, Primary Key,
--                       Foreign Key
-- Problem Link        : https://leetcode.com/problems/combine-two-tables/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have two tables:
--
--    Person
--    Address
--
-- The Person table contains personal information.
--
-- The Address table contains address information.
--
-- We need to write a query to display:
--
--    firstName
--    lastName
--    city
--    state
--
-- The result must include every person, even if
-- that person does not have an address.
--
-- Important:
--
-- If a person does not have an address,
-- city and state should be displayed as NULL.
--
-- This requirement is the reason we use LEFT JOIN.


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================


-- TABLE 1: Person
--
-- Column       Data Type
-- -------------------------
-- personId     INT (Primary Key)
-- lastName     VARCHAR
-- firstName    VARCHAR
--
-- personId uniquely identifies each person.


-- TABLE 2: Address
--
-- Column       Data Type
-- -------------------------
-- addressId    INT (Primary Key)
-- personId     INT (Foreign Key)
-- city         VARCHAR
-- state        VARCHAR
--
-- personId connects Address to Person.
--
-- A person may have an address, or may not have one.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================


-- Person table
--
-- personId | lastName | firstName
-- --------------------------------
-- 1        | Wang     | Allen
-- 2        | Alice    | Bob
-- 3        | Smith    | John
-- 4        | Brown    | David
--
--
-- Address table
--
-- addressId | personId | city       | state
-- --------------------------------------------
-- 1         | 2        | New York   | NY
-- 2         | 3        | Los Angeles| CA
--
--
-- Notice:
--
-- Person 1 (Allen) does not have an address.
-- Person 4 (David) does not have an address.
--
-- We still need to display these people in the result.


-- ============================================================
-- 4. UNDERSTANDING THE REQUIREMENT
-- ============================================================


-- We need all records from the Person table.
--
-- We also need matching city and state information
-- from the Address table.
--
-- Let's understand the matching:
--
-- Person table:
--
-- personId | firstName | lastName
-- --------------------------------
-- 1        | Allen     | Wang
-- 2        | Bob       | Alice
-- 3        | John      | Smith
-- 4        | David     | Brown
--
--
-- Address table:
--
-- personId | city        | state
-- --------------------------------
-- 2        | New York    | NY
-- 3        | Los Angeles | CA
--
--
-- Matching is performed using:
--
-- Person.personId = Address.personId
--
-- Person 2 matches Address 2.
-- Person 3 matches Address 3.
--
-- Person 1 and Person 4 have no matching address.
--
-- But they must still appear in the output.


-- ============================================================
-- 5. EXPECTED OUTPUT
-- ============================================================


-- firstName | lastName | city        | state
-- --------------------------------------------
-- Allen     | Wang     | NULL        | NULL
-- Bob       | Alice    | New York    | NY
-- John      | Smith    | Los Angeles | CA
-- David     | Brown    | NULL        | NULL


-- ============================================================
-- 6. SQL SOLUTION
-- ============================================================


SELECT
    p.firstName,
    p.lastName,
    a.city,
    a.state
FROM Person p
LEFT JOIN Address a
    ON p.personId = a.personId;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT specifies which columns we want in the output.
--
-- p.firstName
-- p.lastName
-- a.city
-- a.state
--
-- We need:
--    First name and last name from Person.
--    City and state from Address.
--
-- Here p and a are table aliases.


-- STEP 2: FROM Person p
--
-- FROM specifies the main table.
--
-- Person is our main table.
--
-- p is an alias for Person.
--
-- Instead of writing:
--
-- Person.firstName
-- Person.lastName
--
-- We can write:
--
-- p.firstName
-- p.lastName
--
-- Table aliases make SQL queries shorter and easier
-- to read, especially when multiple tables are involved.


-- STEP 3: LEFT JOIN Address a
--
-- LEFT JOIN combines records from two tables.
--
-- LEFT JOIN returns:
--
--    1. All rows from the LEFT table.
--    2. Matching rows from the RIGHT table.
--    3. NULL values for right-table columns
--       when no matching record exists.
--
-- In our query:
--
-- LEFT table  = Person
-- RIGHT table = Address
--
-- Therefore:
--
-- Every person will appear in the output,
-- even when there is no matching address.


-- STEP 4: ON p.personId = a.personId
--
-- ON specifies the matching condition between
-- the two tables.
--
-- Here we compare:
--
--    Person.personId
--    Address.personId
--
-- If both values are equal, the records are matched.
--
-- Example:
--
-- Person.personId | Address.personId | Match?
-- ---------------------------------------------
-- 1               | NULL             | NO
-- 2               | 2                | YES
-- 3               | 3                | YES
-- 4               | NULL             | NO
--
-- The actual JOIN checks the Address table for
-- matching personId values.
--
-- If no match exists, Address columns become NULL.


-- ============================================================
-- 8. UNDERSTANDING LEFT JOIN WITH A VISUAL EXAMPLE
-- ============================================================


-- LEFT TABLE: Person
--
-- personId | firstName
-- --------------------
-- 1        | Allen
-- 2        | Bob
-- 3        | John
-- 4        | David
--
--
-- RIGHT TABLE: Address
--
-- personId | city
-- ----------------
-- 2        | New York
-- 3        | Los Angeles
--
--
-- LEFT JOIN RESULT:
--
-- personId | firstName | city
-- -----------------------------
-- 1        | Allen     | NULL
-- 2        | Bob       | New York
-- 3        | John      | Los Angeles
-- 4        | David     | NULL
--
--
-- Observe:
--
-- All four persons are returned.
--
-- Only two persons have matching addresses.
--
-- The remaining persons have NULL in the address columns.


-- ============================================================
-- 9. WHAT HAPPENS IF WE USE INNER JOIN?
-- ============================================================


SELECT
    p.firstName,
    p.lastName,
    a.city,
    a.state
FROM Person p
INNER JOIN Address a
    ON p.personId = a.personId;


-- INNER JOIN returns only matching records.
--
-- Expected output:
--
-- firstName | lastName | city        | state
-- --------------------------------------------
-- Bob       | Alice    | New York    | NY
-- John      | Smith    | Los Angeles | CA
--
--
-- Allen and David are missing because they do not
-- have matching records in Address.
--
-- This is NOT the required result for this problem.


-- ============================================================
-- 10. DIFFERENCE BETWEEN LEFT JOIN AND INNER JOIN
-- ============================================================


-- LEFT JOIN:
--
-- Returns every record from the left table.
-- Matching records are retrieved from the right table.
-- Missing right-side values become NULL.
--
--
-- INNER JOIN:
--
-- Returns only records that have matching values
-- in both tables.
--
--
-- Comparison:
--
-- Person | Address Exists? | LEFT JOIN | INNER JOIN
-- ---------------------------------------------------
-- Allen  | No              | YES       | NO
-- Bob    | Yes             | YES       | YES
-- John   | Yes             | YES       | YES
-- David  | No              | YES       | NO


-- ============================================================
-- 11. UNDERSTANDING NULL
-- ============================================================


-- NULL represents a missing or unknown value.
--
-- In this problem:
--
-- NULL in city and state means that no matching
-- address record was found.
--
-- Important:
--
-- NULL is not the same as:
--
--    0
--    ''
--    'NULL'
--
-- These are different values.
--
-- To check whether a column is NULL, use:
--
-- IS NULL
--
-- Example:
--
-- SELECT
--     p.personId,
--     p.firstName
-- FROM Person p
-- LEFT JOIN Address a
--     ON p.personId = a.personId
-- WHERE a.personId IS NULL;
--
-- This query finds people who do not have
-- a matching address.


-- IMPORTANT:
--
-- Do not write:
--
-- WHERE a.personId = NULL
--
-- This is incorrect.
--
-- SQL uses IS NULL to test for NULL values.


-- ============================================================
-- 12. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: USING INNER JOIN
--
-- INNER JOIN removes people without addresses.
--
-- Requirement says all persons must be returned.
-- Therefore use LEFT JOIN.


-- MISTAKE 2: REVERSING THE TABLES
--
-- FROM Address a
-- LEFT JOIN Person p
--     ON p.personId = a.personId;
--
-- This returns all rows from Address,
-- not all rows from Person.
--
-- Person must be the left table.


-- MISTAKE 3: INCORRECT JOIN CONDITION
--
-- ON p.personId = a.addressId
--
-- This compares unrelated columns.
--
-- The correct relationship is:
--
-- ON p.personId = a.personId


-- MISTAKE 4: CHECKING NULL WITH =
--
-- WHERE a.personId = NULL
--
-- Incorrect.
--
-- Use:
--
-- WHERE a.personId IS NULL


-- ============================================================
-- 13. PRACTICE QUESTIONS
-- ============================================================


-- Q1. Display all persons along with their city and state
--     using LEFT JOIN.

-- Q2. Display only persons who have an address.

-- Q3. Display persons who do not have an address.

-- Q4. Change the LEFT JOIN to INNER JOIN.
--     What happens to persons without an address?

-- Q5. Display personId, firstName and city.

-- Q6. What is the difference between ON and WHERE
--     in a JOIN query?

-- Q7. Can one person have multiple address records?
--     What will happen to the output if that occurs?


-- ============================================================
-- 14. KEY TAKEAWAYS
-- ============================================================


-- 1. JOIN combines data from multiple tables.
-- 2. LEFT JOIN returns all rows from the left table.
-- 3. Matching records are retrieved from the right table.
-- 4. Missing right-side values are represented by NULL.
-- 5. INNER JOIN returns only matching records.
-- 6. ON specifies the join condition.
-- 7. Table aliases make queries easier to read.
-- 8. Use IS NULL to check for NULL values.
--
-- Main learning:
--
-- When the requirement says:
-- "Return all records from the first table,
-- even if there is no matching record in the second table."
--
-- Think about LEFT JOIN.
--
-- ============================================================
```