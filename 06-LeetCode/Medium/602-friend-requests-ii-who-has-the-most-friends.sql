# LeetCode 602 – Friend Requests II: Who Has the Most Friends

**Difficulty:** Medium  
**Topics:** UNION ALL, GROUP BY, COUNT(), ORDER BY, LIMIT

**GitHub File:** `06-LeetCode/Medium/602-friend-requests-ii-who-has-the-most-friends.sql`

---

## 1. Problem Understanding

We have a table called `RequestAccepted`.

It stores information about accepted friend requests between two people.

Our task is to find:

1. The person who has the maximum number of friends.
2. The total number of friends that person has.

The important point in this problem is that **friendship is mutual**.

For example:

If person 1 sends a friend request to person 2, and person 2 accepts it, then:

- Person 1 has person 2 as a friend.
- Person 2 also has person 1 as a friend.

So, we must count both people in every accepted friendship.

## 2. Table Structure

### RequestAccepted

| Column | Data Type | Description |
|---|---|---|
| requester_id | INT | Person who sent the friend request |
| accepter_id | INT | Person who accepted the friend request |
| accept_date | DATE | Date on which the request was accepted |

Each row represents one accepted friendship.

## 3. Sample Data

Let's understand the problem with the following data.

| requester_id | accepter_id | accept_date |
|---:|---:|---|
| 1 | 2 | 2016-06-03 |
| 1 | 3 | 2016-06-08 |
| 2 | 3 | 2016-06-08 |
| 3 | 4 | 2016-06-09 |

### Understand each row

**Row 1:**

| requester_id | accepter_id |
|---:|---:|
| 1 | 2 |

Person 1 and Person 2 are now friends.

- Person 1 has 1 friend: Person 2.
- Person 2 has 1 friend: Person 1.

**Row 2:**

| requester_id | accepter_id |
|---:|---:|
| 1 | 3 |

Person 1 and Person 3 are friends.

- Person 1 now has friends 2 and 3.
- Person 3 has friend 1.

**Row 3:**

| requester_id | accepter_id |
|---:|---:|
| 2 | 3 |

Person 2 and Person 3 are friends.

- Person 2 now has friends 1 and 3.
- Person 3 now has friends 1 and 2.

**Row 4:**

| requester_id | accepter_id |
|---:|---:|
| 3 | 4 |

Person 3 and Person 4 are friends.

- Person 3 now has friends 1, 2 and 4.
- Person 4 has friend 3.

## 4. What Should Be the Expected Output?

Let's count the friends for each person.

| Person ID | Friends | Number of Friends |
|---:|---|---:|
| 1 | 2, 3 | 2 |
| 2 | 1, 3 | 2 |
| 3 | 1, 2, 4 | 3 |
| 4 | 3 | 1 |

Person 3 has the maximum number of friends.

Expected output:

| id | num |
|---:|---:|
| 3 | 3 |

Here:
- `id` represents the person ID.
- `num` represents the total number of friends.

---

## 5. Let's Understand the SQL Logic Before Writing the Query

The first important question is:

**How can we count both requester_id and accepter_id as friends?**

Look at our original table:

| requester_id | accepter_id |
|---:|---:|
| 1 | 2 |
| 1 | 3 |
| 2 | 3 |
| 3 | 4 |

If we count only `requester_id`, we get:

| id |
|---:|
| 1 |
| 1 |
| 2 |
| 3 |

This is incomplete because we have ignored the people who accepted the requests.

If we count only `accepter_id`, we get:

| id |
|---:|
| 2 |
| 3 |
| 3 |
| 4 |

This is also incomplete because we have ignored the requesters.

**Our requirement is to combine both columns into one list.**

This is where `UNION ALL` becomes useful.

## 6. Understanding UNION ALL

First, execute this query:

```sql
SELECT requester_id AS id
FROM RequestAccepted

UNION ALL

SELECT accepter_id AS id
FROM RequestAccepted;
```

Result:

| id |
|---:|
| 1 |
| 1 |
| 2 |
| 3 |
| 2 |
| 3 |
| 3 |
| 4 |

Now we have all the people from both columns.

Notice that:
- Person 1 appears twice.
- Person 2 appears twice.
- Person 3 appears three times.
- Person 4 appears once.

**Why are duplicates important here?**

Because each occurrence represents one accepted friendship for that person.

For example, person 3 appears three times:

1. Person 3 is the accepter in the friendship between 1 and 3.
2. Person 3 is the accepter in the friendship between 2 and 3.
3. Person 3 is the requester in the friendship between 3 and 4.

Therefore, person 3 has three friends.

### Difference between UNION and UNION ALL

| UNION | UNION ALL |
|---|---|
| Removes duplicate rows | Keeps duplicate rows |
| Performs duplicate elimination | Does not perform duplicate elimination |
| Not suitable for this counting requirement | Suitable for this counting requirement |

If we use `UNION`, the result becomes:

| id |
|---:|
| 1 |
| 2 |
| 3 |
| 4 |

Now we have lost the number of times each person appeared.

That is why we must use `UNION ALL`, not `UNION`.

---

## 7. Recommended SQL Solution

```sql
SELECT
    id,
    COUNT(*) AS num
FROM
(
    SELECT requester_id AS id
    FROM RequestAccepted

    UNION ALL

    SELECT accepter_id AS id
    FROM RequestAccepted
) all_friends
GROUP BY id
ORDER BY num DESC
LIMIT 1;
```

## 8. Step-by-Step Query Explanation

Let's understand each part of the query.

### Step 1: Combine both columns

```sql
SELECT requester_id AS id
FROM RequestAccepted

UNION ALL

SELECT accepter_id AS id
FROM RequestAccepted
```

This creates a single list containing all requester and accepter IDs.

