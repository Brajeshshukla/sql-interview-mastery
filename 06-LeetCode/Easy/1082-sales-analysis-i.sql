

# LeetCode 1082 – Sales Analysis I

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1082-sales-analysis-i.sql`  
---

## 1. Problem Understanding

We are given a table named `Product`.

It contains product details, including:

- Product ID
- Product name
- Unit price

Our task is to find the **seller who has the highest total sales price**.

If multiple sellers have the same highest total sales price, return all of them.

The output should contain:

- `seller_id`

## 2. Table Structure

**Table: Product**

| Column | Data Type | Description |
|---|---|---|
| product_id | INT | Unique product identifier |
| seller_id | INT | Seller identifier |
| buyer_id | INT | Buyer identifier |
| sale_date | DATE | Date of sale |
| quantity | INT | Quantity sold |
| price | INT | Price per unit |

`product_id` is the primary key.

## 3. Sample Data

| product_id | seller_id | buyer_id | sale_date | quantity | price |
|---:|---:|---:|---|---:|---:|
| 1 | 1 | 1 | 2019-01-01 | 10 | 2000 |
| 2 | 2 | 2 | 2019-02-01 | 5 | 3000 |
| 3 | 1 | 3 | 2019-03-01 | 8 | 2500 |
| 4 | 3 | 1 | 2019-04-01 | 4 | 1000 |
| 5 | 2 | 4 | 2019-05-01 | 6 | 4000 |

## 4. Expected Output

| seller_id |
|---:|
| 1 |

**Explanation:**

Calculate total sales value for each seller using:

`quantity × price`

| seller_id | Sales calculation | Total sales value |
|---:|---|---:|
| 1 | (10 × 2000) + (8 × 2500) | 40000 |
| 2 | (5 × 3000) + (6 × 4000) | 39000 |
| 3 | (4 × 1000) | 4000 |

Seller 1 has the highest total sales value: 40000.

Therefore, the output is seller 1.

## 5. Understand the Logic Before Writing SQL

We need to calculate the total sales value for each seller.

The process is:

1. Calculate the sales value of each record using `quantity * price`.
2. Group records by `seller_id`.
3. Use `SUM()` to calculate each seller's total sales value.
4. Find the maximum total sales value.
5. Return all sellers matching that maximum.

We will use `GROUP BY`, `SUM()`, and `MAX()`.

## 6. Recommended SQL Solution

```sql id="p8v2md"
SELECT
    seller_id
FROM Product
GROUP BY seller_id
HAVING SUM(quantity * price) =
(
    SELECT
        MAX(total_sales)
    FROM
    (
        SELECT
            SUM(quantity * price) AS total_sales
        FROM Product
        GROUP BY seller_id
    ) seller_sales
);
```

## 7. Step-by-Step Explanation

### Step 1: Calculate sales value for each record

```sql id="m5q9wx"
quantity * price
```

For example:

| product_id | seller_id | quantity | price | Sales value |
|---:|---:|---:|---:|---:|
| 1 | 1 | 10 | 2000 | 20000 |
| 2 | 2 | 5 | 3000 | 15000 |
| 3 | 1 | 8 | 2500 | 20000 |
| 4 | 3 | 4 | 1000 | 4000 |
| 5 | 2 | 6 | 4000 | 24000 |

### Step 2: Group records by seller

```sql id="k4n7zc"
GROUP BY seller_id
```

This creates a separate group for each seller.

### Step 3: Calculate total sales value

```sql id="w6b3qp"
SUM(quantity * price)
```

Intermediate result:

| seller_id | total_sales |
|---:|---:|
| 1 | 40000 |
| 2 | 39000 |
| 3 | 4000 |

### Step 4: Find the maximum sales value

```sql id="r9x2vm"
SELECT MAX(total_sales)
```

The maximum value is 40000.

### Step 5: Filter sellers using HAVING

```sql id="c7m4ty"
HAVING SUM(quantity * price) = 40000
```

Only seller 1 qualifies.

## 8. Alternative SQL Solution – Using CTE

We can write the query more clearly using a CTE.

```sql id="n3v8qx"
WITH seller_sales AS
(
    SELECT
        seller_id,
        SUM(quantity * price) AS total_sales
    FROM Product
    GROUP BY seller_id
)
SELECT
    seller_id
FROM seller_sales
WHERE total_sales =
(
    SELECT MAX(total_sales)
    FROM seller_sales
);
```

**Explanation:**

1. The CTE calculates total sales value for each seller.
2. The outer query finds the maximum total sales value.
3. It returns every seller whose total matches the maximum.

This solution also handles ties.

## 9. Alternative SQL Solution – Using RANK()

We can also use a window function.

```sql id="b6q2mz"
WITH seller_sales AS
(
    SELECT
        seller_id,
        SUM(quantity * price) AS total_sales
    FROM Product
    GROUP BY seller_id
),
seller_ranking AS
(
    SELECT
        seller_id,
        total_sales,
        RANK() OVER (
            ORDER BY total_sales DESC
        ) AS sales_rank
    FROM seller_sales
)
SELECT
    seller_id
FROM seller_ranking
WHERE sales_rank = 1;
```

**Explanation:**

- First, calculate total sales for each seller.
- Then rank sellers from highest to lowest sales.
- Return every seller with rank 1.

## 10. Common Mistakes

**Mistake 1: Using SUM(price) instead of SUM(quantity * price)**

The sales value must consider both the quantity and unit price.

**Mistake 2: Grouping by product_id**

We need total sales per seller, so group by `seller_id`.

**Mistake 3: Using MAX() directly on price**

The highest individual product price is not necessarily the seller with the highest total sales.

**Mistake 4: Using LIMIT 1**

LIMIT 1 can exclude other sellers tied for the highest total sales.

**Mistake 5: Forgetting the HAVING clause**

Aggregate conditions must be filtered using HAVING or an outer query.

## 11. SQL Concepts Learned

1. GROUP BY
2. SUM() aggregate function
3. MAX() aggregate function
4. HAVING clause
5. Nested subqueries
6. CTE
7. RANK() window function
8. Calculated columns
9. Handling ties

## 12. Practical Data Engineering Example

In a banking or retail data warehouse, we may need to identify the highest-revenue seller, branch, or business unit.

For example:

```sql id="t8m4cy"
SELECT
    seller_id,
    SUM(quantity * price) AS total_revenue
FROM FACT_SALES
GROUP BY seller_id;
```

This aggregation pattern is useful in sales reporting, revenue dashboards, and business performance analysis.

## 13. Practice Questions

1. Find the seller with the lowest total sales value.
2. Find the total sales value for every seller.
3. Find sellers whose total sales value is greater than 50,000.
4. Find the top three sellers based on total sales value, including ties.
5. Find the seller who sold the highest total quantity.

## 14. Final Takeaways

- Calculate record-level sales value using `quantity * price`.
- Use `SUM()` to calculate total sales for each seller.
- Use `GROUP BY seller_id` to aggregate seller records.
- Use MAX() or RANK() to identify the highest seller.
- Consider ties when retrieving maximum values.

**Recommended solution:** GROUP BY + SUM() + HAVING + MAX() subquery.


