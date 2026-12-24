
-- ============================================================
-- LeetCode Problem ID : 1757
-- Problem Name        : Recyclable and Low Fat Products
-- Difficulty          : Easy
-- SQL Language        : MySQL
-- Topic               : SELECT, WHERE, AND
--
-- Problem Link:
-- https://leetcode.com/problems/recyclable-and-low-fat-products/
-- ============================================================


/*
============================================================
1. UNDERSTANDING THE PROBLEM
============================================================

Imagine a company that manufactures different products.

The company maintains a table called Products.
For every product, it stores two important details:

1. Is the product low fat?
2. Is the product recyclable?

The company wants to find products that satisfy BOTH
conditions:

- The product must be low fat.
- The product must be recyclable.

Our task is to retrieve the product_id of these products.

In simple words:

Find products that are both low fat AND recyclable.


============================================================
2. UNDERSTANDING THE TABLE
============================================================

Table Name: Products

The table contains the following columns:

product_id  : Unique ID of each product.
low_fats    : Tells us whether the product is low fat.
recyclable  : Tells us whether the product can be recycled.

The values in low_fats and recyclable are:

Y = Yes
N = No


Example data:

product_id | low_fats | recyclable
-----------|----------|-----------
1          | Y        | Y
2          | Y        | N
3          | N        | Y
4          | N        | N
5          | Y        | Y


============================================================
3. WHAT SHOULD WE FIND?
============================================================

Let's check the above records one by one.

Product 1:
Low fat = Y
Recyclable = Y

Both conditions are satisfied.
Include product 1.

Product 2:
Low fat = Y
Recyclable = N

The product is not recyclable.
Do not include product 2.

Product 3:
Low fat = N
Recyclable = Y

The product is not low fat.
Do not include product 3.

Product 4:
Low fat = N
Recyclable = N

Neither condition is satisfied.
Do not include product 4.

Product 5:
Low fat = Y
Recyclable = Y

Both conditions are satisfied.
Include product 5.


Expected result:

product_id
----------
1
5


============================================================
4. SQL SOLUTION
============================================================
*/

SELECT
    product_id
FROM Products
WHERE low_fats = 'Y'
  AND recyclable = 'Y';


/*
============================================================
5. UNDERSTANDING THE SQL QUERY
============================================================

Let's understand each part of the query.

SELECT product_id

We only want to display the product_id column.
We do not need the other columns in the output.

FROM Products

This tells the database where to find the information.
Our data is stored in the Products table.

WHERE low_fats = 'Y'

This condition checks whether a product is low fat.

AND recyclable = 'Y'

This checks whether the product is recyclable.

The AND operator is important here.

It means BOTH conditions must be satisfied.


============================================================
6. WHY DO WE USE AND?
============================================================

Consider these two operators:

AND:
Both conditions must be TRUE.

OR:
At least one condition must be TRUE.

Our requirement says that the product must be
low fat AND recyclable.

Therefore, AND is the correct operator.

If we used OR, products satisfying only one condition
would also appear in the result.


============================================================
7. ALTERNATIVE SQL APPROACH
============================================================

We can also solve this problem using CASE.

SELECT
    product_id
FROM Products
WHERE CASE
          WHEN low_fats = 'Y'
           AND recyclable = 'Y'
          THEN 1
          ELSE 0
      END = 1;

However, the first solution is simpler and easier
to understand.

There is no need to use CASE for this requirement.


============================================================
8. WHAT DID WE LEARN?
============================================================

After solving this problem, we should understand:

1. How to retrieve data using SELECT.
2. How to specify a table using FROM.
3. How to filter records using WHERE.
4. How to apply multiple conditions using AND.
5. How to return only the required columns.

============================================================
9. PRACTICAL TAKEAWAY
============================================================

Whenever a business requirement asks us to find records
satisfying multiple conditions, we should carefully
understand whether all conditions must be satisfied
or whether any one condition is sufficient.

This helps us choose the correct logical operator:

AND or OR.

============================================================
*/
