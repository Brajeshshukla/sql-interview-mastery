```sql
-- ============================================================
-- LeetCode Problem ID : 181
-- Problem Name        : Employees Earning More Than Their Managers
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topics              : SELF JOIN, JOIN, WHERE, Table Aliases
-- Problem Link        : https://leetcode.com/problems/employees-earning-more-than-their-managers/
-- ============================================================


-- 1. PROBLEM DESCRIPTION
--
-- We have a table named Employee.
--
-- Each employee record contains:
--
--    id         : Employee ID
--    name       : Employee name
--    salary     : Employee salary
--    managerId  : ID of the employee's manager
--
-- We need to find employees who earn MORE than
-- their respective managers.
--
-- Return the employee names.
--
-- Important:
--
-- We must compare:
--
--    Employee salary
--    Manager salary
--
-- If employee salary > manager salary,
-- return the employee's name.
--
-- The manager is also stored in the same Employee table.
--
-- Therefore, we need a SELF JOIN.


-- ============================================================
-- 2. TABLE STRUCTURE
-- ============================================================

-- Table Name: Employee
--
-- Column       Data Type
-- -------------------------
-- id           INT (Primary Key)
-- name         VARCHAR
-- salary       INT
-- managerId    INT (Foreign Key)
--
--
-- Understanding managerId:
--
-- managerId stores the ID of the employee's manager.
--
-- For example:
--
-- id | name  | salary | managerId
-- --------------------------------
-- 1  | Joe   | 70000  | 3
--
-- This means:
--
-- Employee Joe has ID 1.
-- Joe earns 70000.
-- Joe's manager has ID 3.
--
-- We can find the manager's name and salary
-- by looking up ID 3 in the same Employee table.


-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================

-- id | name  | salary | managerId
-- --------------------------------
-- 1  | Joe   | 70000  | 3
-- 2  | Henry | 80000  | 4
-- 3  | Sam   | 60000  | NULL
-- 4  | Max   | 90000  | NULL
--
--
-- Let's understand the hierarchy:
--
-- Employee | Employee Salary | Manager | Manager Salary
-- ------------------------------------------------------
-- Joe      | 70000           | Sam     | 60000
-- Henry    | 80000           | Max     | 90000
-- Sam      | 60000           | NULL    | NULL
-- Max      | 90000           | NULL    | NULL
--
--
-- Compare salaries:
--
-- Joe:
-- 70000 > 60000 = TRUE
--
-- Henry:
-- 80000 > 90000 = FALSE
--
-- Sam:
-- No manager.
--
-- Max:
-- No manager.
--
-- Therefore, only Joe qualifies.


-- ============================================================
-- 4. EXPECTED OUTPUT
-- ============================================================

-- Employee
-- --------
-- Joe


-- ============================================================
-- 5. UNDERSTANDING THE REQUIREMENT
-- ============================================================

-- We need to compare the salary of each employee
-- with the salary of their manager.
--
-- Both employee and manager records are stored
-- in the same table.
--
-- Therefore, we need two references to Employee:
--
-- Employee e
-- Employee m
--
-- e represents the employee.
-- m represents the manager.
--
-- We match:
--
-- e.managerId = m.id
--
-- This finds the manager's record for each employee.
--
-- After joining, we compare:
--
-- e.salary > m.salary


-- ============================================================
-- 6. SQL SOLUTION USING SELF JOIN
-- ============================================================

SELECT
    e.name AS Employee
FROM Employee e
JOIN Employee m
    ON e.managerId = m.id
WHERE e.salary > m.salary;


-- ============================================================
-- 7. DETAILED SQL EXPLANATION
-- ============================================================


-- STEP 1: UNDERSTANDING SELF JOIN
--
-- SELF JOIN means joining a table with itself.
--
-- We use the Employee table twice.
--
-- Why?
--
-- Because employee details and manager details
-- are stored in the same table.
--
-- We need to compare information from two different
-- records in that same table.
--
-- Therefore, we use:
--
-- Employee e
-- Employee m
--
-- Both refer to the same physical table.


-- STEP 2: UNDERSTANDING TABLE ALIASES
--
-- e is the alias for the employee record.
--
-- m is the alias for the manager record.
--
-- Instead of writing:
--
-- Employee.salary
--
-- we can write:
--
-- e.salary
--
-- Similarly:
--
-- m.salary
--
-- refers to the manager's salary.
--
-- Aliases make self-join queries easier to understand.


-- STEP 3: FROM Employee e
--
-- The first Employee reference represents employees.
--
-- We call this alias e.
--
-- Example:
--
-- e.id
-- e.name
-- e.salary
-- e.managerId
--
-- These columns refer to the employee record.


-- STEP 4: JOIN Employee m
--
-- We join the same Employee table again.
--
-- This second reference represents managers.
--
-- We call this alias m.
--
-- Example:
--
-- m.id
-- m.name
-- m.salary
--
-- These columns refer to the manager record.


-- STEP 5: UNDERSTANDING THE ON CONDITION
--
-- ON e.managerId = m.id
--
-- This is the most important part of the query.
--
-- e.managerId contains the ID of the employee's manager.
--
-- m.id contains the ID of the manager record.
--
-- When these values match, we get the manager's
-- complete employee record.
--
-- Example:
--
-- Employee:
--
-- id | name | salary | managerId
-- --------------------------------
-- 1  | Joe  | 70000  | 3
--
-- Manager:
--
-- id | name | salary
-- -------------------
-- 3  | Sam  | 60000
--
-- Matching condition:
--
-- e.managerId = m.id
--
-- 3 = 3
--
-- Therefore, Joe is matched with Sam.


-- STEP 6: UNDERSTANDING THE JOIN RESULT
--
-- After applying the join condition:
--
-- e.name | e.salary | m.name | m.salary
-- -------------------------------------
-- Joe    | 70000    | Sam    | 60000
-- Henry  | 80000    | Max    | 90000
--
--
-- Notice:
--
-- Sam and Max are not included because their
-- managerId is NULL.
--
-- INNER JOIN only returns matching employee-manager
-- records.


-- STEP 7: UNDERSTANDING WHERE CONDITION
--
-- WHERE e.salary > m.salary
--
-- We compare employee salary with manager salary.
--
-- Example:
--
-- Employee | Employee Salary | Manager Salary | Result
-- -----------------------------------------------------
-- Joe      | 70000           | 60000          | TRUE
-- Henry    | 80000           | 90000          | FALSE
--
-- Joe qualifies because:
--
-- 70000 > 60000
--
-- Henry does not qualify because:
--
-- 80000 > 90000 is FALSE.
--
-- Only Joe is returned.


-- STEP 8: UNDERSTANDING SELECT
--
-- SELECT e.name AS Employee
--
-- The problem asks us to return employee names only.
--
-- Therefore, we select e.name.
--
-- AS Employee gives the output column the name Employee.
--
-- This is the required output column name.


-- ============================================================
-- 8. WHY DO WE USE INNER JOIN?
-- ============================================================

-- Our query uses:
--
-- JOIN Employee m
--
-- In MySQL, JOIN means INNER JOIN.
--
-- We only need employees who have a matching manager.
--
-- Employees without a manager cannot satisfy
-- the salary comparison.
--
-- Therefore, INNER JOIN is appropriate.


-- Equivalent query:

SELECT
    e.name AS Employee
FROM Employee e
INNER JOIN Employee m
    ON e.managerId = m.id
WHERE e.salary > m.salary;


-- Both queries produce the same result.


-- ============================================================
-- 9. WHAT IF WE USE LEFT JOIN?
-- ============================================================

SELECT
    e.name AS Employee
FROM Employee e
LEFT JOIN Employee m
    ON e.managerId = m.id
WHERE e.salary > m.salary;


-- The LEFT JOIN initially preserves employees without
-- managers as well.
--
-- However, for those employees:
--
-- m.salary = NULL
--
-- The condition:
--
-- e.salary > NULL
--
-- evaluates to UNKNOWN, not TRUE.
--
-- WHERE removes those rows.
--
-- Therefore, this particular query produces the same
-- result as INNER JOIN.
--
-- INNER JOIN expresses the requirement more directly.


-- ============================================================
-- 10. UNDERSTANDING NULL IN managerId
-- ============================================================

-- NULL means the employee does not have a manager ID.
--
-- Example:
--
-- id | name | salary | managerId
-- --------------------------------
-- 3  | Sam  | 60000  | NULL
--
-- Sam has no manager.
--
-- Important:
--
-- We do not need to write:
--
-- managerId = NULL
--
-- To check NULL, SQL uses:
--
-- managerId IS NULL
--
-- Example:
--
-- SELECT name
-- FROM Employee
-- WHERE managerId IS NULL;
--
-- This returns employees who do not have managers.


-- ============================================================
-- 11. COMMON MISTAKES
-- ============================================================


-- MISTAKE 1: JOINING USING WRONG COLUMNS
--
-- Incorrect:
--
-- ON e.id = m.managerId
--
-- This reverses the intended relationship.
--
-- Correct:
--
-- ON e.managerId = m.id


-- MISTAKE 2: COMPARING WRONG SALARIES
--
-- Incorrect:
--
-- WHERE e.salary < m.salary
--
-- This finds employees earning LESS than their managers.
--
-- Correct:
--
-- WHERE e.salary > m.salary


-- MISTAKE 3: USING ONLY ONE TABLE REFERENCE
--
-- SELECT name
-- FROM Employee
-- WHERE salary > managerId;
--
-- Problem:
--
-- managerId contains an employee ID, not a salary.
--
-- We need another reference to Employee
-- to retrieve the manager's salary.


-- MISTAKE 4: FORGETTING TABLE ALIASES
--
-- When a table is joined with itself,
-- aliases are important to identify which record
-- represents the employee and which represents the manager.


-- ============================================================
-- 12. PRACTICE QUESTIONS
-- ============================================================

-- Q1. Find employees earning less than their managers.

-- Q2. Display employee name and manager name
--     using SELF JOIN.

-- Q3. Display employee name, employee salary,
--     manager name and manager salary.

-- Q4. Find employees earning exactly the same salary
--     as their managers.

-- Q5. Find employees who do not have a manager.

-- Q6. Find managers who manage more than one employee.

-- Q7. What is the difference between INNER JOIN
--     and LEFT JOIN in this example?

-- Q8. Explain why we use:
--
--     e.managerId = m.id
--
--     instead of:
--
--     e.id = m.managerId


-- ============================================================
-- 13. KEY TAKEAWAYS
-- ============================================================

-- 1. SELF JOIN joins a table with itself.
-- 2. Table aliases distinguish employee and manager records.
-- 3. managerId stores the manager's employee ID.
-- 4. e.managerId = m.id identifies the manager.
-- 5. e.salary > m.salary compares their salaries.
-- 6. INNER JOIN returns matching employee-manager records.
-- 7. NULL managerId means no manager is assigned.
--
-- Main learning:
--
-- Whenever two related entities are stored in the
-- same table, consider SELF JOIN.
--
-- Employee-manager hierarchy is a common example.
--
-- ============================================================
```