# LeetCode 1164 – Product Price at a Given Date

**Difficulty:** Medium  
**Topics:** GROUP BY, MAX(), LEFT JOIN, Subqueries, CASE, COALESCE
GitHub Path: 06-LeetCode/Medium/1164-product-price-at-a-given-date.sql

## 1. Problem Statement

We have a table named `Products` that stores product prices and their change dates.

Write a SQL query to find the price of every product on **2019-08-16**.

Important requirements:

1. If a product has a price change on or before 2019-08-16, return the latest price change on or before that date.
2. If a product has no price change on or before 2019-08-16, its price should be 10.
3. Return every product, including products that have no qualifying price change.

The output columns should be:

- `product_id`
- `price`

## 2. Table Structure

### Products

| Column | Data type | Description |
|---|---|---|
| product_id | int | Product identifier |
| new_price | int | Updated product price |
| change_date | date | Date of price change |

**Primary key:** `(product_id, change_date)`

## 3. Sample Data

### Products

| product_id | new_price | change_date |
|---:|---:|---|
| 1 | 20 | 2019-08-14 |
| 2 | 50 | 2019-08-14 |
| 1 | 30 | 2019-08-15 |
| 1 | 35 | 2019-08-16 |
| 2 | 65 | 2019-08-17 |
| 3 | 20 | 2019-08-18 |

## 4. Expected Output

| product_id | price |
|---:|---:|
| 1 | 35 |
| 2 | 50 |
| 3 | 10 |

## 5. Recommended SQL Solution

```sql
SELECT
    p.product_id,
    COALESCE(latest.new_price, 10) AS price
FROM
(
    SELECT DISTINCT product_id
    FROM Products
) p
LEFT JOIN Products latest
    ON p.product_id = latest.product_id
   AND latest.change_date =
   (
       SELECT MAX(p2.change_date)
       FROM Products p2
       WHERE p2.product_id = p.product_id
         AND p2.change_date <= '2019-08-16'
   );
```

## 6. Step-by-Step Explanation

### Step 1: Identify all products

```sql
SELECT DISTINCT product_id
FROM Products;
```

Result:

| product_id |
|---:|
| 1 |
| 2 |
| 3 |

We need all products, even those without a price change before the target date.

### Step 2: Find the latest change date for each product

```sql
SELECT
    product_id,
    MAX(change_date) AS latest_change_date
FROM Products
WHERE change_date <= '2019-08-16'
GROUP BY product_id;
```

Result:

| product_id | latest_change_date |
|---:|---|
| 1 | 2019-08-16 |
| 2 | 2019-08-14 |

Product 3 is missing because its first price change happened after the target date.

### Step 3: Retrieve the price for the latest date

```sql
SELECT
    product_id,
    new_price
FROM Products
WHERE (product_id, change_date) IN
(
    SELECT
        product_id,
        MAX(change_date)
    FROM Products
    WHERE change_date <= '2019-08-16'
    GROUP BY product_id
);
```

Result:

| product_id | new_price |
|---:|---:|
| 1 | 35 |
| 2 | 50 |

### Step 4: Include products without qualifying changes

Use `LEFT JOIN` to retain all product IDs.

### Step 5: Apply the default price

```sql
COALESCE(latest.new_price, 10)
```

If no matching price exists, return 10.

## 7. Alternative SQL Solution Using UNION

This is another common LeetCode approach.

```sql
SELECT
    product_id,
    new_price AS price
FROM Products
WHERE (product_id, change_date) IN
(
    SELECT
        product_id,
        MAX(change_date)
    FROM Products
    WHERE change_date <= '2019-08-16'
    GROUP BY product_id
)

UNION

SELECT
    product_id,
    10 AS price
FROM Products
WHERE product_id NOT IN
(
    SELECT product_id
    FROM Products
    WHERE change_date <= '2019-08-16'
);
```

The first query retrieves the latest qualifying prices. The second supplies the default price for products with no qualifying change.

## 8. Alternative SQL Solution Using Window Functions

```sql
WITH ranked_prices AS
(
    SELECT
        product_id,
        new_price,
        ROW_NUMBER() OVER
        (
            PARTITION BY product_id
            ORDER BY change_date DESC
        ) AS rn
    FROM Products
    WHERE change_date <= '2019-08-16'
),
all_products AS
(
    SELECT DISTINCT product_id
    FROM Products
)
SELECT
    p.product_id,
    COALESCE(r.new_price, 10) AS price
FROM all_products p
LEFT JOIN ranked_prices r
    ON p.product_id = r.product_id
   AND r.rn = 1;
```

The `ROW_NUMBER()` function ranks price changes from newest to oldest for each product.

## 9. Important SQL Concepts

| Concept | Purpose |
|---|---|
| MAX() | Finds the latest qualifying change date |
| GROUP BY | Processes each product separately |
| LEFT JOIN | Retains every product |
| COALESCE() | Supplies the default price of 10 |
| ROW_NUMBER() | Ranks price changes |
| UNION | Combines qualifying prices and default prices |

## 10. Common Mistakes

1. Selecting the maximum price instead of the price on the latest change date.
2. Forgetting the condition `change_date <= '2019-08-16'`.
3. Using INNER JOIN and losing products without qualifying changes.
4. Returning 10 only when a product has no records at all, rather than no records on or before the target date.
5. Using `MAX(new_price)` instead of finding the price associated with `MAX(change_date)`.

## 11. Practice Questions

1. Find the latest price change for each product without filtering by date.
2. Find products whose price changed more than once.
3. Find products whose latest qualifying price is greater than 50.
4. Find the number of price changes per product.
5. Find products that never had a price change before 2019-08-16.

## 12. Key Takeaway

This problem teaches an important SQL pattern:

**Find latest date → Retrieve corresponding record → Preserve all products → Apply default value**

This pattern is useful in banking, financial instruments, historical pricing, slowly changing dimensions and data warehouse reporting.