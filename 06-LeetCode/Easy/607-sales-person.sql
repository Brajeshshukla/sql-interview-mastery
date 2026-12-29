# LeetCode 607 – Sales Person

**Complete File Path:** `06-LeetCode/Easy/607-sales-person.sql`

## 1. Problem Understanding

We have three tables:

1. SalesPerson
2. Company
3. Orders

Our task is to find the names of all salespersons who did not have any orders related to the company named **RED**.

In simple terms:

- Identify the company named RED.
- Find all orders associated with RED.
- Identify the salespersons who placed those orders.
- Exclude those salespersons from the final result.

We need to return the names of salespersons who never placed an order with RED.

**Important:** A salesperson may have orders with other companies and still be included in the result. We only exclude salespersons who have at least one order with RED.

---

## 2. Table Structures

### SalesPerson

| Column | Data Type | Description |
|---|---|---|
| sales_id | INT | Unique salesperson ID |
| name | VARCHAR | Salesperson name |
| salary | INT | Salary |
| commission_rate | INT | Commission percentage |
| hire_date | DATE | Hiring date |

### Company

| Column | Data Type | Description |
|---|---|---|
| com_id | INT | Unique company ID |
| name | VARCHAR | Company name |
| city | VARCHAR | Company location |

### Orders

| Column | Data Type | Description |
|---|---|---|
| order_id | INT | Unique order ID |
| order_date | DATE | Order date |
| com_id | INT | Company ID |
| sales_id | INT | Salesperson ID |
| amount | INT | Order amount |

---

## 3. Sample Data

### SalesPerson

| sales_id | name | salary | commission_rate | hire_date |
|---:|---|---:|---:|---|
| 1 | John | 100000 | 6 | 2006-04-01 |
| 2 | Amy | 12000 | 5 | 2010-05-01 |
| 3 | Mark | 65000 | 12 | 2008-12-25 |
| 4 | Pam | 25000 | 25 | 2005-01-01 |
| 5 | Alex | 5000 | 10 | 2007-02-03 |

### Company

| com_id | name | city |
|---:|---|---|
| 1 | RED | Boston |
| 2 | ORANGE | New York |
| 3 | YELLOW | Boston |
| 4 | GREEN | Austin |

### Orders

| order_id | order_date | com_id | sales_id | amount |
|---:|---|---:|---:|---:|
| 1 | 2014-01-01 | 3 | 4 | 10000 |
| 2 | 2014-02-01 | 4 | 5 | 5000 |
| 3 | 2014-03-01 | 1 | 1 | 50000 |
| 4 | 2014-04-01 | 1 | 4 | 25000 |

---

## 4. Expected Output

| name |
|---|
| Amy |
| Mark |
| Alex |

### Explanation

Let's examine the orders.

**Order 1:**

- Company: YELLOW
- Salesperson: Pam

This is not RED, so Pam is not excluded by this order.

**Order 2:**

- Company: GREEN
- Salesperson: Alex

This is not RED, so Alex is not excluded.

**Order 3:**

- Company: RED
- Salesperson: John

John must be excluded.

**Order 4:**

- Company: RED
- Salesperson: Pam

Pam must also be excluded.

Therefore:

- John is excluded because he has an order with RED.
- Pam is excluded because she has an order with RED.
- Amy has no orders with RED.
- Mark has no orders with RED.
- Alex has no orders with RED.

Final result:

| name |
|---|
| Amy |
| Mark |
| Alex |

---

## 5. Let's Understand the SQL Logic Before Writing the Query

The main question is:

**How can we identify salespersons who do not have orders with RED?**

We need to identify the salesperson IDs associated with RED orders and exclude them.

There are two useful approaches:

1. NOT IN with a subquery.
2. LEFT JOIN with NULL filtering.

Let's first understand the NOT IN approach.

### Step 1: Identify the company ID for RED

```sql
SELECT com_id
FROM Company
WHERE name = 'RED';
```

Result:

| com_id |
|---:|
| 1 |

Company RED has `com_id = 1`.

### Step 2: Find salesperson IDs who placed orders with RED