The result is:

| id |
|---:|
| 1 |
| 1 |
| 2 |
| 3 |
| 2 |
| 3 |
| 3 |
| 4 |

### Step 2: Use the result as a subquery

```sql
FROM
(
    SELECT requester_id AS id
    FROM RequestAccepted

    UNION ALL

    SELECT accepter_id AS id
    FROM RequestAccepted
) all_friends
```

Here, `all_friends` is the alias of the derived table.

Think of it as a temporary result containing all friendship occurrences.

We can now perform grouping and counting on this result.

### Step 3: Count the friends

```sql
SELECT
    id,
    COUNT(*) AS num
```

`COUNT(*)` counts the number of rows for each person.

For example:

| id |
|---:|
| 3 |
| 3 |
| 3 |

For person 3, `COUNT(*)` returns 3.

### Step 4: Group by person ID

```sql
GROUP BY id
```

This groups all occurrences belonging to the same person.

Intermediate result:

| id | COUNT(*) |
|---:|---:|
| 1 | 2 |
| 2 | 2 |
| 3 | 3 |
| 4 | 1 |

Now we have the total number of friends for every person.

### Step 5: Sort by the number of friends

```sql
ORDER BY num DESC
```

`DESC` means descending order.

The highest number appears first.

Result:

| id | num |
|---:|---:|
| 3 | 3 |
| 1 | 2 |
| 2 | 2 |
| 4 | 1 |

### Step 6: Return only the first record

```sql
LIMIT 1;
```

We need only the person who has the highest number of friends.

Final result:

| id | num |
|---:|---:|
| 3 | 3 |

The problem guarantees that there is only one person with the maximum number of friends, so `LIMIT 1` is sufficient.

---

## 9. Can We Solve This Using CTE?

Yes. We can also write the same logic using Common Table Expressions.

```sql
WITH all_friends AS
(
    SELECT requester_id AS id
    FROM RequestAccepted

    UNION ALL

    SELECT accepter_id AS id
    FROM RequestAccepted
),
friend_count AS
(
    SELECT
        id,
        COUNT(*) AS num
    FROM all_friends
    GROUP BY id
)
SELECT
    id,
    num
FROM friend_count
ORDER BY num DESC
LIMIT 1;
```

### How does this work?

**First CTE – all_friends**

Combines requester and accepter IDs into one result.

**Second CTE – friend_count**

Groups the IDs and calculates the number of friends.

**Final SELECT**

Sorts the counts in descending order and returns the first person.

The CTE solution and the subquery solution produce the same result.

---

## 10. Common Mistakes

### Mistake 1: Counting only requester_id

```sql
SELECT
    requester_id,
    COUNT(*) AS num
FROM RequestAccepted
GROUP BY requester_id;
```

Why is this incorrect?

Because a person can be a friend requester as well as a friend accepter.

We must count both roles.

### Mistake 2: Counting only accepter_id

```sql
SELECT
    accepter_id,
    COUNT(*) AS num
FROM RequestAccepted
GROUP BY accepter_id;
```

This also ignores the requester side of the friendship.

### Mistake 3: Using UNION instead of UNION ALL

```sql
SELECT requester_id AS id
FROM RequestAccepted

UNION

SELECT accepter_id AS id
FROM RequestAccepted;
```

This removes duplicate IDs.

We need duplicates because they represent multiple friendships.

### Mistake 4: Forgetting GROUP BY

```sql
SELECT
    id,
    COUNT(*) AS num
FROM
(
    SELECT requester_id AS id FROM RequestAccepted
    UNION ALL
    SELECT accepter_id AS id FROM RequestAccepted
) all_friends;
```

This query does not calculate the count separately for every person. We need:

```sql
GROUP BY id
```

### Mistake 5: Sorting in ascending order

```sql
ORDER BY num ASC
LIMIT 1;
```

This returns the person with the fewest friends, not the most friends.

We need:

```sql
ORDER BY num DESC
LIMIT 1;
```

---

## 11. Important SQL Concepts Learned

| Concept | What We Learned |
|---|---|
| UNION ALL | Combines requester and accepter IDs while retaining duplicates |
| Derived Table | Uses a query result as a table |
| GROUP BY | Groups records for each person |
| COUNT(*) | Counts friendship occurrences |
| ORDER BY DESC | Places the highest friend count first |
| LIMIT 1 | Returns only the highest-count person |
| CTE | Separates a query into readable logical steps |

## 12. Practical Data Engineering Example

Imagine a banking application that stores transactions between two customers.

| sender_id | receiver_id |
|---:|---:|
| 101 | 201 |
| 101 | 301 |
| 201 | 401 |

If we want to calculate the total number of transactions involving each customer, we may need to count both:

- The customer as sender.
- The customer as receiver.

We can use the same `UNION ALL` pattern to combine both sides before grouping and counting.

This is why understanding this pattern is useful beyond interview questions.

## 13. Practice Questions

Try these without looking at the solution:

1. Display the number of friends for every person without using `LIMIT`.
2. Display only people who have at least two friends.
3. Find the person with the second-highest number of friends.
4. Solve the problem using `DENSE_RANK()`.
5. Explain why `UNION ALL` is required instead of `UNION`.

## 14. Final Takeaway

The most important learning from this problem is:

**When a relationship is stored using two columns, and both sides must be counted, combine both columns using UNION ALL before applying GROUP BY and COUNT.**

Remember this SQL pattern:

```sql
SELECT
    id,
    COUNT(*) AS total_count
FROM
(
    SELECT column1 AS id FROM table_name

    UNION ALL

    SELECT column2 AS id FROM table_name
) combined_data
GROUP BY id;
```

This is a useful SQL pattern for relationship analysis and counting occurrences across two columns.

