# LeetCode 603 – Consecutive Available Seats

**Difficulty:** Easy  
**Topics:** Self JOIN, DISTINCT, ABS(), WHERE, EXISTS, LAG(), LEAD()

---Complete File Path: 06-LeetCode/Easy/603-consecutive-available-seats.sql

## 1. Problem Understanding

Several friends want to reserve consecutive available seats in a cinema.

We have a table called `Cinema` that stores seat numbers and their availability.

Our task is to find all seats that belong to a consecutive group of available seats.

A seat is considered:
- Available when `free = 1`.
- Occupied when `free = 0`.

Two seats are consecutive when their `seat_id` values differ by exactly 1.

For example:

- Seat 1 and Seat 2 are consecutive.
- Seat 2 and Seat 3 are consecutive.
- Seat 3 and Seat 4 are consecutive.

**Important requirement:**

We must return every available seat that has at least one immediately adjacent available seat.

For example, if seats 3, 4 and 5 are all available, all three seat IDs must be returned.

We should not return:
- Occupied seats.
- Available seats without an available neighbouring seat.

---

## 2. Table Structure

### Cinema

| Column | Data Type | Description |
|---|---|---|
| seat_id | INT | Unique seat ID |
| free | BOOLEAN | 1 = Available, 0 = Occupied |

The `seat_id` column is the primary key and is auto-incremented.

Each row represents one cinema seat.

---

## 3. Sample Data

Let's understand the problem using the following data.

| seat_id | free |
|---:|---:|
| 1 | 1 |
| 2 | 0 |
| 3 | 1 |
| 4 | 1 |
| 5 | 1 |

### Understand the seating arrangement

| Seat ID | Availability |
|---:|---|
| 1 | Available |
| 2 | Occupied |
| 3 | Available |
| 4 | Available |
| 5 | Available |

Let's analyse the seats one by one.

**Seat 1**

Seat 1 is available, but Seat 2 is occupied.

Therefore, Seat 1 should not be returned.

**Seat 2**

Seat 2 is occupied.

Therefore, Seat 2 should not be returned.

**Seat 3**

Seat 3 is available and Seat 4 is also available.

Therefore, Seat 3 should be returned.

**Seat 4**

Seat 4 is available. Both Seat 3 and Seat 5 are available.

Therefore, Seat 4 should be returned.

**Seat 5**

Seat 5 is available and Seat 4 is also available.

Therefore, Seat 5 should be returned.

---

## 4. Expected Output

| seat_id |
|---:|
| 3 |
| 4 |
| 5 |

**Explanation:**

Seats 3, 4 and 5 form a consecutive group of available seats.

All three seats have at least one available adjacent seat.

Therefore, the expected output contains seat IDs 3, 4 and 5 in ascending order.

---

## 5. Let's Understand the SQL Logic Before Writing the Query

The main challenge is:

**How can we identify whether an available seat has another available seat immediately before or after it?**

For example, consider Seat 4.

We need to check:

- Is Seat 3 available?
- Is Seat 5 available?

If either neighbouring seat is available, Seat 4 qualifies.

We can solve this problem using a Self JOIN.

### Understanding Self JOIN

A Self JOIN means joining a table with itself.

Here, we need to compare one seat with another seat from the same Cinema table.

We create two aliases:

- `c1` represents the current seat.
- `c2` represents the neighbouring seat.

We need to identify rows where the difference between the two seat IDs is exactly 1.

For example:

| c1.seat_id | c2.seat_id |
|---:|---:|
| 1 | 2 |
| 2 | 1 |
| 2 | 3 |
| 3 | 2 |
| 3 | 4 |
| 4 | 3 |
| 4 | 5 |
| 5 | 4 |

These are the possible adjacent seat combinations.

---

## 6. Recommended SQL Solution

```sql
SELECT DISTINCT
    c1.seat_id
FROM Cinema c1
JOIN Cinema c2
    ON ABS(c1.seat_id - c2.seat_id) = 1
WHERE
    c1.free = 1
    AND c2.free = 1
ORDER BY c1.seat_id;
```

This is the recommended Self JOIN solution.

---

## 7. Step-by-Step Query Explanation

Let's understand every part of the query.

### Step 1: Join the Cinema table with itself

```sql
FROM Cinema c1
JOIN Cinema c2
```

We are joining the same table twice.

- `c1` represents the first seat.
- `c2` represents the neighbouring seat.

Both aliases refer to the same physical table.

This allows us to compare different rows from the same table.

### Step 2: Identify adjacent seats

```sql
ON ABS(c1.seat_id - c2.seat_id) = 1
```

`ABS()` is an SQL function that returns the absolute value of a number.

Let's understand it with examples:

```sql
ABS(3 - 4) = 1

ABS(4 - 3) = 1

ABS(3 - 5) = 2
```

We need seat IDs whose difference is exactly 1.

Therefore:

```sql
ABS(c1.seat_id - c2.seat_id) = 1
```

identifies seats immediately next to each other.

### Step 3: Check whether both seats are available

```sql
WHERE
    c1.free = 1
    AND c2.free = 1
```

Both seats must be available.

Let's evaluate the adjacent combinations.

| c1.seat_id | c2.seat_id | c1.free | c2.free | Result |
|---:|---:|---:|---:|---|
| 1 | 2 | 1 | 0 | Excluded |
| 2 | 1 | 0 | 1 | Excluded |
| 2 | 3 | 0 | 1 | Excluded |
| 3 | 2 | 1 | 0 | Excluded |
| 3 | 4 | 1 | 1 | Included |
| 4 | 3 | 1 | 1 | Included |
| 4 | 5 | 1 | 1 | Included |
| 5 | 4 | 1 | 1 | Included |

After applying the WHERE condition, the intermediate result is:

| c1.seat_id | c2.seat_id |
|---:|---:|
| 3 | 4 |
| 4 | 3 |
| 4 | 5 |
| 5 | 4 |

### Step 4: Select the current seat ID

```sql
SELECT c1.seat_id
```

We only need the current seat ID, not the neighbouring seat ID.

The result becomes:

| seat_id |
|---:|
| 3 |
| 4 |
| 4 |
| 5 |

Notice that Seat 4 appears twice.

Why?

Because Seat 4 has two available neighbours:

- Seat 3
- Seat 5

### Step 5: Remove duplicate seat IDs

```sql
SELECT DISTINCT c1.seat_id
```

`DISTINCT` removes duplicate values.

Before DISTINCT:

| seat_id |
|---:|
| 3 |
| 4 |
| 4 |
| 5 |

After DISTINCT:

| seat_id |
|---:|
| 3 |
| 4 |
| 5 |

### Step 6: Sort the output

```sql
ORDER BY c1.seat_id;
```

This sorts seat IDs in ascending order.

Final result:

| seat_id |
|---:|
| 3 |
| 4 |
| 5 |

---

## 8. Alternative Solution Using OR Conditions

We can also write the Self JOIN without using ABS().

```sql
SELECT DISTINCT
    c1.seat_id
FROM Cinema c1
JOIN Cinema c2
    ON (
        c1.seat_id = c2.seat_id + 1
        OR
        c1.seat_id = c2.seat_id - 1
    )
WHERE
    c1.free = 1
    AND c2.free = 1
ORDER BY c1.seat_id;
```

### Understanding the conditions

First condition:

```sql
c1.seat_id = c2.seat_id + 1
```

Checks whether `c1` is the next seat after `c2`.

Second condition:

```sql
c1.seat_id = c2.seat_id - 1
```

Checks whether `c1` is the previous seat before `c2`.

The OR operator allows either condition to be true.

Both conditions together identify adjacent seats.

This query produces the same result as the recommended solution.

---

## 9. Alternative Solution Using EXISTS

We can also solve this problem using EXISTS.

```sql
SELECT
    c1.seat_id
FROM Cinema c1
WHERE
    c1.free = 1
    AND
    (
        EXISTS
        (
            SELECT 1
            FROM Cinema c2
            WHERE c2.seat_id = c1.seat_id - 1
              AND c2.free = 1
        )
        OR
        EXISTS
        (
            SELECT 1
            FROM Cinema c3
            WHERE c3.seat_id = c1.seat_id + 1
              AND c3.free = 1
        )
    )
ORDER BY c1.seat_id;
```

### How does EXISTS work?

For every available seat, we check two possibilities.

**First EXISTS:**

```sql
WHERE c2.seat_id = c1.seat_id - 1
  AND c2.free = 1
```

Checks whether the previous seat exists and is available.

**Second EXISTS:**

```sql
WHERE c3.seat_id = c1.seat_id + 1
  AND c3.free = 1
```

Checks whether the next seat exists and is available.

The OR condition means that at least one neighbouring seat must be available.

If either EXISTS returns TRUE, the current seat is included.

### Why don't we need DISTINCT here?

EXISTS checks whether a matching row exists. It does not generate multiple copies of the current seat.

Therefore, DISTINCT is not required.

---

## 10. Alternative Solution Using Window Functions

We can also solve this problem using LAG() and LEAD().

These are important SQL window functions.

### Understanding LAG()

`LAG()` accesses a value from a previous row.

### Understanding LEAD()

`LEAD()` accesses a value from a following row.

For this problem:

- LAG(free) checks the previous seat's availability.
- LEAD(free) checks the next seat's availability.

