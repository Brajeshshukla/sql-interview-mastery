# LeetCode 1264 – Page Recommendations

**Difficulty:** Medium  
**Topics:** JOIN, UNION, DISTINCT, Subqueries, NOT IN
GitHub Path: 06-LeetCode/Medium/1264-page-recommendations.sql
## 1. Problem Statement

We are given two tables:

- `Friendship`: Contains friendship relationships between users.
- `Likes`: Contains pages liked by users.

Write a SQL query to recommend pages to a specific user, **user_id = 1**.

A recommended page must satisfy these conditions:

1. The page must be liked by at least one friend of user 1.
2. User 1 must not have already liked that page.
3. Return each recommended page only once.

The output column should be:

- `recommended_page`

## 2. Table Structure

### Friendship

| Column | Data type | Description |
|---|---|---|
| user1_id | int | First user's ID |
| user2_id | int | Second user's ID |

**Primary key:** `(user1_id, user2_id)`

Friendship is mutual.

### Likes

| Column | Data type | Description |
|---|---|---|
| user_id | int | User ID |
| page_id | int | Page ID |

**Primary key:** `(user_id, page_id)`

## 3. Sample Data

### Friendship

| user1_id | user2_id |
|---:|---:|
| 1 | 2 |
| 1 | 3 |
| 1 | 4 |
| 2 | 3 |
| 2 | 4 |
| 3 | 4 |

### Likes

| user_id | page_id |
|---:|---:|
| 1 | 88 |
| 2 | 23 |
| 2 | 24 |
| 3 | 56 |
| 3 | 88 |
| 4 | 56 |
| 4 | 100 |
| 2 | 100 |

## 4. Expected Output

| recommended_page |
|---:|
| 23 |
| 24 |
| 56 |
| 100 |

**Explanation:**

- User 1's friends are users 2, 3 and 4.
- Their liked pages are 23, 24, 56, 88 and 100.
- User 1 already likes page 88.
- Therefore, page 88 is excluded.

## 5. Recommended SQL Solution

```sql id="6r7v2a"
SELECT DISTINCT
    l.page_id AS recommended_page
FROM Friendship f
JOIN Likes l
    ON l.user_id =
       CASE
           WHEN f.user1_id = 1 THEN f.user2_id
           ELSE f.user1_id
       END
WHERE
    (f.user1_id = 1 OR f.user2_id = 1)
    AND l.page_id NOT IN
    (
        SELECT page_id
        FROM Likes
        WHERE user_id = 1
    );
```

## 6. Step-by-Step Explanation

### Step 1: Find user 1's friends

```sql id="a8d5k3"
SELECT
    CASE
        WHEN user1_id = 1 THEN user2_id
        ELSE user1_id
    END AS friend_id
FROM Friendship
WHERE user1_id = 1
   OR user2_id = 1;
```

Result:

| friend_id |
|---:|
| 2 |
| 3 |
| 4 |

Because friendship is mutual, we must check both columns.

### Step 2: Find pages liked by those friends

```sql id="f9c1w2"
SELECT
    l.user_id,
    l.page_id
FROM Friendship f
JOIN Likes l
    ON l.user_id =
       CASE
           WHEN f.user1_id = 1 THEN f.user2_id
           ELSE f.user1_id
       END
WHERE f.user1_id = 1
   OR f.user2_id = 1;
```

Result:

| user_id | page_id |
|---:|---:|
| 2 | 23 |
| 2 | 24 |
| 2 | 100 |
| 3 | 56 |
| 3 | 88 |
| 4 | 56 |
| 4 | 100 |

### Step 3: Exclude pages already liked by user 1

```sql id="p8k3s1"
AND l.page_id NOT IN
(
    SELECT page_id
    FROM Likes
    WHERE user_id = 1
)
```

Page 88 is excluded because user 1 has already liked it.

### Step 4: Remove duplicates

```sql id="m7v5q2"
SELECT DISTINCT l.page_id
```

Page 56 and page 100 were liked by multiple friends, but each should appear only once.

## 7. Alternative SQL Solution Using UNION

First, identify all friends, considering both friendship columns.

```sql id="z6t1x4"
WITH friends AS
(
    SELECT user2_id AS friend_id
    FROM Friendship
    WHERE user1_id = 1

    UNION

    SELECT user1_id AS friend_id
    FROM Friendship
    WHERE user2_id = 1
)
SELECT DISTINCT
    l.page_id AS recommended_page
FROM friends f
JOIN Likes l
    ON f.friend_id = l.user_id
WHERE NOT EXISTS
(
    SELECT 1
    FROM Likes my_likes
    WHERE my_likes.user_id = 1
      AND my_likes.page_id = l.page_id
);
```

This approach is easier to read because the CTE first creates a clean friend list.

## 8. Alternative SQL Solution Using NOT EXISTS

```sql id="j3k9w6"
SELECT DISTINCT
    l.page_id AS recommended_page
FROM Likes l
WHERE EXISTS
(
    SELECT 1
    FROM Friendship f
    WHERE
        (f.user1_id = 1 AND f.user2_id = l.user_id)
        OR
        (f.user2_id = 1 AND f.user1_id = l.user_id)
)
AND NOT EXISTS
(
    SELECT 1
    FROM Likes my_likes
    WHERE my_likes.user_id = 1
      AND my_likes.page_id = l.page_id
);
```

## 9. Important SQL Concepts

| Concept | Purpose |
|---|---|
| JOIN | Finds pages liked by friends |
| CASE | Identifies the other user in a friendship |
| UNION | Combines both directions of friendship |
| DISTINCT | Removes duplicate page recommendations |
| NOT IN | Excludes pages already liked |
| NOT EXISTS | Alternative exclusion technique |
| CTE | Creates a reusable friend list |

## 10. Common Mistakes

1. Checking only `user1_id = 1` and ignoring friendships where user 1 is in `user2_id`.
2. Forgetting that friendship is mutual.
3. Returning pages already liked by user 1.
4. Forgetting DISTINCT when multiple friends like the same page.
5. Returning friend IDs instead of page IDs.

## 11. Practice Questions

1. Find all friends of user 1.
2. Find the total number of pages liked by user 1's friends.
3. Find pages liked by at least two friends of user 1.
4. Find pages liked by user 1 but not by any of their friends.
5. Generate recommendations for user 2 instead of user 1.

## 12. Key Takeaway

This problem teaches an important SQL pattern:

**Find friends → JOIN with likes → Exclude existing likes → DISTINCT recommendations**

This pattern is useful in social-network analytics, recommendation engines, customer behaviour analysis and data-driven personalization.