# LeetCode 610 – Triangle Judgement

**Difficulty:** Easy


**Complete File Path:** `06-LeetCode/Easy/610-triangle-judgement.sql`

## 1. Problem Understanding

We have a table called `Triangle` containing three side lengths: `x`, `y` and `z`.

Our task is to determine whether the three given side lengths can form a valid triangle.

We need to return all three side lengths along with a new column called `triangle`.

The `triangle` column should contain:

- `Yes` if the three sides can form a valid triangle.
- `No` if the three sides cannot form a valid triangle.

### Important Triangle Rule

A triangle is valid only when the sum of any two sides is greater than the third side.

We need to check all three conditions:

1. x + y > z
2. x + z > y
3. y + z > x

All three conditions must be TRUE.

If even one condition fails, the three sides cannot form a valid triangle.

---

## 2. Table Structure

### Triangle

| Column | Data Type | Description |
|---|---|---|
| x | INT | First side length |
| y | INT | Second side length |
| z | INT | Third side length |

The combination of these columns represents one set of three side lengths.

---

## 3. Sample Data

| x | y | z |
|---:|---:|---:|
| 13 | 15 | 30 |
| 10 | 20 | 15 |

Let's evaluate each row.

### Row 1: 13, 15, 30

Check the triangle conditions:

Condition 1:

13 + 15 > 30

28 > 30 → FALSE

Since the first condition fails, these sides cannot form a valid triangle.

Result: No.

### Row 2: 10, 20, 15

Check the triangle conditions:

Condition 1:

10 + 20 > 15

30 > 15 → TRUE

Condition 2:

10 + 15 > 20

25 > 20 → TRUE

Condition 3:

20 + 15 > 10

35 > 10 → TRUE

All three conditions are TRUE.

Result: Yes.

---

## 4. Expected Output

| x | y | z | triangle |
|---:|---:|---:|---|
| 13 | 15 | 30 | No |
| 10 | 20 | 15 | Yes |

**Explanation:**

- The first row does not satisfy the triangle inequality rule.
- The second row satisfies all three triangle conditions.

---

## 5. Let's Understand the SQL Logic Before Writing the Query

The main question is:

**How can we check three conditions for every row and return Yes or No?**

We can use the SQL `CASE WHEN` expression.

### Understanding CASE WHEN

`CASE WHEN` is used to implement conditional logic in SQL.

Basic syntax:

```sql
CASE
    WHEN condition THEN result
    ELSE alternative_result
END
```

For this problem:

- If all three triangle conditions are TRUE, return `Yes`.
- Otherwise, return `No`.

We need to combine all three conditions using the `AND` operator.

Why AND?

Because all three conditions must be satisfied.

---

## 6. Recommended SQL Solution

```sql
SELECT
    x,
    y,
    z,
    CASE
        WHEN x + y > z
         AND x + z > y
         AND y + z > x
        THEN 'Yes'
        ELSE 'No'
    END AS triangle
FROM Triangle;
```

---

## 7. Step-by-Step Query Explanation

### Step 1: Select the three sides

```sql
SELECT
    x,
    y,
    z
FROM Triangle;
```

This retrieves all three side lengths from the Triangle table.

### Step 2: Start the CASE expression

```sql
CASE
    WHEN condition THEN result
    ELSE alternative_result
END
```

This evaluates the specified condition for each row.

### Step 3: Check the first triangle condition

```sql
x + y > z
```

The sum of the first two sides must be greater than the third side.

For row 2:

10 + 20 > 15

30 > 15 → TRUE

### Step 4: Check the second triangle condition

```sql
x + z > y
```

For row 2:

10 + 15 > 20

25 > 20 → TRUE

### Step 5: Check the third triangle condition

```sql
y + z > x
```

For row 2:

20 + 15 > 10

35 > 10 → TRUE

### Step 6: Combine conditions using AND

```sql
WHEN x + y > z
 AND x + z > y
 AND y + z > x
```

All three conditions must be TRUE.

If all conditions are satisfied:

```sql
THEN 'Yes'
```

Otherwise:

```sql
ELSE 'No'
```

### Step 7: Assign the output column name

```sql
END AS triangle
```

This creates a calculated column named `triangle`.

---

## 8. Understanding the Intermediate Results

Let's evaluate each row.

| x | y | z | x+y>z | x+z>y | y+z>x | Result |
|---:|---:|---:|---|---|---|---|
| 13 | 15 | 30 | FALSE | TRUE | TRUE | No |
| 10 | 20 | 15 | TRUE | TRUE | TRUE | Yes |

The CASE expression evaluates these conditions and returns the required result.

---

## 9. Alternative Solution Using OR with NOT

We can also write the query using a different logical approach.

Instead of checking whether all three conditions are TRUE, we can check whether any one of them is FALSE.

```sql
SELECT
    x,
    y,
    z,
    CASE
        WHEN x + y <= z
          OR x + z <= y
          OR y + z <= x
        THEN 'No'
        ELSE 'Yes'
    END AS triangle
FROM Triangle;
```

### Understanding this approach

A triangle is invalid if at least one of these conditions is true:

- x + y <= z
- x + z <= y
- y + z <= x

We use OR because failure of even one condition makes the triangle invalid.

If none of these conditions fails, the triangle is valid.

Both solutions produce the same output.

---

## 10. Common Mistakes

### Mistake 1: Checking only one condition

```sql
WHEN x + y > z THEN 'Yes'
```

Why is this incorrect?

Because a valid triangle must satisfy all three triangle inequality conditions.

### Mistake 2: Using OR instead of AND in the positive solution

```sql
WHEN x + y > z
  OR x + z > y
  OR y + z > x
THEN 'Yes'
```

This is incorrect.

Even if only one condition is TRUE, this expression returns Yes.

We need all three conditions to be TRUE.

### Mistake 3: Using >= instead of >

```sql
x + y >= z
```

This is incorrect because the sum of any two sides must be strictly greater than the third side.

For example:

3, 4 and 7 cannot form a valid triangle because:

3 + 4 = 7

The three points would form a straight line, not a triangle.

---

## 11. Important SQL Concepts Learned

| SQL Concept | What We Learned |
|---|---|
| CASE WHEN | Implementing conditional logic |
| AND | All conditions must be TRUE |
| OR | At least one condition must be TRUE |
| Arithmetic Operations | Adding side lengths |
| Comparison Operators | Checking greater than and less than or equal |
| Column Alias | Naming a calculated output column |

---

## 12. Practical Data Engineering Example

Imagine a data validation process where a system receives three measurements for a physical object.

Before accepting the record, we need to validate whether the measurements satisfy certain business rules.

We can use CASE WHEN to classify records as:

- Valid
- Invalid

This is a common pattern in data quality validation and ETL transformations.

---

## 13. Practice Questions

Try these without looking at the solution.

1. Write a query to identify valid triangles using CASE WHEN.
2. Rewrite the solution using OR and NOT.
3. Find all rows where the three sides cannot form a triangle.
4. What happens when two sides add up exactly to the third side?
5. Explain why AND is required in the recommended solution.

---

## 14. Final Takeaways

The most important learning from this problem is:

**CASE WHEN allows us to apply business rules and return a calculated result for each row.**

Remember:

- Use AND when all conditions must be satisfied.
- Use OR when at least one condition must be satisfied.
- Use strict greater-than (>) for the triangle inequality rule.
- CASE WHEN is useful for data validation and conditional classification.

---


