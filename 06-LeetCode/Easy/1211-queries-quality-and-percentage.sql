# LeetCode 1211 – Queries Quality and Percentage

**Difficulty:** Easy  
**Topics:** GROUP BY, AVG(), SUM(), COUNT(), CASE, ROUND(), Conditional Aggregation
GitHub Path: 06-LeetCode/Easy/1211-queries-quality-and-percentage.sql
## 1. Problem Statement

We are given a table named `Queries` containing information about queries executed by users.

Write a SQL query to find the following metrics for each query name:

1. **Quality:** The average of `rating / position` for all records belonging to that query.
2. **Poor Query Percentage:** The percentage of records where the rating is less than 3.

Round both results to 2 decimal places.

Return:

- `query_name`
- `quality`
- `poor_query_percentage`

## 2. Table Structure

### Queries

| Column | Data type | Description |
|---|---|---|
| query_name | varchar | Name of the query |
| result | varchar | Query result |
| position | int | Position of the result |
| rating | int | Rating of the result |

**Important:** A query with a rating below 3 is considered a poor query.

## 3. Sample Data

### Queries

| query_name | result | position | rating |
|---|---|---:|---:|
| Dog | Golden Retriever | 1 | 5 |
| Dog | German Shepherd | 2 | 5 |
| Dog | Mule | 200 | 1 |
| Cat | Shirazi | 5 | 2 |
| Cat | Siamese | 3 | 3 |
| Cat | Sphynx | 7 | 4 |

## 4. Expected Output

| query_name | quality | poor_query_percentage |
|---|---:|---:|
| Cat | 0.66 | 33.33 |
| Dog | 2.50 | 33.33 |

## 5. Recommended SQL Solution

```sql
SELECT
    query_name,
    ROUND(AVG(rating * 1.0 / position), 2) AS quality,
    ROUND(
        SUM(CASE WHEN rating < 3 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS poor_query_percentage
FROM Queries
GROUP BY query_name;
```

## 6. Step-by-Step Explanation

### Step 1: Calculate rating divided by position

```sql
SELECT
    query_name,
    rating,
    position,
    rating * 1.0 / position AS quality_value
FROM Queries;
```

Intermediate results:

| query_name | rating | position | quality_value |
|---|---:|---:|---:|
| Dog | 5 | 1 | 5.00 |
| Dog | 5 | 2 | 2.50 |
| Dog | 1 | 200 | 0.005 |
| Cat | 2 | 5 | 0.40 |
| Cat | 3 | 3 | 1.00 |
| Cat | 4 | 7 | 0.5714 |

### Step 2: Calculate average quality

Formula:

`Quality = AVG(rating / position)`

For Dog:

`(5.00 + 2.50 + 0.005) / 3 = 2.5017`

Rounded result = **2.50**

For Cat:

`(0.40 + 1.00 + 0.5714) / 3 = 0.6571`

Rounded result = **0.66**

### Step 3: Identify poor queries

A poor query is a record where:

```sql
rating < 3
```

Using CASE:

```sql
CASE
    WHEN rating < 3 THEN 1
    ELSE 0
END
```

### Step 4: Calculate poor query percentage

Formula:

`Poor Query Percentage = (Poor Records / Total Records) × 100`

For Dog:

- Total records = 3
- Poor records = 1
- Percentage = 33.33

For Cat:

- Total records = 3
- Poor records = 1
- Percentage = 33.33

### Step 5: Group by query name

```sql
GROUP BY query_name
```

This calculates both metrics separately for each query.

## 7. Alternative SQL Solution Using Conditional Aggregation

```sql
SELECT
    query_name,
    ROUND(
        SUM(rating * 1.0 / position) / COUNT(*),
        2
    ) AS quality,
    ROUND(
        AVG(
            CASE
                WHEN rating < 3 THEN 100.0
                ELSE 0.0
            END
        ),
        2
    ) AS poor_query_percentage
FROM Queries
GROUP BY query_name;
```

Here, `AVG()` calculates the percentage because poor records contribute 100 and other records contribute 0.

## 8. Important SQL Concepts

| Concept | Purpose |
|---|---|
| AVG() | Calculates average quality |
| SUM() | Counts poor records using CASE |
| COUNT(*) | Counts all records |
| CASE | Identifies poor query records |
| GROUP BY | Calculates metrics per query |
| ROUND() | Rounds results to two decimal places |
| 1.0 / 100.0 | Ensures decimal arithmetic |

## 9. Common Mistakes

1. Calculating average rating instead of average rating divided by position.
2. Using `rating <= 3` instead of `rating < 3`.
3. Calculating poor percentage using only poor records as the denominator.
4. Forgetting to multiply by 100.
5. Using integer division.
6. Grouping by result instead of query_name.

## 10. Practice Questions

1. Find the average rating for each query.
2. Find the number of poor records for each query.
3. Find the query with the highest quality.
4. Find queries where poor query percentage exceeds 25%.
5. Calculate the percentage of records with a rating greater than 3.

## 11. Key Takeaway

This problem teaches an important SQL analytical pattern:

**GROUP BY → AVG → Conditional SUM → Percentage Calculation → ROUND**

This pattern is useful in data-quality monitoring, query performance analysis, customer feedback reporting and operational dashboards.