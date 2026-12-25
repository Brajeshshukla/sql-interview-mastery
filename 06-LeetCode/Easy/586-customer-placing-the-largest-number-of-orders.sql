# LeetCode 586 – Customer Placing the Largest Number of Orders

**Difficulty:** Easy  
**SQL Dialect:** MySQL  
**Category:** LeetCode SQL 50  
**Topics:** GROUP BY, COUNT(), MAX(), ORDER BY, LIMIT, Subquery

**File:** `06-LeetCode/Easy/586-customer-placing-the-largest-number-of-orders.sql`

---

## 1. Problem Statement

Write a solution to find the customer number who has placed the largest number of orders.

The `Orders` table contains information about customer orders.

Return the `customer_number` of the customer who has placed the largest number of orders.

The problem guarantees that exactly one customer has placed more orders than any other customer.

---

## 2. Table Structure

### Orders

| Column | Data Type |
|---|---|
| order_number | int |
| customer_number | int |

**Column explanation:**

- `order_number`: Unique identifier for each order.
- `customer_number`: Identifier of the customer who placed the order.

A customer can place multiple orders, so the same customer_number can appear multiple times.

---

## 3. Sample Data

### Orders

| order_number | customer_number |
|---:|---:|
| 1 | 1 |
| 2 | 2 |
| 3 | 3 |
| 4 | 3 |

Let's understand the data:

- Customer 1 placed 1 order.
- Customer 2 placed 1 order.
- Customer 3 placed 2 orders.

Therefore, Customer 3 placed the largest number of orders.

---

## 4. Expected Output

| customer_number |
|---:|
| 3 |

**Explanation:**

Customer 3 appears twice in the Orders table.

Customers 1 and 2 each appear only once.

Therefore, the answer is customer_number 3.

---

## 5. Solution 1 – Using GROUP BY, COUNT() and ORDER BY

This is the recommended and simplest solution.

```sql
SELECT
    customer_number
FROM Orders
GROUP BY customer_number
ORDER BY COUNT(order_number) DESC
LIMIT 1;
```

---

## 6. Understand the Query Step by Step

### Step 1 – Understand GROUP BY

```sql
GROUP BY customer_number
```

This groups all orders belonging to the same customer.

Before grouping:

| order_number | customer_number |
|---:|---:|
| 1 | 1 |
| 2 | 2 |
| 3 | 3 |
| 4 | 3 |

After grouping conceptually:

| customer_number | Orders |
|---:|---|
| 1 | Order 1 |
| 2 | Order 2 |
| 3 | Order 3, Order 4 |

Each customer now forms one group.

### Step 2 – Understand COUNT()

```sql
COUNT(order_number)
```

`COUNT()` counts the number of non-NULL values in the specified column.

Example:

```sql
SELECT
    customer_number,
    COUNT(order_number) AS total_orders
FROM Orders
GROUP BY customer_number;
```

Expected result:

| customer_number | total_orders |
|---:|---:|
| 1 | 1 |
| 2 | 1 |
| 3 | 2 |

Customer 3 has the highest order count.

**Important difference:**

- `COUNT(*)` counts all rows.
- `COUNT(column_name)` counts only non-NULL values in that column.

Since `order_number` is not NULL, both would give the same result here.

### Step 3 – Understand ORDER BY

```sql
ORDER BY COUNT(order_number) DESC
```

This sorts customers according to their order count.

`DESC` means descending order.

Expected sorted result:

| customer_number | total_orders |
|---:|---:|
| 3 | 2 |
| 1 | 1 |
| 2 | 1 |

The customer with the largest number of orders appears first.

### Step 4 – Understand LIMIT

```sql
LIMIT 1;
```

This returns only the first row from the sorted result.

Therefore, customer 3 is returned.

---

## 7. Understand the Complete Execution

Let's execute the aggregation separately.

```sql
SELECT
    customer_number,
    COUNT(*) AS total_orders
FROM Orders
GROUP BY customer_number;
```

Result:

| customer_number | total_orders |
|---:|---:|
| 1 | 1 |
| 2 | 1 |
| 3 | 2 |

Now sort the result:

```sql
SELECT
    customer_number,
    COUNT(*) AS total_orders
FROM Orders
GROUP BY customer_number
ORDER BY COUNT(*) DESC;
```

Result:

| customer_number | total_orders |
|---:|---:|
| 3 | 2 |
| 1 | 1 |
| 2 | 1 |

Finally:

```sql
LIMIT 1;
```

Output:

| customer_number |
|---:|
| 3 |

---

## 8. Solution 2 – Using MAX() and Subquery

We can also solve the problem by finding the maximum order count.

```sql
SELECT
    customer_number
FROM Orders
GROUP BY customer_number
HAVING COUNT(*) =
(
    SELECT MAX(total_orders)
    FROM
    (
        SELECT
            COUNT(*) AS total_orders
        FROM Orders
        GROUP BY customer_number
    ) customer_orders
);
```

### Understand the inner query

```sql
SELECT
    customer_number,
    COUNT(*) AS total_orders
FROM Orders
GROUP BY customer_number;
```

This calculates the order count for each customer.

Result:

| customer_number | total_orders |
|---:|---:|
| 1 | 1 |
| 2 | 1 |
| 3 | 2 |

### Understand MAX()

