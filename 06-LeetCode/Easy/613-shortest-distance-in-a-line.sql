# LeetCode 613 – Shortest Distance in a Line

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Easy/613-shortest-distance-in-a-line.sql`  


---

## 1. Problem Understanding

We are given a table named `Point` containing points on a straight line.

Each point has an integer coordinate `x`.

Our task is to find the **shortest distance between any two different points**.

The distance between two points is calculated as:

`ABS(x1 - x2)`

We need to return the minimum distance.

## 2. Table Structure

**Table: Point**

| Column | Data Type | Description |
|---|---|---|
| x | INT | Coordinate of a point; primary key |

Each `x` value is unique.

## 3. Sample Data

| x |
|---:|
| -1 |
| 0 |
| 2 |

## 4. Expected Output

| shortest |
|---:|
| 1 |

**Explanation:**

Calculate the distance between every pair of points:

| Point 1 | Point 2 | Distance |
|---:|---:|---:|
| -1 | 0 | 1 |
| -1 | 2 | 3 |
| 0 | 2 | 2 |

The minimum distance is `1`.

Therefore, the expected output is:

`shortest = 1`

## 5. Understand the Logic Before Writing SQL

We need to compare each point with every other point.

For example:

- Point -1 compared with point 0 gives distance 1.
- Point -1 compared with point 2 gives distance 3.
- Point 0 compared with point 2 gives distance 2.

To compare rows from the same table, we can use a **SELF JOIN**.

We can then use `MIN()` to find the smallest distance.

## 6. Recommended SQL Solution

```sql
SELECT
    MIN(p2.x - p1.x) AS shortest
FROM Point p1
JOIN Point p2
    ON p1.x < p2.x;
```

## 7. Step-by-Step Explanation

### Step 1: Understand the SELF JOIN

```sql
FROM Point p1
JOIN Point p2
    ON p1.x < p2.x
```

We are joining the `Point` table with itself.

- `p1` represents the first point.
- `p2` represents the second point.

The condition `p1.x < p2.x` ensures that we compare each pair only once.

For example, we compare (-1, 0), but we do not separately compare (0, -1).

### Step 2: Calculate the Distance

```sql
p2.x - p1.x
```

Because the join condition guarantees that `p2.x` is greater than `p1.x`, subtraction gives a positive distance.

### Step 3: Find the Minimum Distance

```sql
MIN(p2.x - p1.x)
```

`MIN()` returns the smallest distance calculated across all pairs.

### Step 4: Final Result

| p1.x | p2.x | Distance |
|---:|---:|---:|
| -1 | 0 | 1 |
| -1 | 2 | 3 |
| 0 | 2 | 2 |

`MIN(1, 3, 2) = 1`

Final output:

| shortest |
|---:|
| 1 |

## 8. Alternative SQL Solution – Using ABS()

We can also calculate the absolute difference between all different pairs.

```sql
SELECT
    MIN(ABS(p1.x - p2.x)) AS shortest
FROM Point p1
JOIN Point p2
    ON p1.x <> p2.x;
```

**How is this different?**

- `<>` compares every different pair, including reverse pairs.
- `ABS()` ensures the distance is positive.
- `MIN()` returns the shortest distance.

For example, (-1, 0) and (0, -1) both produce distance 1.

The recommended solution avoids generating these duplicate pairs.

## 9. Advanced Alternative – Using LEAD()

In a sorted one-dimensional set of points, the shortest distance must be between two neighbouring points.

We can use the `LEAD()` window function to access the next coordinate.

```sql
WITH ordered_points AS
(
    SELECT
        x,
        LEAD(x) OVER (ORDER BY x) AS next_x
    FROM Point
)
SELECT
    MIN(next_x - x) AS shortest
FROM ordered_points
WHERE next_x IS NOT NULL;
```

**Explanation:**

1. `ORDER BY x` sorts the points.
2. `LEAD(x)` retrieves the next point's coordinate.
3. `next_x - x` calculates the distance between neighbouring points.
4. `MIN()` finds the smallest distance.
5. `WHERE next_x IS NOT NULL` excludes the final point, which has no next point.

This approach is useful for understanding window functions.

## 10. Common Mistakes

**Mistake 1: Forgetting to exclude the same point**

Incorrect:

```sql
ON p1.x = p2.x
```

This compares a point with itself and produces a distance of zero.

**Mistake 2: Using MAX() instead of MIN()**

We need the shortest distance, so we must use `MIN()`.

**Mistake 3: Forgetting ABS() in the all-pairs approach**

If we use `<>`, the subtraction can produce negative values. Use `ABS()` to calculate positive distances.

**Mistake 4: Using p1.x < p2.x with ABS() unnecessarily**

When `p1.x < p2.x`, `p2.x - p1.x` is already positive.

## 11. SQL Concepts Learned

1. SELF JOIN
2. Table aliases
3. MIN() aggregate function
4. ABS() mathematical function
5. Comparison operators (`<`, `<>`)
6. LEAD() window function
7. Common Table Expressions (CTE)

## 12. Practical Data Engineering Example

Imagine a banking system storing transaction amounts or price points in a table.

We may need to identify the smallest difference between two recorded values.

The same SQL pattern can help compare values within a dataset and identify the closest pair.

## 13. Practice Questions

1. Find the maximum distance between any two points.
2. Find the shortest distance between positive points only.
3. Find all pairs of points whose distance is less than 3.
4. Display all pairs along with their calculated distances.
5. Find the two points that have the shortest distance.

## 14. Final Takeaways

- SELF JOIN allows us to compare rows within the same table.
- `MIN()` identifies the smallest calculated distance.
- `p1.x < p2.x` avoids duplicate reverse pairs.
- `LEAD()` can simplify comparisons between neighbouring sorted values.

**Recommended solution:** SELF JOIN with `p1.x < p2.x`.



