

# LeetCode 1083 – Sales Analysis II

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1083-sales-analysis-ii.sql`  
---
## 1. Problem Understanding

We are given two tables:

- `Product`: Contains product information.
- `Sales`: Contains sales transactions.

Our task is to find the buyers who have purchased **S8 but have never purchased iPhone**.

Return the `buyer_id` of all qualifying buyers.

Important:
- A buyer must have purchased S8 at least once.
- The same buyer must not have purchased iPhone at all.

## 2. Table Structure

**Table: Product**

| Column | Data Type | Description |
|---|---|---|
| product_id | INT | Unique product identifier |
| product_name | VARCHAR | Product name |
| unit_price | INT | Price per unit |

**Table: Sales**

| Column | Data Type | Description |
|---|---|---|
| seller_id | INT | Seller identifier |
| product_id | INT | Product identifier |
| buyer_id | INT | Buyer identifier |
| sale_date | DATE | Date of sale |
| quantity | INT | Quantity sold |
| price | INT | Sale price |

The primary key of Sales is the combination of `seller_id`, `product_id`, and `buyer_id`.

## 3. Sample Data

**Product**

| product_id | product_name | unit_price |
|---:|---|---:|
| 1 | S8 | 1000 |
| 2 | G4 | 800 |
| 3 | iPhone | 1400 |

**Sales**

| seller_id | product_id | buyer_id | sale_date | quantity | price |
|---:|---:|---:|---|---:|---:|
| 1 | 1 | 1 | 2019-01-21 | 2 | 2000 |
| 1 | 2 | 2 | 2019-02-17 | 1 | 800 |
| 2 | 1 | 3 | 2019-06-02 | 1 | 1000 |
| 3 | 3 | 1 | 2019-05-13 | 1 | 1400 |
| 4 | 1 | 2 | 2019-06-10 | 2 | 2000 |

## 4. Expected Output

| buyer_id |
|---:|
| 3 |

**Explanation:**

Let's examine each buyer.

| buyer_id | Purchased S8? | Purchased iPhone? | Qualifies? |
|---:|---|---|---|
| 1 | Yes | Yes | No |
| 2 | Yes | No | Yes |
| 3 | Yes | No | Yes |

The correct output for the sample data above is therefore:

| buyer_id |
|---:|
| 2 |
| 3 |

Buyer 1 is excluded because they purchased iPhone.

Buyers 2 and 3 purchased S8 but never purchased iPhone.

## 5. Understand the Logic Before Writing SQL

We need to apply two conditions:

1. The buyer must have purchased S8.
2. The buyer must not have purchased iPhone.

We can solve this using:
- JOIN to connect Sales and Product.
- EXISTS to check whether a buyer purchased S8.
- NOT EXISTS to ensure the buyer never purchased iPhone.

A particularly important SQL concept here is **NOT EXISTS**.

## 6. Recommended SQL Solution – Using EXISTS and NOT EXISTS

```sql id="w8m3qx"
SELECT DISTINCT
    s.buyer_id
FROM Sales s
INNER JOIN Product p
    ON s.product_id = p.product_id
WHERE p.product_name = 'S8'
  AND NOT EXISTS
  (
      SELECT 1
      FROM Sales s2
      INNER JOIN Product p2
          ON s2.product_id = p2.product_id
      WHERE s2.buyer_id = s.buyer_id
        AND p2.product_name = 'iPhone'
  );
```

## 7. Step-by-Step Explanation

### Step 1: Join Sales and Product

```sql id="m4v8zp"
FROM Sales s
INNER JOIN Product p
    ON s.product_id = p.product_id
