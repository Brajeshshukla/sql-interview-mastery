# LeetCode 1204 – Last Person to Fit in the Bus

**Difficulty:** Medium  
**Topics:** Window Functions, SUM(), ORDER BY, CTE, Subqueries
GitHub Path: 06-LeetCode/Medium/1204-last-person-to-fit-in-the-bus.sql
## 1. Problem Statement

There is a queue of people waiting to board a bus.

The bus has a maximum weight capacity of **1000 kilograms**.

Each person has:
- A unique queue position.
- A name.
- A weight.

Write a SQL query to find the name of the last person who can board the bus without exceeding the maximum weight capacity.

Important conditions:

1. People board in increasing order of `turn`.
2. The cumulative weight must not exceed 1000 kg.
3. Return only the name of the last person who can board.

## 2. Table Structure

### Queue

| Column | Data type | Description |
|---|---|---|
| person_id | int | Unique person ID |
| person_name | varchar | Person's name |
| weight | int | Person's weight |
| turn | int | Boarding sequence |

**Primary key:** `person_id`

## 3. Sample Data

### Queue

| person_id | person_name | weight | turn |
|---:|---|---:|---:|
| 5 | Alice | 250 | 1 |
| 4 | Bob | 175 | 5 |
| 3 | Alex | 350 | 2 |
| 6 | John Cena | 400 | 3 |
| 1 | Winston | 500 | 6 |
| 2 | Marie | 200 | 4 |

## 4. Expected Output

| person_name |
|---|
| John Cena |

## 5. Recommended SQL Solution Using Window Function

```sql
SELECT
    person_name
FROM
(
    SELECT
        person_name,
        turn,
        SUM(weight) OVER (
            ORDER BY turn
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_weight
    FROM Queue
) q
WHERE cumulative_weight <= 1000
ORDER BY turn DESC
LIMIT 1;
```

## 6. Step-by-Step Explanation

### Step 1: Arrange people by boarding order

```sql
SELECT
    person_name,
    weight,
    turn
FROM Queue
ORDER BY turn;
```

Result:

| person_name | weight | turn |
|---|---:|---:|
| Alice | 250 | 1 |
| Alex | 350 | 2 |
| John Cena | 400 | 3 |
| Marie | 200 | 4 |
| Bob | 175 | 5 |
| Winston | 500 | 6 |

### Step 2: Calculate cumulative weight

```sql
SELECT
    person_name,
    weight,
    turn,
    SUM(weight) OVER (
        ORDER BY turn
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    ) AS cumulative_weight
FROM Queue;
```

Result:

| person_name | weight | turn | cumulative_weight |
|---|---:|---:|---:|
| Alice | 250 | 1 | 250 |
| Alex | 350 | 2 | 600 |
| John Cena | 400 | 3 | 1000 |
| Marie | 200 | 4 | 1200 |
| Bob | 175 | 5 | 1375 |
| Winston | 500 | 6 | 1875 |

### Step 3: Filter people within capacity

```sql
WHERE cumulative_weight <= 1000
```

Result:

| person_name | cumulative_weight |
|---|---:|
| Alice | 250 |
| Alex | 600 |
| John Cena | 1000 |

### Step 4: Find the last person

```sql
ORDER BY turn DESC
LIMIT 1;
```

Final answer: **John Cena**

## 7. Alternative SQL Solution Using CTE

```sql
WITH bus_queue AS
(
    SELECT
        person_name,
        turn,
        SUM(weight) OVER (
            ORDER BY turn
        ) AS cumulative_weight
    FROM Queue
)
SELECT
    person_name
FROM bus_queue
WHERE cumulative_weight <= 1000
ORDER BY turn DESC
LIMIT 1;
```

The CTE makes the query easier to read by separating cumulative weight calculation from the final filtering.

## 8. Alternative SQL Solution Using Correlated Subquery

```sql
SELECT
    q1.person_name
FROM Queue q1
WHERE
(
    SELECT SUM(q2.weight)
    FROM Queue q2
    WHERE q2.turn <= q1.turn
) <= 1000
ORDER BY q1.turn DESC
LIMIT 1;
```

For each person, the correlated subquery calculates the total weight of everyone up to that person's queue position.

## 9. Important SQL Concepts

| Concept | Purpose |
|---|---|
| SUM() OVER() | Calculates cumulative weight |
| ORDER BY | Maintains boarding sequence |
| ROWS BETWEEN | Defines the running total window |
| CTE | Separates calculation and filtering |
| Subquery | Provides an alternative cumulative calculation |
| LIMIT 1 | Returns only the last eligible person |

## 10. Common Mistakes

1. Calculating total weight without ordering by `turn`.
2. Using individual weight instead of cumulative weight.
3. Using `< 1000` instead of `<= 1000`.
4. Forgetting to select the last eligible person.
5. Filtering cumulative weight before calculating the window function.
6. Ordering by person_id instead of turn.

## 11. Practice Questions

1. Find the cumulative weight of every person in the queue.
2. Find the first person who causes the bus capacity to exceed 1000 kg.
3. Calculate the maximum number of people who can board.
4. Find the last person who can board if the capacity is 1200 kg.
5. Solve the same problem using a correlated subquery.

## 12. Key Takeaway

This problem teaches an important SQL pattern:

**ORDER BY → Running SUM → Filter → Find last eligible record**

Running totals are widely used in banking transactions, account balances, payment processing, financial limits and cumulative business reporting.