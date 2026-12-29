

# LeetCode 1070 – Product Sales Analysis III

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Medium/1070-product-sales-analysis-iii.sql`  

---

## 1. Problem Understanding

We are given a table named `Sales`.

Each record contains information about a product sale in a particular year.

Our task is to find the **first year in which each product was sold**, along with:

- `product_id`
- `first_year`
- `quantity`
- `price`

Important: We need to return the quantity and price from the product's first sales year, not the total quantity or average price across all years.

If a product has multiple sales records in its first year, return all those records.

## 2. Table Structure

**Table: Sales**

| Column | Data Type | Description |
|---|---|---|
| sale_id | INT | Sale identifier |
| product_id | INT | Product identifier |
| year | INT | Year of sale |
| quantity | INT | Quantity sold |
| price | INT | Price per unit |

The primary key is the combination of `sale_id` and `year`.

## 3. Sample Data

| sale_id | product_id | year | quantity | price |
|---:|---:|---:|---:|---:|
| 1 | 100 | 2008 | 10 | 5000 |
| 2 | 100 | 2009 | 12 | 5000 |
| 7 | 200 | 2011 | 15 | 9000 |
| 8 | 200 | 2012 | 20 | 9000 |
| 9 | 300 | 2010 | 5 | 4000 |
| 10 | 300 | 2010 | 8 | 4000 |

## 4. Expected Output

| product_id | first_year | quantity | price |
|---:|---:|---:|---:|
| 100 | 2008 | 10 | 5000 |
| 200 | 2011 | 15 | 9000 |
| 300 | 2010 | 5 | 4000 |
| 300 | 2010 | 8 | 4000 |

**Explanation:**

- Product 100 was first sold in 2008. Return its 2008 sale record.
- Product 200 was first sold in 2011. Return its 2011 sale record.
- Product 300 was first sold in 2010. It has two sale records in that year, so return both.

Notice that product 300 produces two output rows. We must not arbitrarily choose only one of them.

## 5. Understand the Logic Before Writing SQL

We need to perform two operations:

1. Find the earliest year for each product.
2. Retrieve all sales records matching that product and earliest year.

For example:

| product_id | Available years | First year |
|---:|---|---:|
| 100 | 2008, 2009 | 2008 |
| 200 | 2011, 2012 | 2011 |
| 300 | 2010, 2010 | 2010 |

We can use:

- `MIN(year)` to find the first year.
- `GROUP BY product_id` to calculate the first year separately for each product.
- A JOIN to retrieve the original sales records from that year.

## 6. Recommended SQL Solution

```sql id="r0n5qp"
SELECT
    s.product_id,
    s.year AS first_year,
    s.quantity,
    s.price
FROM Sales s
JOIN
(
    SELECT
        product_id,
        MIN(year) AS first_year
    FROM Sales
    GROUP BY product_id
) first_sales
    ON s.product_id = first_sales.product_id
   AND s.year = first_sales.first_year;
```

## 7. Step-by-Step Explanation

### Step 1: Find the first year for each product

```sql id="a8v5qn"
SELECT
    product_id,
    MIN(year) AS first_year
FROM Sales
GROUP BY product_id;
```

This is the inner query.

It groups records by product and finds the minimum year.

Intermediate result:

| product_id | first_year |
|---:|---:|
| 100 | 2008 |
| 200 | 2011 |
| 300 | 2010 |

### Step 2: Join the first-year result with the original Sales table

```sql id="b8k3wd"
FROM Sales s
JOIN (...) first_sales
    ON s.product_id = first_sales.product_id
   AND s.year = first_sales.first_year
```

We match on two conditions:

1. Product IDs must match.
2. The sales year must equal that product's first year.

Why do we need both conditions?

If we join only on `product_id`, we could retrieve sales records from later years as well.

### Step 3: Retrieve the required columns

```sql id="c2m9rx"
SELECT
    s.product_id,
    s.year AS first_year,
    s.quantity,
    s.price
