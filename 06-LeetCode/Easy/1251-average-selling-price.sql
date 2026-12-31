# LeetCode 1251 – Average Selling Price

**Difficulty:** Easy  
**Topics:** JOIN, GROUP BY, SUM(), CASE, ROUND(), COALESCE()
GitHub Path: 06-LeetCode/Easy/1251-average-selling-price.sql

## 1. Problem Statement

We are given two tables:

- `Prices`: Contains product prices and their validity periods.
- `UnitsSold`: Contains the number of units sold and the date of each sale.

Write a SQL query to find the average selling price for each product.

The average selling price is calculated as:

**Total sales revenue / Total units sold**

Important requirements:

1. Match each sale with the price valid on its purchase date.
2. Calculate the weighted average selling price.
3. Round the result to 2 decimal places.
4. If a product has no sales, return an average price of 0.

Output columns:

- `product_id`
- `average_price`

## 2. Table Structure

### Prices

| Column | Data type | Description |
|---|---|---|
| product_id | int | Product ID |
| start_date | date | Price validity start date |
| end_date | date | Price validity end date |
| price | int | Selling price per unit |

**Primary key:** `(product_id, start_date, end_date)`

### UnitsSold

| Column | Data type | Description |
|---|---|---|
| product_id | int | Product ID |
| purchase_date | date | Date of purchase |
| units | int | Number of units sold |

## 3. Sample Data

### Prices

| product_id | start_date | end_date | price |
|---:|---|---|---:|
| 1 | 2019-02-17 | 2019-02-28 | 5 |
| 1 | 2019-03-01 | 2019-03-22 | 20 |
| 2 | 2019-02-01 | 2019-02-20 | 15 |
| 2 | 2019-02-21 | 2019-03-31 | 30 |

### UnitsSold

| product_id | purchase_date | units |
|---:|---|---:|
| 1 | 2019-02-25 | 100 |
| 1 | 2019-03-01 | 15 |
| 2 | 2019-02-10 | 200 |
| 2 | 2019-03-22 | 30 |

## 4. Expected Output

| product_id | average_price |
|---:|---:|
| 1 | 6.96 |
| 2 | 16.96 |

## 5. Recommended SQL Solution

```sql
SELECT
    p.product_id,
    COALESCE(
        ROUND(
            SUM(p.price * u.units) / SUM(u.units),
            2
        ),
        0
    ) AS average_price
FROM Prices p
LEFT JOIN UnitsSold u
    ON p.product_id = u.product_id
   AND u.purchase_date BETWEEN p.start_date AND p.end_date
GROUP BY p.product_id;
```

## 6. Step-by-Step Explanation

### Step 1: Understand the price matching condition

A sale must be matched with the price that was valid on its purchase date.

```sql
ON p.product_id = u.product_id
AND u.purchase_date BETWEEN p.start_date AND p.end_date
```

For example:

Product 1:

- Sale on 2019-02-25: Price = 5
- Sale on 2019-03-01: Price = 20

### Step 2: Calculate sales revenue

```sql
SELECT
    p.product_id,
    p.price,
    u.units,
    p.price * u.units AS sales_revenue
FROM Prices p
JOIN UnitsSold u
    ON p.product_id = u.product_id
   AND u.purchase_date BETWEEN p.start_date AND p.end_date;
```

Intermediate results:

| product_id | price | units | sales_revenue |
|---:|---:|---:|---:|
| 1 | 5 | 100 | 500 |
| 1 | 20 | 15 | 300 |
| 2 | 15 | 200 | 3000 |
| 2 | 30 | 30 | 900 |

### Step 3: Calculate weighted average price

For Product 1:

- Total revenue = 500 + 300 = 800
- Total units = 100 + 15 = 115

Average price = 800 / 115 = 6.96

For Product 2:

- Total revenue = 3000 + 900 = 3900
- Total units = 200 + 30 = 230

Average price = 3900 / 230 = 16.96

### Step 4: Group by product

```sql
GROUP BY p.product_id
```

This calculates one average selling price per product.

### Step 5: Handle products without sales

`COALESCE(..., 0)` returns 0 if the average calculation is NULL.

## 7. Alternative SQL Solution Using CTE

```sql
WITH product_sales AS
(
    SELECT
        p.product_id,
        SUM(p.price * u.units) AS total_revenue,
        SUM(u.units) AS total_units
    FROM Prices p
    JOIN UnitsSold u
        ON p.product_id = u.product_id
       AND u.purchase_date BETWEEN p.start_date AND p.end_date
    GROUP BY p.product_id
)
SELECT
    p.product_id,
    COALESCE(
        ROUND(s.total_revenue / s.total_units, 2),
        0
    ) AS average_price
FROM
(
    SELECT DISTINCT product_id
    FROM Prices
) p
LEFT JOIN product_sales s
    ON p.product_id = s.product_id;
```

## 8. Important SQL Concepts

| Concept | Purpose |
|---|---|
| JOIN | Matches sales with applicable prices |
| BETWEEN | Checks price validity dates |
| SUM() | Calculates total revenue and units |
| GROUP BY | Aggregates by product |
| ROUND() | Rounds the average to 2 decimals |
| COALESCE() | Returns zero for products without sales |
| CTE | Separates sales aggregation from final output |

## 9. Common Mistakes

1. Calculating the simple average of prices instead of the weighted average.
2. Ignoring the price validity dates.
3. Joining only on product_id.
4. Dividing total revenue by the number of sales records instead of total units.
5. Forgetting to handle products without sales.
6. Using INNER JOIN when all products must be retained.

## 10. Practice Questions

1. Find total units sold for each product.
2. Find total revenue for each product.
3. Find the product with the highest average selling price.
4. Find products with no sales.
5. Calculate average selling price by month and product.

## 11. Key Takeaway

This problem teaches an important SQL pattern:

**Date-range JOIN → Weighted aggregation → GROUP BY → ROUND → NULL handling**

This pattern is particularly useful in banking transaction analysis, product pricing, sales reporting and data warehouse analytics.