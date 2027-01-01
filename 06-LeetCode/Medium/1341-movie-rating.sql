```sql
/*
================================================================================
LEETCODE 1341: MOVIE RATING
================================================================================

Difficulty : Medium
Topics     : JOIN, GROUP BY, COUNT, AVG, ORDER BY, LIMIT, UNION ALL
Platform   : LeetCode
SQL        : MySQL

GitHub Path:
06-LeetCode/Medium/1341-movie-rating.sql

GitHub URL:
https://github.com/Brajeshshukla/sql-interview-mastery/blob/main/06-LeetCode/Medium/1341-movie-rating.sql

================================================================================
1. PROBLEM STATEMENT
================================================================================

We are given three tables:

1. Movies
2. Users
3. MovieRating

We need to return two results in a single column named "results".

Requirement 1:
Find the user who has rated the greatest number of movies.

If multiple users have rated the same maximum number of movies,
return the lexicographically smaller user name.

Requirement 2:
Find the movie with the highest average rating in February 2020.

If multiple movies have the same average rating,
return the lexicographically smaller movie title.

The final result must contain exactly two rows:
- First row: User name
- Second row: Movie title

================================================================================
2. TABLE STRUCTURE
================================================================================

TABLE: Movies

Column       Data Type
-----------  -----------
movie_id     INT (PK)
title        VARCHAR

TABLE: Users

Column       Data Type
-----------  -----------
user_id      INT (PK)
name         VARCHAR

TABLE: MovieRating

Column       Data Type
-----------  -----------
movie_id     INT
user_id      INT
rating       INT
created_at   DATE

Primary Key:
(movie_id, user_id)

================================================================================
3. SAMPLE DATA
================================================================================

MOVIES

movie_id    title
--------    --------
1           Avengers
2           Frozen 2
3           Joker

USERS

user_id     name
-------     -------
1           Daniel
2           Monica
3           Maria
4           James

MOVIERATING

movie_id    user_id    rating    created_at
--------    -------    ------    ----------
1           1          3         2020-01-12
1           2          4         2020-02-11
1           3          2         2020-02-12
1           4          1         2020-01-01
2           1          5         2020-02-17
2           2          2         2020-02-01
2           3          2         2020-03-01
3           1          3         2020-02-22
3           2          4         2020-02-25

================================================================================
4. EXPECTED OUTPUT
================================================================================

results
---------
Daniel
Frozen 2

EXPLANATION:

User rating counts:

Daniel  = 3 movies
Monica  = 3 movies
Maria   = 2 movies
James   = 1 movie

Daniel and Monica both rated three movies.
Daniel comes first alphabetically, so Daniel is selected.

February 2020 movie averages:

Avengers = (4 + 2) / 2 = 3.00
Frozen 2 = (5 + 2) / 2 = 3.50
Joker    = (3 + 4) / 2 = 3.50

Frozen 2 and Joker both have an average rating of 3.50.
Frozen 2 comes first alphabetically, so Frozen 2 is selected.

================================================================================
5. RECOMMENDED SQL SOLUTION
================================================================================

(
    SELECT u.name AS results
    FROM Users u
    INNER JOIN MovieRating mr
        ON u.user_id = mr.user_id
    GROUP BY u.user_id, u.name
    ORDER BY COUNT(mr.movie_id) DESC, u.name ASC
    LIMIT 1
)

UNION ALL

(
    SELECT m.title AS results
    FROM Movies m
    INNER JOIN MovieRating mr
        ON m.movie_id = mr.movie_id
    WHERE mr.created_at >= '2020-02-01'
      AND mr.created_at <  '2020-03-01'
    GROUP BY m.movie_id, m.title
    ORDER BY AVG(mr.rating) DESC, m.title ASC
    LIMIT 1
);

================================================================================
6. STEP-BY-STEP EXPLANATION
================================================================================

STEP 1: FIND THE USER WHO RATED THE MOST MOVIES

SELECT
    u.name,
    COUNT(mr.movie_id) AS movie_count
FROM Users u
INNER JOIN MovieRating mr
    ON u.user_id = mr.user_id
GROUP BY
    u.user_id,
    u.name;

Intermediate result:

name       movie_count
---------  -----------
Daniel     3
Monica     3
Maria      2
James      1

COUNT() counts the rating records for each user.

STEP 2: APPLY RANKING AND TIE-BREAKING

SELECT
    u.name,
    COUNT(mr.movie_id) AS movie_count
FROM Users u
INNER JOIN MovieRating mr
    ON u.user_id = mr.user_id
GROUP BY
    u.user_id,
    u.name
ORDER BY
    COUNT(mr.movie_id) DESC,
    u.name ASC
LIMIT 1;

Explanation:

COUNT(mr.movie_id) DESC:
The user with the highest number of ratings comes first.

u.name ASC:
If two users have the same rating count, the alphabetically
smaller name comes first.

LIMIT 1:
Returns only the first user.

STEP 3: FIND THE HIGHEST-RATED MOVIE IN FEBRUARY 2020

SELECT
    m.title,
    AVG(mr.rating) AS average_rating
FROM Movies m
INNER JOIN MovieRating mr
    ON m.movie_id = mr.movie_id
WHERE mr.created_at >= '2020-02-01'
  AND mr.created_at <  '2020-03-01'
GROUP BY
    m.movie_id,
    m.title;

Intermediate result:

title       average_rating
----------  --------------
Avengers    3.00
Frozen 2    3.50
Joker       3.50

STEP 4: APPLY RANKING AND TIE-BREAKING

SELECT
    m.title,
    AVG(mr.rating) AS average_rating
FROM Movies m
INNER JOIN MovieRating mr
    ON m.movie_id = mr.movie_id
WHERE mr.created_at >= '2020-02-01'
  AND mr.created_at <  '2020-03-01'
GROUP BY
    m.movie_id,
    m.title
ORDER BY
    AVG(mr.rating) DESC,
    m.title ASC
LIMIT 1;

Explanation:

AVG(mr.rating) DESC:
The movie with the highest average rating comes first.

m.title ASC:
If two movies have the same average rating, the
alphabetically smaller title comes first.

LIMIT 1:
Returns only the highest-rated movie.

STEP 5: COMBINE BOTH RESULTS

UNION ALL combines the two independent SELECT statements.

The first SELECT returns the user name.
The second SELECT returns the movie title.

Both SELECT statements use the same output column alias:
results.

================================================================================
7. ALTERNATIVE SQL SOLUTION - USING DATE_FORMAT
================================================================================

(
    SELECT u.name AS results
    FROM Users u
    JOIN MovieRating mr
        ON u.user_id = mr.user_id
    GROUP BY u.user_id, u.name
    ORDER BY COUNT(*) DESC, u.name
    LIMIT 1
)

UNION ALL

(
    SELECT m.title AS results
    FROM Movies m
    JOIN MovieRating mr
        ON m.movie_id = mr.movie_id
    WHERE DATE_FORMAT(mr.created_at, '%Y-%m') = '2020-02'
    GROUP BY m.movie_id, m.title
    ORDER BY AVG(mr.rating) DESC, m.title
    LIMIT 1
);

NOTE:

DATE_FORMAT() extracts the year and month from the date.

This is readable, but applying a function to the date column
can make efficient index range access more difficult.

The recommended solution uses a date range instead.

================================================================================
8. ALTERNATIVE SQL SOLUTION - USING SUBQUERIES
================================================================================

SELECT results
FROM
(
    SELECT u.name AS results
    FROM Users u
    JOIN MovieRating mr
        ON u.user_id = mr.user_id
    GROUP BY u.user_id, u.name
    ORDER BY COUNT(*) DESC, u.name
    LIMIT 1
) user_result

UNION ALL

SELECT results
FROM
(
    SELECT m.title AS results
    FROM Movies m
    JOIN MovieRating mr
        ON m.movie_id = mr.movie_id
    WHERE mr.created_at >= '2020-02-01'
      AND mr.created_at <  '2020-03-01'
    GROUP BY m.movie_id, m.title
    ORDER BY AVG(mr.rating) DESC, m.title
    LIMIT 1
) movie_result;

This approach first calculates each result independently
inside a derived table and then combines them.

================================================================================
9. IMPORTANT SQL CONCEPTS
================================================================================

CONCEPT 1: COUNT()

Counts the number of rating records.

Example:

SELECT user_id, COUNT(*) AS total_ratings
FROM MovieRating
GROUP BY user_id;

CONCEPT 2: AVG()

Calculates the average movie rating.

Example:

SELECT movie_id, AVG(rating) AS average_rating
FROM MovieRating
GROUP BY movie_id;

CONCEPT 3: GROUP BY

Groups records by user or movie.

CONCEPT 4: ORDER BY WITH MULTIPLE COLUMNS

ORDER BY COUNT(*) DESC, name ASC

First sorts by rating count in descending order.
Then sorts names alphabetically for ties.

CONCEPT 5: LIMIT

Returns only the required number of rows.

CONCEPT 6: UNION ALL

Combines the output of multiple SELECT statements.
It preserves duplicate rows, unlike UNION.

CONCEPT 7: DATE RANGE FILTERING

created_at >= '2020-02-01'
AND created_at < '2020-03-01'

Selects all dates in February 2020.

This half-open date range also works if the column
is changed to a DATETIME column.

================================================================================
10. COMMON MISTAKES
================================================================================

1. Forgetting the tie-breaking condition.

Incorrect:
ORDER BY COUNT(*) DESC

Correct:
ORDER BY COUNT(*) DESC, name ASC

2. Using COUNT(DISTINCT movie_id) unnecessarily.

The primary key (movie_id, user_id) ensures one rating
per user per movie.

3. Forgetting to filter February 2020 before calculating
   the movie average.

4. Using UNION instead of UNION ALL.

UNION removes duplicate output rows.
UNION ALL preserves both selected results.

5. Forgetting that both SELECT statements must return
   the same number of columns with compatible data types.

6. Sorting the average rating in ascending order.

Correct:
ORDER BY AVG(rating) DESC

7. Forgetting LIMIT 1 in either query.

================================================================================
11. PRACTICE QUESTIONS
================================================================================

1. Find the user who has rated the maximum number of movies.

2. Find the movie with the lowest average rating.

3. Find the top three movies based on average rating.

4. Find the users who have rated more than two movies.

5. Find the average rating of every movie for each month.

6. Find the movie with the highest average rating in January 2020.

7. Find the users who gave a rating greater than 3.

8. Find the total number of ratings received by each movie.

================================================================================
12. KEY TAKEAWAY
================================================================================

This problem demonstrates how to combine two independent
analytical queries into one result set.

Important SQL skills:

- JOIN
- GROUP BY
- COUNT()
- AVG()
- ORDER BY
- LIMIT
- UNION ALL
- Date range filtering
- Tie-breaking using multiple ORDER BY columns

The key technique is:

ORDER BY aggregate_value DESC, name ASC
LIMIT 1

This pattern is useful whenever we need the highest
aggregate value with a deterministic tie-breaker.

