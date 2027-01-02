```sql
/*
=========================================================
LeetCode Problem : 1327
Problem Name     : List the Products Ordered in a Period
Difficulty       : Easy
Topics           : INNER JOIN, GROUP BY, HAVING,
                   SUM(), Date Filtering
Database         : MySQL

GitHub Path:
06-LeetCode/Easy/1327-list-the-products-ordered-in-a-period.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given two tables:

1. Products
2. Orders

The Products table contains product information,
including the product name.

The Orders table contains information about products
ordered by customers, including the order date
and quantity.

Write a SQL query to find the names of products
that have at least 100 units ordered during February 2020.

Requirements:

1. Calculate the total quantity ordered for each product.
2. Consider only orders placed during February 2020.
3. Include products whose total ordered quantity
   is greater than or equal to 100.
4. Return product_name and unit.
5. The result can be returned in any order.


2. TABLE STRUCTURE
---------------------------------------------------------

Table Name: Products

Column          Data Type       Description
---------------------------------------------------------
product_id      INT             Unique product ID
product_name    VARCHAR         Name of the product
product_category VARCHAR        Category of the product

Primary Key: product_id


Table Name: Orders

Column          Data Type       Description
---------------------------------------------------------
product_id      INT             Product ID
order_date      DATE            Date of the order
unit            INT             Number of units ordered

There can be multiple orders for the same product
on different dates.


3. SAMPLE DATA
---------------------------------------------------------

Products:

product_id | product_name | product_category
---------------------------------------------
1          | Leetcode     | Book
2          | Jewels       | Book
3          | HP           | Laptop
4          | Lenovo       | Laptop
5          | Leetcode Kit | T-shirt


Orders:

product_id | order_date | unit
--------------------------------
1          | 2020-02-05 | 60
1          | 2020-02-10 | 70
2          | 2020-01-18 | 30
2          | 2020-02-11 | 80
3          | 2020-02-17 | 2
3          | 2020-02-24 | 3
4          | 2020-03-01 | 20
4          | 2020-03-04 | 30
5          | 2020-02-25 | 50
5          | 2020-02-27 | 50


4. EXPECTED OUTPUT
---------------------------------------------------------

product_name | unit
--------------------
Leetcode     | 130
Leetcode Kit | 100


Explanation:

Leetcode:
60 + 70 = 130 units during February 2020.

Leetcode Kit:
50 + 50 = 100 units during February 2020.

Jewels:
80 units during February 2020.
January order is excluded.

HP:
2 + 3 = 5 units.

Lenovo:
Orders are in March 2020 and are excluded.


5. RECOMMENDED SQL SOLUTION USING INNER JOIN
---------------------------------------------------------

SELECT
    p.product_name,

    SUM(o.unit) AS unit

FROM Products p

INNER JOIN Orders o
    ON p.product_id = o.product_id

WHERE o.order_date >= '2020-02-01'
  AND o.order_date <  '2020-03-01'

GROUP BY
    p.product_id,
    p.product_name

HAVING SUM(o.unit) >= 100;


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: UNDERSTAND THE REQUIREMENT

We need to find products whose total ordered
quantity is at least 100 during February 2020.

We must consider only February orders.

For example:

Product: Leetcode

Order 1 = 60
Order 2 = 70

Total = 130

Since 130 is greater than or equal to 100,
Leetcode qualifies.

---------------------------------------------------------

STEP 2: FILTER ORDERS FOR FEBRUARY 2020

SQL:

SELECT
    product_id,
    order_date,
    unit
FROM Orders
WHERE order_date >= '2020-02-01'
  AND order_date < '2020-03-01';

Explanation:

The first condition includes February 1.

The second condition excludes March 1 and later dates.

This is a half-open date range and safely handles
date values that may include time components.

---------------------------------------------------------

STEP 3: JOIN PRODUCTS AND ORDERS

We need product names from Products and quantities
from Orders.

SQL:

SELECT
    p.product_name,
    o.unit,
    o.order_date
FROM Products p
INNER JOIN Orders o
    ON p.product_id = o.product_id;

Explanation:

The JOIN connects both tables using product_id.

Now we can retrieve product names along with
their order quantities.

---------------------------------------------------------

STEP 4: GROUP BY PRODUCT

We need total ordered quantity for each product.

SQL:

SELECT
    p.product_name,
    SUM(o.unit) AS total_units
FROM Products p
INNER JOIN Orders o
    ON p.product_id = o.product_id
WHERE o.order_date >= '2020-02-01'
  AND o.order_date < '2020-03-01'
GROUP BY
    p.product_id,
    p.product_name;

Explanation:

GROUP BY combines all February orders belonging
to the same product.

SUM(o.unit) calculates the total ordered quantity.

Intermediate result:

product_name | total_units
--------------------------
Leetcode     | 130
Jewels       | 80
HP           | 5
Leetcode Kit | 100

---------------------------------------------------------

STEP 5: FILTER PRODUCTS USING HAVING

We need products with at least 100 units ordered.

SQL:

HAVING SUM(o.unit) >= 100

Explanation:

WHERE filters individual order records before
aggregation.

HAVING filters grouped results after aggregation.

Only Leetcode and Leetcode Kit qualify.

---------------------------------------------------------

STEP 6: RETURN THE FINAL RESULT

The final query returns:

product_name | unit
--------------------
Leetcode     | 130
Leetcode Kit | 100


7. ALTERNATIVE SQL SOLUTION USING CTE
---------------------------------------------------------

WITH monthly_orders AS
(
    SELECT
        product_id,
        SUM(unit) AS total_units
    FROM Orders
    WHERE order_date >= '2020-02-01'
      AND order_date < '2020-03-01'
    GROUP BY product_id
)

SELECT
    p.product_name,
    m.total_units AS unit
FROM Products p
INNER JOIN monthly_orders m
    ON p.product_id = m.product_id
WHERE m.total_units >= 100;


Explanation:

Step 1:
The CTE calculates total ordered units per product
during February 2020.

Step 2:
The main query joins the aggregated results
with Products to retrieve product names.

Step 3:
The WHERE condition returns only products
with at least 100 ordered units.


8. ALTERNATIVE SQL SOLUTION USING SUBQUERY
---------------------------------------------------------

SELECT
    p.product_name,
    o.total_units AS unit
FROM Products p

INNER JOIN
(
    SELECT
        product_id,
        SUM(unit) AS total_units
    FROM Orders
    WHERE order_date >= '2020-02-01'
      AND order_date < '2020-03-01'
    GROUP BY product_id
) o
    ON p.product_id = o.product_id

WHERE o.total_units >= 100;


Explanation:

The inline subquery first calculates the total
February quantity for every product.

The outer query joins that result with Products
and filters products having at least 100 units.


9. IMPORTANT SQL CONCEPTS
---------------------------------------------------------

Concept             Purpose
---------------------------------------------------------
INNER JOIN          Connects Products and Orders
GROUP BY            Groups orders by product
SUM()               Calculates total ordered quantity
WHERE               Filters February order records
HAVING              Filters aggregated product totals
CTE                 Stores intermediate aggregated data
Subquery            Calculates totals before joining
Date Range          Filters orders by month


10. COMMON MISTAKES
---------------------------------------------------------

1. Forgetting to filter orders for February 2020.

2. Using WHERE SUM(unit) >= 100 instead of HAVING.

3. Counting order records instead of summing unit values.

4. Joining Products and Orders using an incorrect column.

5. Including January or March orders.

6. Forgetting to group orders by product.

7. Using INNER JOIN incorrectly and returning products
   without qualifying orders.

8. Grouping only by product_name when different
   products could share the same name.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Find products having at least 50 units ordered
   during January 2020.

2. Find the product with the highest total quantity
   ordered during February 2020.

3. Calculate total ordered units for every product
   during each month.

4. Find products that were never ordered during
   February 2020.

5. Find products having more than 100 units ordered
   across all months.

6. Find monthly sales quantities using GROUP BY
   and DATE_FORMAT().


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important SQL aggregation pattern:

JOIN
    |
FILTER DATE RANGE
    |
GROUP BY PRODUCT
    |
SUM QUANTITY
    |
HAVING CONDITION
    |
FINAL RESULT

This pattern is widely used in enterprise data
warehousing, banking transaction reporting,
sales analytics and monthly business dashboards.


