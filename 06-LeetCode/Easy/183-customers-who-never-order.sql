```sql
-- ============================================================
-- LeetCode Problem ID : 183
-- Problem Name        : Customers Who Never Order
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topics              : LEFT JOIN, IS NULL, NOT EXISTS,
--                       NOT IN, Anti Join
-- Problem Link        : https://leetcode.com/problems/customers-who-never-order/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have two tables:
--
--    Customers
--    Orders
--
-- The Customers table stores customer information.
--
-- The Orders table stores customer order information.
--
-- We need to find customers who have NEVER placed
-- any orders.
--
-- Return the customer names.
--
-- Important:
--
-- We need customers who exist in the Customers table
-- but do not have a matching record in the Orders table.
--
-- This is a typical ANTI-JOIN requirement.


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================


-- TABLE 1: Customers
--
-- Column       Data Type
-- -------------------------
-- id           INT (Primary Key)
-- name         VARCHAR
--
-- id uniquely identifies each customer.


-- TABLE 2: Orders
--
-- Column       Data Type
-- -------------------------
-- id           INT (Primary Key)
-- customerId   INT (Foreign Key)
--
-- customerId identifies which customer placed the order.
--
-- One customer can place multiple orders.
--
-- A customer may also have no orders.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================


-- Customers table:
--
-- id | name
-- -----------
-- 1  | Joe
-- 2  | Henry
-- 3  | Sam
-- 4  | Max
--
--
-- Orders table:
--
-- id | customerId
-- ----------------
-- 1  | 3
-- 2  | 1
--
--
-- Understanding the data:
--
-- Joe:
-- Customer ID = 1
-- Has an order.
--
-- Henry:
-- Customer ID = 2
-- Does not have an order.
--
-- Sam:
-- Customer ID = 3
-- Has an order.
--
-- Max:
-- Customer ID = 4
-- Does not have an order.
--
-- Therefore:
--
-- Henry and Max never placed orders.


-- ============================================================
-- 4. EXPECTED OUTPUT
-- ============================================================


-- Customers
-- ----------
-- Henry
-- Max


-- ============================================================
-- 5. UNDERSTANDING THE REQUIREMENT
-- ============================================================


-- We need to compare two tables.
--
-- Customers contains all customers.
--
-- Orders contains customers who placed orders.
--
-- We need customers without a matching order.
--
-- Matching condition:
--
-- Customers.id = Orders.customerId
--
--
-- Customer | Customer ID | Matching Order? | Result
-- --------------------------------------------------
-- Joe      | 1           | YES              | Exclude
-- Henry    | 2           | NO               | Include
-- Sam      | 3           | YES              | Exclude
-- Max      | 4           | NO               | Include
--
--
-- We need to retain customers for whom no matching
-- order exists.


-- ============================================================
-- 6. SQL SOLUTION USING LEFT JOIN
-- ============================================================


SELECT
    c.name AS Customers
FROM Customers c
LEFT JOIN Orders o
    ON c.id = o.customerId
WHERE o.customerId IS NULL;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: SELECT
--
-- SELECT specifies which column we want in the output.
--
-- Here we need customer names.
--
-- c.name AS Customers
--
-- The alias Customers is used as the output column name.


-- STEP 2: FROM Customers c
--
-- FROM specifies the main table.
--
-- Customers is our left-side table.
--
-- c is an alias for Customers.
--
-- We start with Customers because we need to consider
-- every customer, including those without orders.


-- STEP 3: LEFT JOIN Orders o
--
-- LEFT JOIN combines records from two tables.
--
-- It returns:
--
-- 1. All rows from the left table.
-- 2. Matching rows from the right table.
-- 3. NULL values for right-table columns when
--    no matching record exists.
--
-- Here:
--
-- Left table  = Customers
-- Right table = Orders
--
-- Therefore, every customer remains in the result
-- after the LEFT JOIN.


-- STEP 4: ON c.id = o.customerId
--
-- ON defines the matching condition.
--
-- We compare:
--
-- Customers.id
-- Orders.customerId
--
-- If both values match, we find the customer's order.
--
-- Example:
--
-- c.id | c.name | o.customerId
-- --------------------------------
-- 1    | Joe    | 1
-- 2    | Henry  | NULL
-- 3    | Sam    | 3
-- 4    | Max    | NULL
--
-- Henry and Max have no matching order.
--
-- Therefore, their Orders columns contain NULL.


-- STEP 5: WHERE o.customerId IS NULL
--
-- WHERE filters individual rows.
--
-- IS NULL checks whether a value is NULL.
--
-- Here:
--
-- o.customerId IS NULL
--
-- means:
--
-- Return only customers for whom no matching order
-- was found.
--
-- Example:
--
-- Customer | o.customerId | Condition
-- -------------------------------------
-- Joe      | 1             | FALSE
-- Henry    | NULL          | TRUE
-- Sam      | 3             | FALSE
-- Max      | NULL          | TRUE
--
-- Therefore, only Henry and Max are returned.


-- ============================================================
-- 8. UNDERSTANDING THE COMPLETE LEFT JOIN RESULT
-- ============================================================


-- Original Customers:
--
-- id | name
-- -----------
-- 1  | Joe
-- 2  | Henry
-- 3  | Sam
-- 4  | Max
--
--
-- Original Orders:
--
-- id | customerId
-- ----------------
-- 1  | 3
-- 2  | 1
--
--
-- After LEFT JOIN:
--
-- c.id | c.name | o.id | o.customerId
-- ------------------------------------
-- 1    | Joe    | 2    | 1
-- 2    | Henry  | NULL | NULL
-- 3    | Sam    | 1    | 3
-- 4    | Max    | NULL | NULL
--
--
-- Now apply:
--
-- WHERE o.customerId IS NULL
--
--
-- Final result:
--
-- Customers
-- ----------
-- Henry
-- Max


-- ============================================================
-- 9. ALTERNATIVE SOLUTION USING NOT EXISTS
-- ============================================================


SELECT
    c.name AS Customers
FROM Customers c
WHERE NOT EXISTS
(
    SELECT 1
    FROM Orders o
    WHERE o.customerId = c.id
);


-- ============================================================
-- 10. DETAILED EXPLANATION OF NOT EXISTS
-- ============================================================


-- STEP 1: UNDERSTANDING EXISTS
--
-- EXISTS checks whether a subquery returns at least
-- one row.
--
-- Example:
--
-- SELECT c.name
-- FROM Customers c
-- WHERE EXISTS
-- (
--     SELECT 1
--     FROM Orders o
--     WHERE o.customerId = c.id
-- );
--
-- This returns customers who have at least one order.
--
--
-- STEP 2: UNDERSTANDING NOT EXISTS
--
-- NOT EXISTS is the opposite of EXISTS.
--
-- It returns records for which the subquery
-- does not find any matching rows.
--
-- In our problem:
--
-- WHERE NOT EXISTS
-- (
--     SELECT 1
--     FROM Orders o
--     WHERE o.customerId = c.id
-- )
--
-- For each customer:
--
-- 1. Search for matching orders.
-- 2. If at least one order exists, exclude the customer.
-- 3. If no order exists, include the customer.
--
--
-- STEP 3: WHY SELECT 1?
--
-- In EXISTS and NOT EXISTS, the actual selected value
-- is not important.
--
-- SQL only checks whether the subquery returns rows.
--
-- Therefore, SELECT 1 is commonly used.
--
-- SELECT 1 does not mean that we are searching
-- for the order with ID 1.


-- ============================================================
-- 11. ALTERNATIVE SOLUTION USING NOT IN
-- ============================================================


SELECT
    name AS Customers
FROM Customers
WHERE id NOT IN
(
    SELECT customerId
    FROM Orders
);


-- Explanation:
--
-- The inner query returns customer IDs that have orders.
--
-- Example:
--
-- SELECT customerId FROM Orders;
--
-- Result:
--
-- 3
-- 1
--
-- The outer query selects customer IDs that are not
-- present in this list.
--
-- Therefore:
--
-- 2 and 4 qualify.
--
-- Important:
--
-- NOT IN can behave unexpectedly if the subquery
-- returns NULL.
--
-- If the list contains NULL, comparisons may evaluate
-- to UNKNOWN.
--
-- NOT EXISTS is generally safer when NULL values
-- may be present.


-- ============================================================
-- 12. DIFFERENCE BETWEEN EXISTS AND NOT EXISTS
-- ============================================================


-- EXISTS:
--
-- Returns customers who have at least one matching order.
--
-- Example:
--
-- SELECT c.name
-- FROM Customers c
-- WHERE EXISTS
-- (
--     SELECT 1
--     FROM Orders o
--     WHERE o.customerId = c.id
-- );
--
-- Result:
--
-- Joe
-- Sam
--
--
-- NOT EXISTS:
--
-- Returns customers who do not have any matching order.
--
-- Example:
--
-- SELECT c.name
-- FROM Customers c
-- WHERE NOT EXISTS
-- (
--     SELECT 1
--     FROM Orders o
--     WHERE o.customerId = c.id
-- );
--
-- Result:
--
-- Henry
-- Max


-- ============================================================
-- 13. DIFFERENCE BETWEEN LEFT JOIN AND NOT EXISTS
-- ============================================================


-- LEFT JOIN + IS NULL:
--
-- First joins both tables.
-- Then filters rows where no matching order exists.
--
--
-- NOT EXISTS:
--
-- Checks whether a matching order exists.
-- Returns customers for whom no matching order is found.
--
--
-- Both approaches are valid for this problem.
--
-- The database optimizer may transform these queries
-- into similar execution plans.
--
-- Do not assume one is always faster.
-- Check the execution plan and actual workload.


-- ============================================================
-- 14. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: USING INNER JOIN
--
-- SELECT c.name
-- FROM Customers c
-- INNER JOIN Orders o
--     ON c.id = o.customerId;
--
-- Problem:
--
-- INNER JOIN returns customers who HAVE orders.
--
-- We need customers who NEVER placed orders.


-- MISTAKE 2: USING WHERE o.customerId = NULL
--
-- Incorrect:
--
-- WHERE o.customerId = NULL
--
-- Correct:
--
-- WHERE o.customerId IS NULL
--
-- SQL requires IS NULL to check NULL values.


-- MISTAKE 3: USING COUNT(*) WITHOUT GROUPING
--
-- SELECT c.name
-- FROM Customers c
-- LEFT JOIN Orders o
--     ON c.id = o.customerId
-- WHERE COUNT(o.id) = 0;
--
-- Problem:
--
-- COUNT() is an aggregate function.
-- It cannot be used directly in WHERE like this.
--
-- You would need GROUP BY and HAVING for
-- an aggregate-based solution.


-- MISTAKE 4: USING NOT IN WITHOUT CONSIDERING NULL
--
-- NOT IN can produce unexpected results if the subquery
-- contains NULL.
--
-- Consider using NOT EXISTS when nullable values
-- are possible.


-- ============================================================
-- 15. PRACTICE QUESTIONS
-- ============================================================


-- Q1. Find customers who have placed at least one order.

-- Q2. Find customers who have never placed an order
--     using NOT EXISTS.

-- Q3. Solve the problem using LEFT JOIN and IS NULL.

-- Q4. Find customers who have placed more than two orders.

-- Q5. Find customers who have exactly one order.

-- Q6. Explain the difference between EXISTS and NOT EXISTS.

-- Q7. What is an ANTI JOIN?

-- Q8. Why can NOT IN behave unexpectedly when NULL
--     is present in the subquery?

-- Q9. Can the problem be solved using GROUP BY and HAVING?


-- ============================================================
-- 16. KEY TAKEAWAYS
-- ============================================================


-- 1. LEFT JOIN preserves all rows from the left table.
-- 2. IS NULL identifies missing matching records.
-- 3. NOT EXISTS checks that no matching row exists.
-- 4. EXISTS checks that at least one matching row exists.
-- 5. NOT IN can be affected by NULL values.
-- 6. Anti-join logic identifies records without a match.
-- 7. Multiple SQL approaches can solve the same requirement.
-- 8. Execution plans should be checked before making
--    performance assumptions.
--
-- Main learning:
--
-- When a requirement says:
--
-- "Find records from Table A that do not exist in Table B."
--
-- Consider:
--
--    1. LEFT JOIN + IS NULL
--    2. NOT EXISTS
--
-- These are common anti-join patterns.
--
-- ============================================================
```