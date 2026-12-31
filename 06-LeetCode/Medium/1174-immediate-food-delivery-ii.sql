# LeetCode 1174 – Immediate Food Delivery II

**Difficulty:** Medium  
**Topics:** GROUP BY, MIN(), CASE, Conditional Aggregation, ROUND(), Subqueries
GitHub Path: 06-LeetCode/Medium/1174-immediate-food-delivery-ii.sql
## 1. Problem Statement

A delivery is called **immediate** if the customer's preferred delivery date is the same as the order date. Otherwise, it is called **scheduled**.

Write a SQL query to find the percentage of immediate orders in the first orders of all customers.

The first order of a customer is the order with the earliest `order_date`.

Calculate the percentage of customers whose first order was immediate.

Round the result to 2 decimal places.

## 2. Table Structure

### Delivery

| Column | Data type | Description |
|---|---|---|
| delivery_id | int | Unique delivery ID |
| customer_id | int | Customer ID |
| order_date | date | Date order was placed |
| customer_pref_delivery_date | date | Preferred delivery date |

**Primary key:** `delivery_id`

## 3. Sample Data

### Delivery

| delivery_id | customer_id | order_date | customer_pref_delivery_date |
|---:|---:|---|---|
| 1 | 1 | 2019-08-01 | 2019-08-02 |
| 2 | 2 | 2019-08-02 | 2019-08-02 |
| 3 | 1 | 2019-08-11 | 2019-08-11 |
| 4 | 3 | 2019-08-24 | 2019-08-26 |
| 5 | 3 | 2019-08-21 | 2019-08-22 |
| 6 | 2 | 2019-08-11 | 2019-08-13 |
| 7 | 4 | 2019-08-09 | 2019-08-09 |

## 4. Expected Output

| immediate_percentage |
|---:|
| 50.00 |

## 5. Recommended SQL Solution

```sql
SELECT
    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN order_date = customer_pref_delivery_date
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS immediate_percentage
FROM Delivery
WHERE (customer_id, order_date) IN
(
    SELECT
        customer_id,
        MIN(order_date)
    FROM Delivery
    GROUP BY customer_id
);
```

## 6. Step-by-Step Explanation

### Step 1: Find the first order date for each customer

```sql
SELECT
    customer_id,
    MIN(order_date) AS first_order_date
FROM Delivery
GROUP BY customer_id;
```

Result:

| customer_id | first_order_date |
|---:|---|
| 1 | 2019-08-01 |
| 2 | 2019-08-02 |
| 3 | 2019-08-21 |
| 4 | 2019-08-09 |

`MIN(order_date)` identifies the earliest order date for every customer.

### Step 2: Retrieve the first order records

```sql
SELECT *
FROM Delivery
WHERE (customer_id, order_date) IN
(
    SELECT
        customer_id,
        MIN(order_date)
    FROM Delivery
    GROUP BY customer_id
);
```

Result:

| customer_id | order_date | customer_pref_delivery_date |
|---:|---|---|
| 1 | 2019-08-01 | 2019-08-02 |
| 2 | 2019-08-02 | 2019-08-02 |
| 3 | 2019-08-21 | 2019-08-22 |
| 4 | 2019-08-09 | 2019-08-09 |

### Step 3: Identify immediate orders

```sql
CASE
    WHEN order_date = customer_pref_delivery_date
    THEN 1
    ELSE 0
END
```

Result:

| customer_id | First order type |
|---:|---|
| 1 | Scheduled |
| 2 | Immediate |
| 3 | Scheduled |
| 4 | Immediate |

Immediate first orders = 2

Total customers = 4

### Step 4: Calculate the percentage

Formula:

`Immediate percentage = (Immediate first orders / Total first orders) × 100`

`= (2 / 4) × 100 = 50.00`

## 7. Alternative SQL Solution Using CTE

```sql
WITH first_orders AS
(
    SELECT
        customer_id,
        order_date,
        customer_pref_delivery_date,
        ROW_NUMBER() OVER
        (
            PARTITION BY customer_id
            ORDER BY order_date
        ) AS rn
    FROM Delivery
)
SELECT
    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN order_date = customer_pref_delivery_date
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS immediate_percentage
FROM first_orders
WHERE rn = 1;
```

**Explanation:**

- `PARTITION BY customer_id` creates a separate group for every customer.
- `ORDER BY order_date` sorts orders from earliest to latest.
- `ROW_NUMBER()` assigns 1 to the earliest order.
- `WHERE rn = 1` selects the first order of every customer.

## 8. Alternative SQL Solution Using Conditional Aggregation

```sql
SELECT
    ROUND(
        AVG(
            CASE
                WHEN order_date = customer_pref_delivery_date
                THEN 100.0
                ELSE 0.0
            END
        ),
        2
    ) AS immediate_percentage
FROM Delivery
WHERE (customer_id, order_date) IN
(
    SELECT
        customer_id,
        MIN(order_date)
    FROM Delivery
    GROUP BY customer_id
);
```

Here, `AVG()` calculates the percentage because immediate orders contribute 100 and scheduled orders contribute 0.

## 9. Important SQL Concepts

| Concept | Purpose |
|---|---|
| MIN() | Finds the first order date |
| GROUP BY | Groups orders by customer |
| CASE | Identifies immediate orders |
| ROW_NUMBER() | Ranks customer orders |
| CTE | Organizes query logic |
| SUM() | Counts immediate first orders |
| AVG() | Calculates percentage using 0 and 100 |
| ROUND() | Rounds the final percentage |

## 10. Common Mistakes

1. Considering all orders instead of only the first order of each customer.
2. Using MAX(order_date) instead of MIN(order_date).
3. Comparing the wrong date columns.
4. Forgetting to multiply by 100.
5. Using integer division.
6. Not considering customers with scheduled first orders.

## 11. Practice Questions

1. Find the first order date for each customer.
2. Find customers whose first order was immediate.
3. Calculate the percentage of scheduled first orders.
4. Find customers who have placed more than two orders.
5. Calculate the immediate delivery percentage for all orders, not just first orders.

## 12. Key Takeaway

This problem teaches an important analytical SQL pattern:

**Find first record → Filter first records → Apply conditional aggregation → Calculate percentage**

This is widely used in customer onboarding analytics, first-transaction analysis, banking customer behaviour and business KPI reporting.