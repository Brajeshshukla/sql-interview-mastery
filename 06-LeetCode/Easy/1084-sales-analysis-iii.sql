

# LeetCode 1084 – Sales Analysis III
**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1084-sales-analysis-iii.sql`  
---

## 1. Problem Understanding

We are given two tables:

- `Product`: Contains product information.
- `Sales`: Contains sales transactions.

Our task is to find products that were **sold only during the first quarter of 2019**, specifically between:

- 2019-01-01
- 2019-03-31

The product must not have any sales outside this date range.

Return:

- `product_id`
- `product_name`

Important: A product can have multiple sales during the period. That is acceptable. We only need to exclude products with any sale outside the period.

## 2. Table Structure

**Table: Product**

| Column | Data Type | Description |
|---|---|---|
| product_id | INT | Unique product identifier |
| product_name | VARCHAR | Product name |
| unit_price | INT | Product unit price |

**Table: Sales**

| Column | Data Type | Description |
|---|---|---|
| seller_id | INT | Seller identifier |
| product_id | INT | Product identifier |
| buyer_id | INT | Buyer identifier |
| sale_date | DATE | Date of sale |
| quantity | INT | Quantity sold |
| price | INT | Sale price |

## 3. Sample Data

**Product**

| product_id | product_name | unit_price |
|---:|---|---:|
| 1 | S8 | 1000 |
| 2 | G4 | 800 |
| 3 | iPhone | 1400 |
| 4 | Pixel | 1200 |

**Sales**

| seller_id | product_id | buyer_id | sale_date | quantity | price |
|---:|---:|---:|---|---:|---:|
| 1 | 1 | 1 | 2019-01-21 | 2 | 2000 |
| 1 | 2 | 2 | 2019-02-17 | 1 | 800 |
| 2 | 2 | 3 | 2019-03-10 | 2 | 1600 |
| 3 | 3 | 4 | 2019-04-05 | 1 | 1400 |
| 4 | 4 | 5 | 2019-02-20 | 1 | 1200 |
| 4 | 4 | 6 | 2019-04-10 | 1 | 1200 |

## 4. Expected Output

| product_id | product_name |
|---:|---|
| 1 | S8 |
| 2 | G4 |

**Explanation:**

| product_id | Product | Sales dates | Qualifies? |
|---:|---|---|---|
| 1 | S8 | Jan 21 | Yes |
| 2 | G4 | Feb 17, Mar 10 | Yes |
| 3 | iPhone | Apr 5 | No |
| 4 | Pixel | Feb 20, Apr 10 | No |

- S8 was sold during the required period and has no sale outside it.
- G4 was sold twice, both within the required period.
- iPhone was sold after March 31.
- Pixel was sold inside and outside the period, so it must be excluded.

## 5. Understand the Logic Before Writing SQL

We need to apply two conditions:

1. The product must have at least one sale within the required date range.
2. The product must not have any sale outside that date range.

We can use:

- `EXISTS` to check for a sale within the date range.
- `NOT EXISTS` to exclude products with sales outside the date range.

This is a classic SQL problem involving correlated subqueries.

## 6. Recommended SQL Solution – Using EXISTS and NOT EXISTS

```sql id="p7m2vx"
SELECT
    p.product_id,
    p.product_name
FROM Product p
WHERE EXISTS
(
    SELECT 1
    FROM Sales s
    WHERE s.product_id = p.product_id
      AND s.sale_date >= '2019-01-01'
      AND s.sale_date <= '2019-03-31'
)
AND NOT EXISTS
(
    SELECT 1
    FROM Sales s
    WHERE s.product_id = p.product_id
      AND
      (
          s.sale_date < '2019-01-01'
          OR s.sale_date > '2019-03-31'
      )
);
```

## 7. Step-by-Step Explanation

### Step 1: Start with the Product table

```sql id="b8k4qy"
FROM Product p
```

We need to return the product ID and product name, so Product is our main table.

### Step 2: Check whether a sale exists inside the required period

```sql id="m3v8qx"
EXISTS
(
    SELECT 1
    FROM Sales s
    WHERE s.product_id = p.product_id
      AND s.sale_date >= '2019-01-01'
      AND s.sale_date <= '2019-03-31'
)
```

For every product, this checks whether at least one qualifying sales record exists.

For example:

| Product | Sale inside period? |
|---|---|
| S8 | Yes |
| G4 | Yes |
| iPhone | No |
| Pixel | Yes |

### Step 3: Exclude products with sales outside the period

```sql id="q6n9wd"
AND NOT EXISTS
(
    SELECT 1
    FROM Sales s
    WHERE s.product_id = p.product_id
      AND
      (
          s.sale_date < '2019-01-01'
          OR s.sale_date > '2019-03-31'
      )
)
```

This checks whether any sale exists before January 1 or after March 31.

| Product | Sale outside period? | NOT EXISTS result |
|---|---|---|
| S8 | No | TRUE |
| G4 | No | TRUE |
| iPhone | Yes | FALSE |
| Pixel | Yes | FALSE |

### Step 4: Final result

Only S8 and G4 satisfy both conditions.

| product_id | product_name |
|---:|---|
| 1 | S8 |
| 2 | G4 |

## 8. Alternative SQL Solution – Using GROUP BY and HAVING

We can also solve this using conditional aggregation.

```sql id="r4w8kp"
SELECT
    p.product_id,
    p.product_name
