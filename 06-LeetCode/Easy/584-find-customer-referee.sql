
-- ============================================================
-- LeetCode Problem ID : 584
-- Problem Name        : Find Customer Referee
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topic               : WHERE, NULL, Comparison Operators
--
-- Problem Link:
-- https://leetcode.com/problems/find-customer-referee/
-- ============================================================


/*
============================================================
1. UNDERSTANDING THE PROBLEM
============================================================

Imagine a company that maintains customer information.

Some customers are referred to the company by other
customers.

For example:

Customer 1 was referred by Customer 2.
Customer 2 was not referred by anyone.
Customer 3 was referred by Customer 1.

The company wants to identify customers who were NOT
referred by the customer whose ID is 2.

Our task is to retrieve the names of these customers.


============================================================
2. UNDERSTANDING THE TABLE
============================================================

Table Name: Customer

The table contains the following columns:

id          : Unique ID of each customer.
name        : Name of the customer.
referee_id  : ID of the customer who referred them.

Important:

referee_id can contain NULL.

NULL means that the customer was not referred by anyone.


Example data:

id | name  | referee_id
---|-------|-----------
1  | Will  | NULL
2  | Jane  | NULL
3  | Alex  | 2
4  | Bill  | NULL
5  | Zack  | 1
6  | Mark  | 2


============================================================
3. WHAT SHOULD WE FIND?
============================================================

The requirement is:

Find customers who were NOT referred by customer ID 2.

Let's check the records.

Customer 1:
referee_id = NULL
Not referred by customer 2.
Include Will.

Customer 2:
referee_id = NULL
Not referred by customer 2.
Include Jane.

Customer 3:
referee_id = 2
Referred by customer 2.
Exclude Alex.

Customer 4:
referee_id = NULL
Not referred by customer 2.
Include Bill.

Customer 5:
referee_id = 1
Referred by customer 1.
Include Zack.

Customer 6:
referee_id = 2
Referred by customer 2.
Exclude Mark.


Expected result:

name
-----
Will
Jane
Bill
Zack


============================================================
4. SQL SOLUTION
============================================================
*/

SELECT
    name
FROM Customer
WHERE referee_id <> 2
   OR referee_id IS NULL;


/*
============================================================
5. UNDERSTANDING THE SQL QUERY
============================================================

SELECT name

We only need the customer names in the output.

FROM Customer

The customer information is stored in the Customer table.

WHERE referee_id <> 2

This condition selects customers whose referee_id
is not equal to 2.

OR referee_id IS NULL

This condition includes customers who were not
referred by anyone.

Both conditions are needed to satisfy the requirement.


============================================================
6. IMPORTANT SQL CONCEPT: NULL
============================================================

NULL represents a missing or unknown value.

We should never compare NULL using = or <>.

Incorrect:

referee_id = NULL
referee_id <> NULL

Correct:

referee_id IS NULL
referee_id IS NOT NULL

Why is this important?

In SQL, comparing a value with NULL using = or <>
does not return TRUE or FALSE.

It returns UNKNOWN.

Therefore, IS NULL and IS NOT NULL should be used
to check NULL values.


============================================================
7. WHY NOT USE ONLY <> 2?
============================================================

Consider this query:

SELECT name
FROM Customer
WHERE referee_id <> 2;

This query will exclude customers whose referee_id
is NULL.

Why?

Because NULL <> 2 evaluates to UNKNOWN.

The WHERE clause returns only rows for which the
condition evaluates to TRUE.

Therefore, we must explicitly include:

OR referee_id IS NULL


============================================================
8. ALTERNATIVE APPROACH
============================================================

We can also write the solution using NOT:

SELECT
    name
FROM Customer
WHERE NOT (referee_id = 2);

However, this does not include NULL referee_id values.

Therefore, it does not satisfy the complete requirement.

The original solution is the correct approach.


============================================================
9. WHAT DID WE LEARN?
============================================================

1. How to filter records using WHERE.
2. How to use the not-equal operator <>.
3. How to identify NULL values.
4. Why NULL comparisons behave differently.
5. How to combine conditions using OR.
6. Why NULL handling is important in SQL.


============================================================
10. PRACTICAL TAKEAWAY
============================================================

When filtering records using a NOT EQUAL condition,
always consider whether the column can contain NULL.

A condition such as:

column_name <> some_value

does not automatically include NULL records.

Understanding this behaviour helps avoid missing
records in real-world database queries.

============================================================
*/
