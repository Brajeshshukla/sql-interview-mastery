

# LeetCode 1126 – Active Businesses

**GitHub Repository:** `sql-interview-mastery`  
**Complete File Path:** `06-LeetCode/Medium/1126-active-businesses.sql`  
---

## 1. Problem Understanding

We are given a table named `Events`.

It contains information about different business activities, such as:

- Reviews
- Advertisements
- Page views

Each business has an occurrence count for different event types.

Our task is to identify **active businesses**.

A business is considered active if it has more than one event type whose occurrence count is greater than the average occurrence count for that event type across all businesses.

Return the `business_id` of all active businesses.

### Important conditions

1. Calculate the average occurrences separately for each event type.
2. Compare each business's occurrences against the average for that event type.
3. Count how many event types exceed their respective averages.
4. Return businesses with more than one qualifying event type.

## 2. Table Structure

**Table: Events**

| Column | Data Type | Description |
|---|---|---|
| business_id | INT | Unique business identifier |
| event_type | VARCHAR | Type of business event |
| occurrences | INT | Number of occurrences |

The combination of `business_id` and `event_type` is the primary key.

## 3. Sample Data

| business_id | event_type | occurrences |
|---:|---|---:|
| 1 | reviews | 7 |
| 3 | reviews | 3 |
| 1 | ads | 11 |
| 2 | ads | 7 |
| 3 | ads | 6 |
| 1 | page_views | 3 |
| 2 | page_views | 12 |
| 3 | page_views | 3 |
| 2 | reviews | 3 |

## 4. Expected Output

| business_id |
|---:|
| 1 |

**Explanation:**

First, calculate the average occurrences for each event type.

| event_type | Occurrences | Average |
|---|---|---:|
| reviews | 7, 3, 3 | 4.33 |
| ads | 11, 7, 6 | 8.00 |
| page_views | 3, 12, 3 | 6.00 |

Now compare each business's occurrences with the corresponding event-type average.

| business_id | event_type | occurrences | Average | Greater than average? |
|---:|---|---:|---:|---|
| 1 | reviews | 7 | 4.33 | Yes |
| 1 | ads | 11 | 8.00 | Yes |
| 1 | page_views | 3 | 6.00 | No |
| 2 | reviews | 3 | 4.33 | No |
| 2 | ads | 7 | 8.00 | No |
| 2 | page_views | 12 | 6.00 | Yes |
| 3 | reviews | 3 | 4.33 | No |
| 3 | ads | 6 | 8.00 | No |
| 3 | page_views | 3 | 6.00 | No |

Count qualifying event types for each business:

| business_id | Qualifying event types | Count |
|---:|---|---:|
| 1 | reviews, ads | 2 |
| 2 | page_views | 1 |
| 3 | None | 0 |

Only business 1 has more than one event type with occurrences above the corresponding average.

Therefore, the answer is:

`business_id = 1`

## 5. Understand the Logic Before Writing SQL

We need to solve this problem in two stages.

**Stage 1: Calculate average occurrences for every event type.**

For example:

- Average reviews = 4.33
- Average ads = 8
- Average page_views = 6

**Stage 2: Compare each business's occurrences with the relevant average.**

For every business and event type, check:

`occurrences > average_occurrences`

Then count the qualifying event types for each business.

Finally, use:

`HAVING COUNT(*) > 1`

The important concept is that the average must be calculated separately for each event type, not across the entire Events table.

## 6. Recommended SQL Solution – Using CTE

```sql
WITH event_avg AS
(
    SELECT
        event_type,
        AVG(occurrences) AS avg_occurrences
    FROM Events
    GROUP BY event_type
)
SELECT
    e.business_id
FROM Events e
INNER JOIN event_avg a
    ON e.event_type = a.event_type
WHERE e.occurrences > a.avg_occurrences
GROUP BY e.business_id
HAVING COUNT(*) > 1;
```

## 7. Step-by-Step Explanation

### Step 1: Calculate the average for each event type

```sql
SELECT
    event_type,
    AVG(occurrences) AS avg_occurrences
FROM Events
GROUP BY event_type;
```

This query groups records by event type and calculates the average occurrences.

Intermediate result:

| event_type | avg_occurrences |
|---|---:|
| reviews | 4.33 |
| ads | 8.00 |
| page_views | 6.00 |

We store this result in the CTE named `event_avg`.

### Step 2: Join Events with the calculated averages

```sql
FROM Events e
INNER JOIN event_avg a
    ON e.event_type = a.event_type
```

Why do we join?

We need to compare each business's occurrences with the average of its own event type.

Intermediate result:

| business_id | event_type | occurrences | avg_occurrences |
|---:|---|---:|---:|
| 1 | reviews | 7 | 4.33 |
| 3 | reviews | 3 | 4.33 |
| 1 | ads | 11 | 8.00 |
| 2 | ads | 7 | 8.00 |
| 3 | ads | 6 | 8.00 |
| 1 | page_views | 3 | 6.00 |
| 2 | page_views | 12 | 6.00 |
| 3 | page_views | 3 | 6.00 |
| 2 | reviews | 3 | 4.33 |

### Step 3: Filter occurrences greater than the average

```sql
WHERE e.occurrences > a.avg_occurrences
```

Only records satisfying this condition remain.

Intermediate result:

| business_id | event_type | occurrences | avg_occurrences |
|---:|---|---:|---:|
| 1 | reviews | 7 | 4.33 |
| 1 | ads | 11 | 8.00 |
| 2 | page_views | 12 | 6.00 |

Notice that business 1 has two qualifying event types, while business 2 has only one.

### Step 4: Group by business

```sql
GROUP BY e.business_id
```

This groups qualifying records by business ID.

### Step 5: Apply HAVING

```sql
HAVING COUNT(*) > 1
```

This retains only businesses with more than one qualifying event type.

Intermediate result:

| business_id | qualifying_event_count |
|---:|---:|
| 1 | 2 |
| 2 | 1 |

Only business 1 satisfies the condition.

## 8. Alternative SQL Solution – Using a Derived Table

We can solve the same problem without a CTE.

```sql
SELECT
    e.business_id
FROM Events e
INNER JOIN
(
    SELECT
        event_type,
        AVG(occurrences) AS avg_occurrences
    FROM Events
    GROUP BY event_type
) a
    ON e.event_type = a.event_type
WHERE e.occurrences > a.avg_occurrences
GROUP BY e.business_id
HAVING COUNT(*) > 1;
```

**Explanation:**

1. The inner query calculates average occurrences for every event type.
2. The outer query joins those averages with the original Events table.
3. WHERE filters records above their event-type average.
4. GROUP BY collects qualifying records by business.
5. HAVING returns businesses with more than one qualifying event type.

## 9. Alternative SQL Solution – Using Window Function

We can also calculate the average using `AVG() OVER (PARTITION BY ...)`.

```sql
WITH event_analysis AS
(
    SELECT
        business_id,
        event_type,
        occurrences,
        AVG(occurrences) OVER
        (
            PARTITION BY event_type
        ) AS avg_occurrences
    FROM Events
)
SELECT
    business_id
FROM event_analysis
WHERE occurrences > avg_occurrences
GROUP BY business_id
HAVING COUNT(*) > 1;
```

**Explanation:**

- `PARTITION BY event_type` calculates a separate average for every event type.
- The average is added to each corresponding row.
- WHERE identifies occurrences above that average.
- GROUP BY and HAVING identify active businesses.

This is a useful example of combining window functions with aggregation.

## 10. Common Mistakes

**Mistake 1: Calculating one average for the entire table**

Incorrect:

```sql
SELECT AVG(occurrences)
FROM Events;
```

The problem requires a separate average for each event type.

**Mistake 2: Grouping only by business_id while calculating averages**

The average must first be calculated by `event_type`, not by business.

**Mistake 3: Using >= instead of >**

The problem says occurrences must be greater than the average. Equal values do not qualify.

**Mistake 4: Using HAVING COUNT(*) >= 1**

The business must have more than one qualifying event type, not just one.

**Mistake 5: Forgetting to join on event_type**

Each business must be compared with the average for the matching event type.

## 11. SQL Concepts Learned

1. GROUP BY
2. AVG() aggregate function
3. INNER JOIN
4. Common Table Expressions (CTE)
5. Derived tables
6. Window functions
7. PARTITION BY
8. WHERE clause
9. HAVING clause
10. Aggregation after filtering

## 12. Practical Data Engineering Example

Imagine a banking application that monitors business activity across different event types.

For example:

- Login attempts
- Transactions
- Customer complaints
- Payment failures

We may want to identify business units whose activity is above the average for more than one event type.

The same SQL pattern can be used for operational monitoring and business activity analysis.

## 13. Practice Questions

1. Find businesses with at least one event type above its average.
2. Find businesses with more than two event types above their respective averages.
3. Find businesses whose review occurrences are greater than the average review occurrences.
4. Find the event type with the highest average occurrences.
5. Find businesses whose occurrences are greater than the average for every event type they have recorded.

## 14. Final Takeaways

- Calculate averages separately for each event type.
- Use GROUP BY event_type when calculating the averages.
- Join the average result back to the original data.
- Filter records using occurrences greater than the average.
- Use GROUP BY business_id and HAVING COUNT(*) > 1 to identify active businesses.
- Window functions provide another useful solution using PARTITION BY.

**Recommended solution:** CTE + AVG() + INNER JOIN + GROUP BY + HAVING.