```

We return the original quantity and price from the first-year sales records.

### Step 4: Understand the final matching rows

| product_id | year | quantity | price | Match? |
|---:|---:|---:|---:|---|
| 100 | 2008 | 10 | 5000 | Yes |
| 100 | 2009 | 12 | 5000 | No |
| 200 | 2011 | 15 | 9000 | Yes |
| 200 | 2012 | 20 | 9000 | No |
| 300 | 2010 | 5 | 4000 | Yes |
| 300 | 2010 | 8 | 4000 | Yes |

Both product 300 records match because both belong to its first year.

## 8. Alternative SQL Solution – Using CTE

A CTE makes the query easier to read by separating the first-year calculation from the final retrieval.

```sql id="d8p4mw"
WITH first_sales AS
(
    SELECT
        product_id,
        MIN(year) AS first_year
    FROM Sales
    GROUP BY product_id
)
SELECT
    s.product_id,
    s.year AS first_year,
    s.quantity,
    s.price
FROM Sales s
JOIN first_sales f
    ON s.product_id = f.product_id
   AND s.year = f.first_year;
```

**Explanation:**

1. The CTE calculates the first year for each product.
2. The main query joins it with the original Sales table.
3. It retrieves every sale record from the first year.

## 9. Alternative SQL Solution – Using NOT EXISTS

We can also find first-year records by checking that no earlier year exists for the same product.

```sql id="m5v9kj"
SELECT
    s.product_id,
    s.year AS first_year,
    s.quantity,
    s.price
FROM Sales s
WHERE NOT EXISTS
(
    SELECT 1
    FROM Sales s2
    WHERE s2.product_id = s.product_id
      AND s2.year < s.year
);
```

**Explanation:**

For every sales record, the subquery checks whether the same product has a record from an earlier year.

- If an earlier year exists, exclude the current record.
- If no earlier year exists, retain the current record.

This also preserves multiple sales records in the first year.

## 10. Common Mistakes

**Mistake 1: Using MIN(year) without grouping by product**

Incorrect:

```sql id="q8n4cz"
SELECT MIN(year)
FROM Sales;
```

This returns only the earliest year across all products, not the earliest year for each product.

**Mistake 2: Using GROUP BY product_id, year**

This does not identify the earliest year. It creates a group for each product and year combination.

**Mistake 3: Returning only product_id and MIN(year)**

The question also requires quantity and price from the first-year records.

**Mistake 4: Using DISTINCT unnecessarily**

Multiple valid sales records can exist in the first year. DISTINCT may hide duplicate-looking rows that the problem expects us to return.

**Mistake 5: Joining only on product_id**

This can return records from all years. Always match both product ID and first year.

## 11. SQL Concepts Learned

1. MIN() aggregate function
2. GROUP BY
3. INNER JOIN
4. Derived tables
5. Common Table Expressions (CTE)
6. Correlated subqueries
7. NOT EXISTS
8. Retrieving detail rows after aggregation

## 12. Practical Data Engineering Example

Imagine a banking data warehouse with a product sales fact table.

We want to identify the first financial year in which each banking product was sold and retrieve the corresponding sales details.

The same pattern can be used to identify:

- First transaction year for each customer.
- First order year for each product.
- First activity date for each account.
- First business event for each customer.

## 13. Practice Questions

1. Find the latest sales year for every product.
2. Find the first sales year and total quantity sold in that year for every product.
3. Find products that were sold for the first time in 2010.
4. Find the first sale record for every product using ROW_NUMBER().
5. Find products whose first sales year is the same as their latest sales year.

## 14. Final Takeaways

- `MIN(year)` finds the earliest year.
- `GROUP BY product_id` calculates it separately for each product.
- JOIN retrieves the original sales details from that year.
- Joining on both product ID and year is essential.
- Multiple records in the first year must all be retained.

**Recommended solution:** Derived table with MIN(year) and INNER JOIN.