FROM Product p
INNER JOIN Sales s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.product_name
HAVING
    SUM(
        CASE
            WHEN s.sale_date >= '2019-01-01'
             AND s.sale_date <= '2019-03-31'
            THEN 1
            ELSE 0
        END
    ) > 0
AND
    SUM(
        CASE
            WHEN s.sale_date < '2019-01-01'
              OR s.sale_date > '2019-03-31'
            THEN 1
            ELSE 0
        END
    ) = 0;
```

**Explanation:**

The first CASE counts sales inside the date range.

The second CASE counts sales outside the date range.

The HAVING clause requires:

- At least one sale inside the period.
- Zero sales outside the period.

## 9. Alternative SQL Solution – Using MIN() and MAX()

We can also use the earliest and latest sale dates for each product.

```sql id="w9n2mx"
SELECT
    p.product_id,
    p.product_name
FROM Product p
INNER JOIN Sales s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.product_name
HAVING
    MIN(s.sale_date) >= '2019-01-01'
    AND MAX(s.sale_date) <= '2019-03-31';
```

**Why does this work?**

If the earliest sale is on or after January 1 and the latest sale is on or before March 31, then every sale falls inside the required period.

The INNER JOIN also ensures that products without sales are excluded.

## 10. Common Mistakes

**Mistake 1: Checking only sales inside the date range**

This includes Pixel, even though it also has a sale outside the period.

**Mistake 2: Using only NOT EXISTS**

That can include products with no sales at all. We also need EXISTS to ensure at least one sale inside the period.

**Mistake 3: Using AND instead of OR for outside dates**

Incorrect:

```sql id="t6q3nv"
sale_date < '2019-01-01'
AND sale_date > '2019-03-31'
```

A single date cannot be both before January 1 and after March 31.

Use OR.

**Mistake 4: Forgetting GROUP BY columns**

When using aggregation, select product columns that are grouped.

**Mistake 5: Using DISTINCT without checking the date condition**

DISTINCT removes duplicate rows, but it does not enforce the requirement that all sales must be within the date range.

## 11. SQL Concepts Learned

1. INNER JOIN
2. EXISTS
3. NOT EXISTS
4. Correlated subqueries
5. GROUP BY
6. HAVING
7. CASE expression
8. Conditional aggregation
9. MIN() and MAX()
10. Date filtering

## 12. Practical Data Engineering Example

In a banking data warehouse, suppose we need to identify financial products that were sold exclusively during a particular quarter.

We need to confirm:

- At least one sale occurred during the quarter.
- No sale occurred before or after the quarter.

The same SQL logic can be applied to quarterly product sales reporting and business performance analysis.

## 13. Practice Questions

1. Find products sold only during January 2019.
2. Find products sold at least once during Q1 2019, regardless of sales in other periods.
3. Find products sold only during Q2 2019.
4. Find products with sales in every month of Q1 2019.
5. Find products whose first and last sales dates both fall in 2019.

## 14. Final Takeaways

- EXISTS checks whether at least one matching record exists.
- NOT EXISTS excludes products with unwanted records.
- Both conditions are necessary to ensure sales occur only inside the period.
- Conditional aggregation provides another way to solve the same problem.
- MIN() and MAX() can simplify date-range validation.

**Recommended solution:** EXISTS + NOT EXISTS.