SQL solution:

```sql
WITH seat_status AS
(
    SELECT
        seat_id,
        free,
        LAG(free) OVER (ORDER BY seat_id) AS previous_free,
        LEAD(free) OVER (ORDER BY seat_id) AS next_free
    FROM Cinema
)
SELECT seat_id
FROM seat_status
WHERE
    free = 1
    AND
    (
        previous_free = 1
        OR next_free = 1
    )
ORDER BY seat_id;
```

### Step 1: Calculate previous seat availability

```sql
LAG(free) OVER (ORDER BY seat_id) AS previous_free
```

This returns the free value from the previous row.

### Step 2: Calculate next seat availability

```sql
LEAD(free) OVER (ORDER BY seat_id) AS next_free
```

This returns the free value from the next row.

### Step 3: Understand the intermediate result

For our sample data:

| seat_id | free | previous_free | next_free |
|---:|---:|---:|---:|
| 1 | 1 | NULL | 0 |
| 2 | 0 | 1 | 1 |
| 3 | 1 | 0 | 1 |
| 4 | 1 | 1 | 1 |
| 5 | 1 | 1 | NULL |

### Step 4: Apply the filtering condition

```sql
WHERE
    free = 1
    AND
    (
        previous_free = 1
        OR next_free = 1
    )
```

This ensures:
- The current seat is available.
- At least one neighbouring seat is available.

Final output:

| seat_id |
|---:|
| 3 |
| 4 |
| 5 |

---

## 11. Common Mistakes

### Mistake 1: Checking only the next seat

```sql
SELECT c1.seat_id
FROM Cinema c1
JOIN Cinema c2
    ON c1.seat_id = c2.seat_id + 1
WHERE c1.free = 1
  AND c2.free = 1;
```

This checks only one direction.

It may miss seats whose available neighbour is on the other side.

We must check both previous and next seats.

### Mistake 2: Checking only the current seat

```sql
WHERE c1.free = 1
```

This returns every available seat, even if it has no available neighbour.

We must also check the adjacent seat.

### Mistake 3: Forgetting DISTINCT

In the Self JOIN solution, a seat can match both its previous and next available seats.

For example, Seat 4 matches Seat 3 and Seat 5.

Without DISTINCT, Seat 4 may appear twice.

### Mistake 4: Using an incorrect adjacency condition

```sql
ABS(c1.seat_id - c2.seat_id) <= 1
```

This also allows a seat to match itself because the difference is zero.

Correct condition:

```sql
ABS(c1.seat_id - c2.seat_id) = 1
```

### Mistake 5: Forgetting to check both seats

Both the current seat and its neighbouring seat must be available.

```sql
c1.free = 1
AND c2.free = 1
```

---

## 12. Important SQL Concepts Learned

| SQL Concept | What We Learned |
|---|---|
| Self JOIN | Joining a table with itself |
| Table aliases | Using different names for the same table |
| ABS() | Calculating absolute differences |
| WHERE | Filtering records |
| AND | Checking multiple conditions |
| OR | Checking either neighbouring condition |
| DISTINCT | Removing duplicate records |
| EXISTS | Checking whether a matching row exists |
| LAG() | Accessing a previous row |
| LEAD() | Accessing a following row |
| CTE | Organising SQL into logical steps |
| ORDER BY | Sorting the result |

---

## 13. Practical Data Engineering Example

Imagine a banking application that manages numbered service counters.

Each counter has an availability status.

| counter_id | available |
|---:|---:|
| 101 | 1 |
| 102 | 1 |
| 103 | 0 |
| 104 | 1 |
| 105 | 1 |

Suppose we want to identify available counters that have at least one adjacent available counter.

The same Self JOIN approach can be applied.

This pattern is useful in:

- Cinema seat allocation.
- Parking slot management.
- Service counter allocation.
- Resource scheduling.
- Consecutive sequence analysis.

---

## 14. Practice Questions

Try these without looking at the solution.

1. Find available seats that have both previous and next seats available.
2. Find available seats that do not have any available adjacent seat.
3. Find groups of three or more consecutive available seats.
4. Find the longest sequence of consecutive available seats.
5. Solve this problem using LAG() and LEAD().

---

## 15. Final Takeaways

The most important learning from this problem is:

**A Self JOIN allows us to compare records within the same table.**

For consecutive seat problems, we can compare seat IDs using:

```sql
ABS(c1.seat_id - c2.seat_id) = 1
```

We also learned:

- DISTINCT removes duplicate records created by multiple matches.
- EXISTS checks whether a neighbouring available seat exists.
- LAG() and LEAD() access previous and next rows.
- A CTE helps organise complex SQL logic.



