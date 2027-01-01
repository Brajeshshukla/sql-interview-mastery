```sql
/* 
=========================================================
LeetCode Problem : 1322
Problem Name     : Ads Performance
Difficulty       : Easy
Topics           : GROUP BY, CASE WHEN, Aggregate Functions,
                   ROUND(), NULLIF(), COALESCE()
Database         : MySQL

GitHub Path:
06-LeetCode/Easy/1322-ads-performance.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given a table named Ads containing information
about advertisements shown to users.

Write a SQL query to calculate the click-through rate
(CTR) for each advertisement.

CTR is calculated using the following formula:

CTR = Clicks / (Clicks + Views) * 100

Requirements:

1. Calculate the CTR for each advertisement.
2. Round the CTR to two decimal places.
3. If an advertisement has no clicks and no views,
   its CTR should be 0.
4. Order the result by CTR in descending order.
5. If two advertisements have the same CTR, order
   them by ad_id in ascending order.


2. TABLE STRUCTURE
---------------------------------------------------------

Table Name: Ads

Column      Data Type       Description
---------------------------------------------------------
ad_id       INT             Advertisement ID
user_id     INT             User ID
action      ENUM            Clicked, Viewed or Ignored

Primary Key: (ad_id, user_id)


3. SAMPLE DATA
---------------------------------------------------------

ad_id | user_id | action
-------------------------
1     | 1       | Clicked
2     | 2       | Clicked
3     | 3       | Viewed
5     | 5       | Ignored
1     | 7       | Ignored
2     | 7       | Viewed
3     | 5       | Clicked
1     | 4       | Viewed
2     | 11      | Viewed
1     | 2       | Clicked


4. EXPECTED OUTPUT
---------------------------------------------------------

ad_id | ctr
------------
1     | 66.67
2     | 33.33
3     | 50.00
5     | 0.00


5. RECOMMENDED SQL SOLUTION USING CASE WHEN
---------------------------------------------------------

SELECT
    ad_id,

    COALESCE(
        ROUND(
            100.0 *
            SUM(
                CASE
                    WHEN action = 'Clicked' THEN 1
                    ELSE 0
                END
            )
            /
            NULLIF(
                SUM(
                    CASE
                        WHEN action IN ('Clicked', 'Viewed')
                        THEN 1
                        ELSE 0
                    END
                ),
                0
            ),
            2
        ),
        0
    ) AS ctr

FROM Ads

GROUP BY ad_id

ORDER BY ctr DESC, ad_id ASC;


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: UNDERSTAND THE CTR FORMULA

CTR measures the percentage of advertisement views
that resulted in clicks.

Formula:

CTR = Clicks / (Clicks + Views) * 100

For example:

Clicks = 2
Views  = 1

CTR = 2 / (2 + 1) * 100

CTR = 66.67%

Ignored actions are not included in the denominator.


STEP 2: COUNT CLICKED ACTIONS

SQL:

SUM(
    CASE
        WHEN action = 'Clicked' THEN 1
        ELSE 0
    END
)

Explanation:

The CASE expression returns 1 when the action is
Clicked and 0 for all other actions.

SUM() adds the values to calculate total clicks
for each advertisement.


STEP 3: COUNT CLICKED AND VIEWED ACTIONS

SQL:

SUM(
    CASE
        WHEN action IN ('Clicked', 'Viewed')
        THEN 1
        ELSE 0
    END
)

Explanation:

This counts both Clicked and Viewed actions.

Ignored actions are excluded.

Therefore:

Denominator = Clicks + Views


STEP 4: PREVENT DIVISION BY ZERO

SQL:

NULLIF(denominator, 0)

Explanation:

NULLIF() compares two expressions.

If both expressions are equal, it returns NULL.

If the denominator is zero, NULLIF() returns NULL
and prevents division by zero.


STEP 5: HANDLE NULL VALUES

SQL:

COALESCE(calculated_ctr, 0)

Explanation:

If the CTR calculation returns NULL because there
are no clicks and no views, COALESCE() returns 0.

This ensures that advertisements with no valid
actions have a CTR of zero.


STEP 6: CALCULATE CTR AND ROUND THE RESULT

SQL:

ROUND(
    100.0 * clicks / NULLIF(clicks + views, 0),
    2
)

Explanation:

1. Multiply clicks by 100.
2. Divide by clicks plus views.
3. Round the result to two decimal places.

The result is the advertisement's click-through rate.


STEP 7: GROUP AND SORT THE RESULT

SQL:

GROUP BY ad_id

ORDER BY ctr DESC, ad_id ASC;

Explanation:

GROUP BY calculates CTR separately for each ad.

ORDER BY sorts advertisements by CTR from highest
to lowest.

If CTR values are equal, ad_id is sorted in ascending
order.


7. ALTERNATIVE SQL SOLUTION USING CTE
---------------------------------------------------------

WITH ad_summary AS
(
    SELECT
        ad_id,

        SUM(
            CASE
                WHEN action = 'Clicked' THEN 1
                ELSE 0
            END
        ) AS clicks,

        SUM(
            CASE
                WHEN action = 'Viewed' THEN 1
                ELSE 0
            END
        ) AS views

    FROM Ads

    GROUP BY ad_id
)

SELECT
    ad_id,

    COALESCE(
        ROUND(
            100.0 * clicks / NULLIF(clicks + views, 0),
            2
        ),
        0
    ) AS ctr

FROM ad_summary

ORDER BY ctr DESC, ad_id ASC;


Explanation:

Step 1:
The CTE calculates clicks and views separately
for each advertisement.

Step 2:
The main query calculates CTR using the aggregated
click and view counts.

Step 3:
COALESCE() handles advertisements with zero valid
actions.

Step 4:
ORDER BY sorts the final result.


8. ALTERNATIVE SQL SOLUTION USING CONDITIONAL COUNT
---------------------------------------------------------

SELECT
    ad_id,

    COALESCE(
        ROUND(
            100.0 *
            COUNT(
                CASE
                    WHEN action = 'Clicked' THEN 1
                END
            )
            /
            NULLIF(
                COUNT(
                    CASE
                        WHEN action IN ('Clicked', 'Viewed')
                        THEN 1
                    END
                ),
                0
            ),
            2
        ),
        0
    ) AS ctr

FROM Ads

GROUP BY ad_id

ORDER BY ctr DESC, ad_id ASC;


Explanation:

This solution uses conditional COUNT() instead of
SUM(CASE WHEN ...).

COUNT(expression) counts only non-NULL values.

The CASE expression returns NULL for actions that
do not match the specified conditions.

Therefore, only the required actions are counted.


9. IMPORTANT SQL CONCEPTS
---------------------------------------------------------

Concept             Purpose
---------------------------------------------------------
GROUP BY            Groups records by advertisement
CASE WHEN           Counts selected actions
SUM()               Calculates clicks and views
COUNT()             Counts matching records
NULLIF()            Prevents division by zero
COALESCE()          Replaces NULL with zero
ROUND()             Rounds CTR to two decimals
ORDER BY            Sorts CTR and advertisement ID
CTE                 Separates aggregation from calculation


10. COMMON MISTAKES
---------------------------------------------------------

1. Including Ignored actions in the CTR denominator.

2. Dividing clicks only by views instead of clicks
   plus views.

3. Forgetting to multiply the ratio by 100.

4. Not handling division by zero.

5. Forgetting to round the result to two decimal places.

6. Forgetting the secondary ordering by ad_id.

7. Counting all actions instead of only Clicked
   and Viewed actions.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Calculate the percentage of ignored actions
   for each advertisement.

2. Find the advertisement with the highest number
   of clicks.

3. Find advertisements having a CTR greater than 50%.

4. Calculate the total number of clicks and views
   for all advertisements.

5. Rank advertisements by CTR using DENSE_RANK().


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important SQL analytical pattern:

GROUP BY
    |
Conditional Aggregation
    |
CTR Calculation
    |
NULL Handling
    |
ORDER BY

Conditional aggregation is frequently used in banking
reports, campaign analytics, customer activity analysis
and business dashboards.
