

# LeetCode 1068 – Product Sales Analysis I

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/1068-product-sales-analysis-i.sql`  
---

## 1. Problem Understanding

We are given two tables:

- `Sales`: Contains product sales information.
- `Product`: Contains product details.

Our task is to report the product name, year, and price for each sale.

We need to combine both tables using the common `product_id` column.

## 2. Table Structure

**Table: Sales**

| Column | Data Type | Description |
|---|---|---|
| sale_id | INT | Unique sale identifier |
| product_id | INT | Product identifier |
| year | INT | Year of sale |
| quantity | INT | Number of units sold |
| price | INT | Price per unit |

**Table: Product**

| Column | Data Type | Description |
|---|---|---|
| product_id | INT | Unique product identifier |
| product_name | VARCHAR | Name of the product |

## 3. Sample Data

**Sales**

| sale_id | product_id | year | quantity | price |
|---:|---:|---:|---:|---:|
| 1 | 100 | 2008 | 10 | 5000 |
| 2 | 100 | 2009 | 12 | 5000 |
| 7 | 200 | 2011 | 15 | 9000 |

**Product**

| product_id | product_name |
|---:|---|
| 100 | Nokia |
| 200 | Apple |
| 300 | Samsung |

## 4. Expected Output

| product_name | year | price |
|---|---:|---:|
| Nokia | 2008 | 5000 |
| Nokia | 2009 | 5000 |
| Apple | 2011 | 9000 |

**Explanation:**

- Product ID 100 belongs to Nokia.
- Product ID 200 belongs to Apple.
- Product ID 300 has no sales, so it does not appear in the result.

We need one output row for every record in the `Sales` table.

## 5. Understand the Logic Before Writing SQL

The `Sales` table contains `product_id`, but it does not contain the product name.

The `Product` table contains both `product_id` and `product_name`.

Therefore, we need to join these two tables.

The common column is:

`Sales.product_id = Product.product_id`

We will use an `INNER JOIN` because we need product details for each sale.

## 6. Recommended SQL Solution

```sql
SELECT
    p.product_name,
    s.year,
    s.price
FROM Sales s
INNER JOIN Product p
    ON s.product_id = p.product_id;
```

## 7. Step-by-Step Explanation

### Step 1: Start with the Sales table

```sql
FROM Sales s
```

We use the Sales table as our driving table because the output must contain each sale.

`s` is the alias for the Sales table.

### Step 2: Join the Product table

```sql
INNER JOIN Product p
    ON s.product_id = p.product_id
```

The join condition matches each sale with its corresponding product.

For example:

| Sales.product_id | Product.product_id | Product name |
|---:|---:|---|
| 100 | 100 | Nokia |
| 200 | 200 | Apple |

### Step 3: Select the required columns

```sql
SELECT
    p.product_name,
    s.year,
    s.price
```

We return only three columns:

- Product name from Product.
- Year from Sales.
- Price from Sales.

### Step 4: Understand the intermediate result

After joining the tables:

| sale_id | product_id | product_name | year | price |
|---:|---:|---|---:|---:|
| 1 | 100 | Nokia | 2008 | 5000 |
| 2 | 100 | Nokia | 2009 | 5000 |
| 7 | 200 | Apple | 2011 | 9000 |

The final SELECT returns only the requested columns.

## 8. Alternative SQL Solution – Using WHERE Clause

We can also write the join using the older comma-separated syntax.

```sql
SELECT
    p.product_name,
    s.year,
    s.price
FROM Sales s,
     Product p
WHERE s.product_id = p.product_id;
```

This produces the same result as the INNER JOIN.

However, explicit JOIN syntax is recommended because it makes relationships between tables easier to understand.

## 9. Alternative SQL Solution – Using LEFT JOIN

```sql
SELECT
    p.product_name,
    s.year,
    s.price
FROM Sales s
LEFT JOIN Product p
    ON s.product_id = p.product_id;
```

Because Sales is on the left side, all sales records are retained.

For the LeetCode data, every sale has a matching product, so this returns the same result.

## 10. Common Mistakes

**Mistake 1: Joining on the wrong column**

Always join using the common `product_id` column.

**Mistake 2: Using DISTINCT unnecessarily**

A product can have multiple sales in different years. We must preserve every sale record.

**Mistake 3: Selecting price from the wrong table**

The price column belongs to the Sales table.

**Mistake 4: Using Product as the driving table with INNER JOIN**

That would still return matching records, but the Sales table is the natural starting point because the requirement is to report each sale.

## 11. SQL Concepts Learned

1. INNER JOIN
2. LEFT JOIN
3. Table aliases
4. Join conditions
5. Column selection from multiple tables
6. Foreign key relationship
7. Traditional join syntax

## 12. Practical Data Engineering Example

In a banking or retail data warehouse, transaction tables often contain product IDs rather than descriptive product names.

A product dimension table stores the descriptive information.

For example:

- Fact table: `FACT_SALES`
- Dimension table: `DIM_PRODUCT`

Joining the fact table with the product dimension helps create business reports with readable product names.

## 13. Practice Questions

1. Display product name, year, quantity, and price.
2. Find all sales records for Nokia.
3. Display product names and total sales quantity for each product.
4. Find products that have never been sold.
5. Find the total sales amount for each product using `quantity * price`.

## 14. Final Takeaways

- Use JOIN when information is distributed across multiple tables.
- Use the common key to connect related tables.
- INNER JOIN returns matching records from both tables.
- Do not use DISTINCT unless the requirement specifically asks for unique rows.

**Recommended solution:** INNER JOIN using `product_id`.