```

The Sales table contains `product_id`, while the Product table contains `product_name`.

We join them to identify which product each buyer purchased.

Intermediate result:

| buyer_id | product_name |
|---:|---|
| 1 | S8 |
| 2 | G4 |
| 3 | S8 |
| 1 | iPhone |
| 2 | S8 |

### Step 2: Filter buyers who purchased S8

```sql id="r7n2kx"
WHERE p.product_name = 'S8'
```

After this condition:

| buyer_id | product_name |
|---:|---|
| 1 | S8 |
| 3 | S8 |
| 2 | S8 |

Only buyers who purchased S8 remain.

### Step 3: Exclude buyers who purchased iPhone

```sql id="q6v9mc"
AND NOT EXISTS
(
    SELECT 1
    FROM Sales s2
    INNER JOIN Product p2
        ON s2.product_id = p2.product_id
    WHERE s2.buyer_id = s.buyer_id
      AND p2.product_name = 'iPhone'
)
```

For each S8 buyer, the subquery checks whether that buyer has an iPhone purchase.

| buyer_id | iPhone purchase exists? | NOT EXISTS result |
|---:|---|---|
| 1 | Yes | FALSE |
| 3 | No | TRUE |
| 2 | No | TRUE |

### Step 4: Remove duplicate buyer IDs

```sql id="b3k8nw"
SELECT DISTINCT s.buyer_id
```

If a buyer purchases S8 multiple times, DISTINCT ensures that the buyer appears only once.

Final result:

| buyer_id |
|---:|
| 2 |
| 3 |

## 8. Alternative SQL Solution – Using GROUP BY and HAVING

We can also solve the problem using conditional aggregation.

```sql id="n5x2wd"
SELECT
    s.buyer_id
FROM Sales s
INNER JOIN Product p
    ON s.product_id = p.product_id
GROUP BY s.buyer_id
HAVING
    SUM(CASE WHEN p.product_name = 'S8' THEN 1 ELSE 0 END) > 0
    AND
    SUM(CASE WHEN p.product_name = 'iPhone' THEN 1 ELSE 0 END) = 0;
```

**Explanation:**

For each buyer:

- The first CASE counts S8 purchases.
- The second CASE counts iPhone purchases.
- HAVING retains buyers with at least one S8 purchase and zero iPhone purchases.

This approach is useful when several purchase conditions must be evaluated together.

## 9. Alternative SQL Solution – Using NOT IN

```sql id="z4p7mv"
SELECT DISTINCT
    s.buyer_id
FROM Sales s
INNER JOIN Product p
    ON s.product_id = p.product_id
WHERE p.product_name = 'S8'
  AND s.buyer_id NOT IN
  (
      SELECT s2.buyer_id
      FROM Sales s2
      INNER JOIN Product p2
          ON s2.product_id = p2.product_id
      WHERE p2.product_name = 'iPhone'
  );
```

This first identifies buyers who purchased S8, then excludes buyers who purchased iPhone.

`NOT EXISTS` is generally a safer choice when NULL values may appear in the subquery result.

## 10. Common Mistakes

**Mistake 1: Checking only whether a buyer purchased S8**

This would include buyer 1, who also purchased iPhone.

**Mistake 2: Using AND between product names in one row**

A single sales record cannot have both product names at the same time. We need to check purchases across different records.

**Mistake 3: Forgetting DISTINCT**

A buyer can purchase S8 multiple times. We need each buyer ID only once.

**Mistake 4: Checking only the current sale record for iPhone**

The iPhone check must consider all sales records for that buyer, not just the current S8 record.

**Mistake 5: Using NOT IN without considering NULL**

A NULL returned by a NOT IN subquery can cause unexpected filtering. NOT EXISTS avoids this issue.

## 11. SQL Concepts Learned

1. INNER JOIN
2. DISTINCT
3. EXISTS
4. NOT EXISTS
5. Correlated subquery
6. GROUP BY
7. HAVING
8. CASE expression
9. Conditional aggregation
10. NOT IN

## 12. Practical Data Engineering Example

Imagine a banking application that tracks customers who use one particular banking product but have never used another product.

For example, we may need to identify customers who have an active savings account but have never taken a personal loan.

The same SQL pattern can be used:

```sql id="k9m4vx"
SELECT DISTINCT
    a.customer_id
FROM CustomerProducts a
WHERE a.product_type = 'SAVINGS'
  AND NOT EXISTS
  (
      SELECT 1
      FROM CustomerProducts b
      WHERE b.customer_id = a.customer_id
        AND b.product_type = 'PERSONAL_LOAN'
  );
```

## 13. Practice Questions

1. Find buyers who purchased iPhone but never purchased S8.
2. Find buyers who purchased both S8 and iPhone.
3. Find buyers who purchased S8 and G4 but never purchased iPhone.
4. Find buyers who purchased at least two different products.
5. Find buyers who purchased only S8 and no other product.

## 14. Final Takeaways

- Use JOIN to retrieve product names.
- Use EXISTS to check whether a qualifying purchase exists.
- Use NOT EXISTS to exclude buyers with unwanted purchases.
- Use DISTINCT to return each buyer once.
- Use conditional aggregation when multiple product conditions must be checked together.

**Recommended solution:** INNER JOIN + DISTINCT + NOT EXISTS.