```sql
SELECT sales_id
FROM Orders
WHERE com_id = 1;
```

Result:

| sales_id |
|---:|
| 1 |
| 4 |

John and Pam are associated with RED orders.

### Step 3: Exclude these salesperson IDs

We need all salespersons whose IDs are not 1 or 4.

This is where `NOT IN` is useful.

---

## 6. Recommended SQL Solution Using NOT IN

```sql
SELECT
    name
FROM SalesPerson
WHERE sales_id NOT IN
(
    SELECT o.sales_id
    FROM Orders o
    JOIN Company c
        ON o.com_id = c.com_id
    WHERE c.name = 'RED'
);
```

---

## 7. Step-by-Step Query Explanation

### Step 1: Start with the SalesPerson table

```sql
SELECT name
FROM SalesPerson;
```

This gives us all salesperson names.

### Step 2: Find the salesperson IDs associated with RED

```sql
SELECT o.sales_id
FROM Orders o
JOIN Company c
    ON o.com_id = c.com_id
WHERE c.name = 'RED';
```

Let's understand this query.

First, join Orders with Company using:

```sql
ON o.com_id = c.com_id
```

This identifies the company associated with each order.

Then:

```sql
WHERE c.name = 'RED'
```

filters only orders belonging to RED.

Intermediate result:

| sales_id |
|---:|
| 1 |
| 4 |

### Step 3: Use NOT IN

```sql
WHERE sales_id NOT IN
(
    SELECT o.sales_id
    FROM Orders o
    JOIN Company c
        ON o.com_id = c.com_id
    WHERE c.name = 'RED'
);
```

The subquery returns salesperson IDs 1 and 4.

`NOT IN` excludes those IDs from the SalesPerson table.

Remaining salesperson IDs:

| sales_id | name |
|---:|---|
| 2 | Amy |
| 3 | Mark |
| 5 | Alex |

### Step 4: Return the final names

```sql
SELECT name
FROM SalesPerson
WHERE sales_id NOT IN (...);
```

Final output:

| name |
|---|
| Amy |
| Mark |
| Alex |

---

## 8. Alternative Solution Using LEFT JOIN

We can solve this problem using LEFT JOIN and NULL filtering.

```sql
SELECT
    s.name
FROM SalesPerson s
LEFT JOIN
(
    SELECT DISTINCT
        o.sales_id
    FROM Orders o
    JOIN Company c
        ON o.com_id = c.com_id
    WHERE c.name = 'RED'
) red_sales
    ON s.sales_id = red_sales.sales_id
WHERE red_sales.sales_id IS NULL;
```

### Understanding the solution

**Step 1:** The derived table `red_sales` identifies all salespersons who have RED orders.

| sales_id |
|---:|
| 1 |
| 4 |

**Step 2:** LEFT JOIN keeps all records from SalesPerson and matches RED salesperson IDs where available.

Intermediate result:

| name | sales_id | red_sales.sales_id |
|---|---:|---:|
| John | 1 | 1 |
| Amy | 2 | NULL |
| Mark | 3 | NULL |
| Pam | 4 | 4 |
| Alex | 5 | NULL |

**Step 3:** Apply:

```sql
WHERE red_sales.sales_id IS NULL
```

This retains only salespersons without a matching RED order.

Final result:

| name |
|---|
| Amy |
| Mark |
| Alex |

---

## 9. Alternative Solution Using NOT EXISTS

Another approach is to use NOT EXISTS.

```sql
SELECT
    s.name
FROM SalesPerson s
WHERE NOT EXISTS
(
    SELECT 1
    FROM Orders o
    JOIN Company c
        ON o.com_id = c.com_id
    WHERE o.sales_id = s.sales_id
      AND c.name = 'RED'
);
```

### How does NOT EXISTS work?

For each salesperson, SQL checks whether a matching RED order exists.

For John:

- A RED order exists.
- EXISTS returns TRUE.
- NOT EXISTS returns FALSE.
- John is excluded.

For Amy:

- No RED order exists.
- EXISTS returns FALSE.
- NOT EXISTS returns TRUE.
- Amy is included.

This check is performed for every salesperson.

---

## 10. Difference Between NOT IN, LEFT JOIN and NOT EXISTS

| Approach | Main idea |
|---|---|
| NOT IN | Exclude IDs returned by a subquery |
| LEFT JOIN + IS NULL | Find records without matching rows |
| NOT EXISTS | Check that no matching record exists |

### Important interview point: NULL handling

`NOT IN` can produce unexpected results if the subquery returns a NULL value.

For example:

```sql
SELECT 2
WHERE 2 NOT IN (1, NULL);
```

This does not return the expected row because SQL comparisons involving NULL produce UNKNOWN.

In this problem, `sales_id` is defined as NOT NULL in the Orders table, so the recommended NOT IN solution is safe under the given constraints.

In general, `NOT EXISTS` is a useful alternative when nullable values may occur.

---

## 11. Common Mistakes

### Mistake 1: Using WHERE c.name <> 'RED'

```sql
SELECT DISTINCT s.name
FROM SalesPerson s
JOIN Orders o
    ON s.sales_id = o.sales_id
JOIN Company c
    ON o.com_id = c.com_id
WHERE c.name <> 'RED';
```

Why is this incorrect?

Suppose John has:
- One order with RED.
- One order with GREEN.

This query may still return John because he has an order with GREEN.

But the problem requires excluding anyone who has at least one RED order.

We need an exclusion-based approach using NOT IN, NOT EXISTS or LEFT JOIN.

### Mistake 2: Forgetting to join Company

We cannot identify RED using only the Orders table because the company name is stored in Company.

We must connect Orders and Company using `com_id`.

### Mistake 3: Using LEFT JOIN without checking NULL

A LEFT JOIN alone does not exclude matching records.

We need:

```sql
WHERE red_sales.sales_id IS NULL
```

to keep only non-matching salespersons.

### Mistake 4: Forgetting DISTINCT in the RED salesperson list

A salesperson might have multiple orders with RED.

Using DISTINCT in the derived table makes the list of excluded salesperson IDs unique.

---

## 12. Important SQL Concepts Learned

| SQL Concept | What We Learned |
|---|---|
| JOIN | Connect Orders and Company |
| NOT IN | Exclude matching salesperson IDs |
| LEFT JOIN | Retain all salespersons |
| IS NULL | Identify records without a match |
| NOT EXISTS | Check that no matching order exists |
| DISTINCT | Remove duplicate salesperson IDs |
| Subquery | Use one query result inside another query |

---

## 13. Practical Data Engineering Example

Imagine a banking application where sales representatives are assigned to different corporate customers.

We need to identify representatives who have never handled a particular restricted customer.

The same pattern can be used:

1. Identify the restricted customer.
2. Find representatives associated with that customer.
3. Exclude those representatives from the master employee list.

This type of exclusion logic is useful in:
- Customer assignment analysis.
- Employee eligibility checks.
- Compliance reporting.
- Transaction exclusion.
- Data quality validation.

---

## 14. Practice Questions

Try these without looking at the solution.

1. Find salespersons who have never placed orders with GREEN.
2. Find salespersons who have orders only with RED.
3. Find salespersons who have placed orders with both RED and GREEN.
4. Find salespersons who have never placed any orders.
5. Rewrite the recommended solution using NOT EXISTS.

---

## 15. Final Takeaways

The most important learning from this problem is:

**When we need records that do not have a matching record in another table, NOT EXISTS, NOT IN and LEFT JOIN with IS NULL are useful SQL techniques.**

Remember these three patterns:

**NOT IN**

```sql
WHERE id NOT IN
(
    SELECT id
    FROM another_table
);
```

**NOT EXISTS**

```sql
WHERE NOT EXISTS
(
    SELECT 1
    FROM another_table b
    WHERE b.id = a.id
);
```

**LEFT JOIN with IS NULL**

```sql
SELECT a.*
FROM table_a a
LEFT JOIN table_b b
    ON a.id = b.id
WHERE b.id IS NULL;





