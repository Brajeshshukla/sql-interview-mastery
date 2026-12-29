

# LeetCode 1069 – Product Sales Analysis II

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1069-product-sales-analysis-ii.sql`  

---

## 1. Problem Understanding

We are given a table named `Sales`.

The table contains product sales information, including:
- Product ID
- Year of sale
- Quantity sold
- Price per unit

Our task is to report the **total quantity sold for each product**.

If a product was sold in multiple years, we must add its quantities across all years.

Return two columns:
- `product_id`
- `total_quantity`

## 2. Table Structure

**Table: Sales**

| Column | Data Type | Description |
|---|---|---|
| sale_id | INT | Unique sale identifier |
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

## 4. Expected Output

| product_id | total_quantity |
|---:|---:|
| 100 | 22 |
| 200 | 15 |

**Explanation:**

Product 100 was sold in two different years:

- 2008: 10 units
- 2009: 12 units

Total quantity = 10 + 12 = 22.

Product 200 was sold in 2011:

- 2011: 15 units

Total quantity = 15.

## 5. Understand the Logic Before Writing SQL

We need to calculate the total quantity for each product.

Consider this data:

| product_id | year | quantity |
|---:|---:|---:|
| 100 | 2008 | 10 |
| 100 | 2009 | 12 |
| 200 | 2011 | 15 |

We need to group records by `product_id`.

Then use `SUM(quantity)` to add quantities belonging to the same product.

The SQL concepts required are:

1. `GROUP BY`
2. `SUM()` aggregate function

## 6. Recommended SQL Solution

```sql
SELECT
    product_id,
    SUM(quantity) AS total_quantity
FROM Sales
GROUP BY product_id;
```

## 7. Step-by-Step Explanation

### Step 1: Read the Sales table

```sql
FROM Sales
```

We read all records from the Sales table.

### Step 2: Group records by product

```sql
GROUP BY product_id
```

This creates one group for each unique product ID.

**Group 1 – Product 100**

| product_id | quantity |
|---:|---:|
| 100 | 10 |
| 100 | 12 |

**Group 2 – Product 200**

| product_id | quantity |
|---:|---:|
| 200 | 15 |

### Step 3: Calculate the total quantity

```sql
SUM(quantity)
```

The SUM function adds all quantities within each group.

Intermediate result:

| product_id | SUM(quantity) |
|---:|---:|
| 100 | 22 |
| 200 | 15 |

### Step 4: Give the output column an alias

```sql
AS total_quantity
```

This names the calculated column `total_quantity`, as required.

## 8. Alternative SQL Solution – Using a CTE

We can also use a Common Table Expression.

```sql
WITH product_quantity AS
(
    SELECT
        product_id,
        SUM(quantity) AS total_quantity
    FROM Sales
    GROUP BY product_id
)
SELECT
    product_id,
    total_quantity
FROM product_quantity;
```

**Explanation:**

1. The CTE calculates total quantity for each product.
2. The outer SELECT retrieves the aggregated results.

This is useful when the aggregated result needs further filtering or joining.

## 9. Alternative SQL Solution – Using a Subquery

```sql
SELECT
    product_id,
    total_quantity
FROM
(
    SELECT
        product_id,
        SUM(quantity) AS total_quantity
    FROM Sales
    GROUP BY product_id
) p;
```

The inner query calculates the total quantity, and the outer query selects the required columns.

## 10. Common Mistakes

**Mistake 1: Using COUNT() instead of SUM()**

`COUNT(*)` counts the number of sales records. It does not calculate the number of units sold.

**Mistake 2: Grouping by product_id and year**

If we group by both columns, we get separate totals for each product and year. The requirement is to calculate the total across all years.

**Mistake 3: Forgetting GROUP BY**

We need one result per product, so we must group by `product_id`.

**Mistake 4: Using DISTINCT unnecessarily**

DISTINCT does not add quantities. Use SUM() for aggregation.

## 11. SQL Concepts Learned

1. GROUP BY
2. SUM() aggregate function
3. Column aliases
4. Common Table Expression (CTE)
5. Subqueries
6. Aggregation across multiple records

## 12. Practical Data Engineering Example

In a retail or banking data warehouse, sales or transaction facts may contain multiple records for the same product.

For example, a product can be sold across multiple dates, branches, or financial years.

To calculate total quantity sold by product, we can use:

```sql
SELECT
    product_id,
    SUM(quantity) AS total_quantity
FROM FACT_SALES
GROUP BY product_id;
```

This is a common aggregation pattern used in reporting and analytical workloads.

## 13. Practice Questions

1. Find the total quantity sold for each product in each year.
2. Find products whose total quantity sold is greater than 20.
3. Find the maximum quantity sold in a single sale record.
4. Find the total quantity sold across all products.
5. Find the average quantity sold per product.

## 14. Final Takeaways

- `SUM()` adds numerical values.
- `GROUP BY` creates groups for each product.
- Grouping only by `product_id` calculates totals across all years.
- Use `COUNT()` for counting records and `SUM()` for adding quantities.

**Recommended solution:** GROUP BY with SUM(quantity).


```

