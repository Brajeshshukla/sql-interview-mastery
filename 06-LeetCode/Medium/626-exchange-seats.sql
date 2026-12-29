# LeetCode 626 – Exchange Seats

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Medium/626-exchange-seats.sql`  
---

## 1. Problem Understanding

You are given a table named `Seat` containing students and their seat IDs.

Students are sitting in consecutive seats.

The task is to **swap the seat IDs of every two consecutive students**.

If the total number of students is odd, the last student keeps their original seat.

Finally, return the result ordered by `id`.

## 2. Table Structure

**Table: Seat**

| Column | Data Type | Description |
|---|---|---|
| id | INT | Unique seat ID |
| student | VARCHAR | Student's name |

`id` is the primary key.

## 3. Sample Data

| id | student |
|---:|---|
| 1 | Abbot |
| 2 | Doris |
| 3 | Emerson |
| 4 | Green |
| 5 | Jeames |

## 4. Expected Output

| id | student |
|---:|---|
| 1 | Doris |
| 2 | Abbot |
| 3 | Green |
| 4 | Emerson |
| 5 | Jeames |

**Explanation:**

- Abbot and Doris exchange seats.
- Emerson and Green exchange seats.
- Jeames remains in seat 5 because there is no sixth student.

## 5. Understand the Logic Before Writing SQL

We need to change the student associated with each seat.

The rules are:

| Original ID | New student |
|---:|---|
| 1 | Student from ID 2 |
| 2 | Student from ID 1 |
| 3 | Student from ID 4 |
| 4 | Student from ID 3 |
| 5 | Student from ID 5 |

We can solve this using a `CASE` expression.

The important question is:

**How do we identify the next or previous seat?**

- If `id` is odd and another seat exists, retrieve the student from `id + 1`.
- If `id` is even, retrieve the student from `id - 1`.
- If the last ID is odd, keep the original student.

## 6. Recommended SQL Solution

```sql
SELECT
    id,
    CASE
        WHEN MOD(id, 2) = 1
             AND id < (SELECT MAX(id) FROM Seat)
        THEN LEAD(student) OVER (ORDER BY id)

        WHEN MOD(id, 2) = 0
        THEN LAG(student) OVER (ORDER BY id)

        ELSE student
    END AS student
FROM Seat
ORDER BY id;
```

## 7. Step-by-Step Explanation

### Step 1: Identify odd and even IDs

```sql
MOD(id, 2)
```

`MOD()` returns the remainder after division.

| id | MOD(id, 2) | Type |
|---:|---:|---|
| 1 | 1 | Odd |
| 2 | 0 | Even |
| 3 | 1 | Odd |
| 4 | 0 | Even |
| 5 | 1 | Odd |

### Step 2: Find the next student's name

```sql
LEAD(student) OVER (ORDER BY id)
```

`LEAD()` retrieves the student from the next row.

| id | student | LEAD(student) |
|---:|---|---|
| 1 | Abbot | Doris |
| 2 | Doris | Emerson |
| 3 | Emerson | Green |
| 4 | Green | Jeames |
| 5 | Jeames | NULL |

For odd IDs, we use the next student's name.

### Step 3: Find the previous student's name

```sql
LAG(student) OVER (ORDER BY id)
```

`LAG()` retrieves the student from the previous row.

| id | student | LAG(student) |
|---:|---|---|
| 1 | Abbot | NULL |
| 2 | Doris | Abbot |
| 3 | Emerson | Doris |
| 4 | Green | Emerson |
| 5 | Jeames | Green |

For even IDs, we use the previous student's name.

### Step 4: Handle the last odd student

```sql
id < (SELECT MAX(id) FROM Seat)
```

This condition ensures that an odd ID is swapped only when another seat exists.

For ID 5:

- `MOD(5,2) = 1`
- `5 < 5` is false.
- Therefore, the `ELSE student` condition keeps Jeames in seat 5.

### Step 5: Final Result

| id | Original student | Final student |
|---:|---|---|
| 1 | Abbot | Doris |
| 2 | Doris | Abbot |
| 3 | Emerson | Green |
| 4 | Green | Emerson |
| 5 | Jeames | Jeames |

## 8. Alternative SQL Solution – Using CASE and ID Arithmetic

This is another useful approach. It directly joins the table to the seat that should supply the new student.

```sql
SELECT
    s1.id,
    CASE
        WHEN MOD(s1.id, 2) = 1
             AND s1.id < (SELECT MAX(id) FROM Seat)
        THEN s2.student

        WHEN MOD(s1.id, 2) = 0
        THEN s2.student

        ELSE s1.student
    END AS student
FROM Seat s1
LEFT JOIN Seat s2
    ON s2.id = CASE
                   WHEN MOD(s1.id, 2) = 1 THEN s1.id + 1
                   ELSE s1.id - 1
               END
ORDER BY s1.id;
```

**Logic:**

- Odd ID: join to the next ID.
- Even ID: join to the previous ID.
- Last odd ID: retain the original student.

## 9. Common Mistakes

**Mistake 1: Forgetting the last odd student**

If we always use `LEAD()` for odd IDs, the final odd student's next row will be NULL.

**Mistake 2: Confusing LAG() and LEAD()**

- `LAG()` retrieves a previous row.
- `LEAD()` retrieves a following row.

**Mistake 3: Forgetting ORDER BY inside the window function**

The window function needs `ORDER BY id` to establish the correct row sequence.

**Mistake 4: Forgetting the final ORDER BY**

The output must be sorted by seat ID.

## 10. SQL Concepts Learned

1. CASE expression
2. MOD() function
3. LEAD() window function
4. LAG() window function
5. MAX() aggregate function
6. Scalar subquery
7. SELF JOIN
8. LEFT JOIN
9. ORDER BY

## 11. Practical Data Engineering Example

Consider a banking application that maintains customer service counters.

Sometimes, two consecutive customer assignments need to be exchanged while retaining the counter numbers.

The same SQL logic can be used to transform assignment records without physically updating the original table.

## 12. Practice Questions

1. Exchange every three consecutive student assignments.
2. Exchange only odd-numbered seat assignments.
3. Exchange students only when both seat IDs exist.
4. Display original and exchanged student names in separate columns.
5. Solve the same problem using only SELF JOIN without window functions.

## 13. Final Takeaways

- `LEAD()` retrieves the next row.
- `LAG()` retrieves the previous row.
- `MOD()` identifies odd and even seat IDs.
- `CASE` applies different swapping rules.
- The last student remains unchanged when the number of students is odd.