```sql
SELECT MAX(total_orders)
FROM
(
    SELECT
        COUNT(*) AS total_orders
    FROM Orders
    GROUP BY customer_number
) customer_orders;
```

This returns:

| MAX(total_orders) |
|---:|
| 2 |

### Understand HAVING

```sql
HAVING COUNT(*) = 2
```

This retains customers whose order count equals the maximum order count.

**Important:** This solution also returns multiple customers if they tie for the maximum. The original problem guarantees a unique winner, so both solutions are valid.

---

## 9. Solution 3 – Using a CTE

A Common Table Expression can make the query easier to read.

```sql
WITH customer_orders AS
(
    SELECT
        customer_number,
        COUNT(*) AS total_orders
    FROM Orders
    GROUP BY customer_number
)
SELECT
    customer_number
FROM customer_orders
ORDER BY total_orders DESC
LIMIT 1;
```

### What is a CTE?

CTE stands for Common Table Expression.

It creates a named temporary result set using `WITH`.

Here:

```sql
WITH customer_orders AS
(
    ...
)
```

The CTE calculates the total orders per customer.

Then:

```sql
SELECT customer_number
FROM customer_orders
ORDER BY total_orders DESC
LIMIT 1;
```

returns the customer with the highest order count.

**Note:** The CTE is available within the statement in which it is defined. It does not create a permanent table.

---

## 10. Important SQL Concepts

### GROUP BY

Groups records based on a column.

```sql
SELECT
    customer_number
FROM Orders
GROUP BY customer_number;
```

### COUNT()

Counts rows or non-NULL values.

```sql
SELECT
    COUNT(*)
FROM Orders;
```

### MAX()

Returns the maximum value.

```sql
SELECT
    MAX(order_number)
FROM Orders;
```

### ORDER BY DESC

Sorts results from highest to lowest.

```sql
SELECT *
FROM Orders
ORDER BY order_number DESC;
```

### LIMIT

Restricts the number of rows returned.

```sql
SELECT *
FROM Orders
LIMIT 1;
```

### HAVING

Filters groups after aggregation.

```sql
SELECT
    customer_number,
    COUNT(*) AS total_orders
FROM Orders
GROUP BY customer_number
HAVING COUNT(*) > 1;
```

---

## 11. Difference Between WHERE and HAVING

This is an important SQL interview concept.

### WHERE

Filters individual records before grouping.

```sql
SELECT
    customer_number,
    COUNT(*)
FROM Orders
WHERE customer_number > 1
GROUP BY customer_number;
```

### HAVING

Filters groups after aggregation.

```sql
SELECT
    customer_number,
    COUNT(*)
FROM Orders
GROUP BY customer_number
HAVING COUNT(*) > 1;
```

Comparison:

| WHERE | HAVING |
|---|---|
| Filters individual rows | Filters groups |
| Applied before GROUP BY | Applied after GROUP BY |
| Normally used with row conditions | Commonly used with aggregate conditions |

---

## 12. Common Mistakes

### Mistake 1 – Forgetting GROUP BY

```sql
SELECT
    customer_number,
    COUNT(*)
FROM Orders;
```

This does not calculate the count separately for each customer.

Correct:

```sql
SELECT
    customer_number,
    COUNT(*)
FROM Orders
GROUP BY customer_number;
```

### Mistake 2 – Using WHERE with COUNT()

Incorrect:

```sql
SELECT customer_number
FROM Orders
WHERE COUNT(*) > 1
GROUP BY customer_number;
```

Aggregate functions cannot be used this way in WHERE.

Correct:

```sql
SELECT customer_number
FROM Orders
GROUP BY customer_number
HAVING COUNT(*) > 1;
```

### Mistake 3 – Using ASC instead of DESC

```sql
ORDER BY COUNT(*) ASC
```

This puts the customer with the fewest orders first.

We need the customer with the largest number of orders.

Correct:

```sql
ORDER BY COUNT(*) DESC
```

### Mistake 4 – Forgetting LIMIT

Without LIMIT, the query returns all customers sorted by order count.

The problem asks for only the customer with the largest number of orders.

### Mistake 5 – Confusing MAX(order_number) with maximum order count

```sql
SELECT MAX(order_number)
FROM Orders;
```

This finds the largest order ID, not the customer who placed the most orders.

We must count orders for each customer first.

---

## 13. Practice Questions

Use the same Orders table.

1. Find the total number of orders placed by each customer.
2. Find customers who placed more than one order.
3. Find the customer with the minimum number of orders.
4. Find the average number of orders per customer.
5. Find the maximum number of orders placed by any customer.
6. Find all customers who placed the same number of orders as customer 3.
7. Find the top two customers based on order count.
8. Find the total number of distinct customers who placed orders.

Try solving these using GROUP BY, COUNT(), HAVING and MAX().

---

## 14. Key Takeaways

1. GROUP BY creates one group for each customer.
2. COUNT() calculates the number of orders per customer.
3. ORDER BY DESC sorts customers by order count from highest to lowest.
4. LIMIT 1 returns the top customer.
5. MAX() can identify the highest order count using a subquery.
6. HAVING filters groups based on aggregate results.
7. CTEs help make complex queries easier to understand.

**Recommended approach:** Master GROUP BY + COUNT() + ORDER BY + LIMIT first. It is the simplest solution for this problem.

