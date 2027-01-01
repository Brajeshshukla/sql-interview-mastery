```sql
/*
=========================================================
LeetCode Problem : 1323
Problem Name     : Maximum 69 Number
Difficulty       : Easy
Topics           : String Functions, REPLACE(),
                   CASE WHEN, Mathematical Operations
Database         : MySQL

GitHub Path:
06-LeetCode/Easy/1323-maximum-69-number.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given a positive integer num containing only
the digits 6 and 9.

Write a SQL query or expression to maximize the number
by changing at most one digit.

We can change:
- 6 into 9
- 9 into 6

Return the maximum possible number.

Important:
We can change at most one digit.
If changing a digit does not increase the number,
we should leave the number unchanged.


2. TABLE STRUCTURE
---------------------------------------------------------

This problem provides a single integer input:

num

There is no database table to query.

The input is a positive integer containing only
digits 6 and 9.


3. SAMPLE DATA
---------------------------------------------------------

Input:

num
----
9669

Explanation:

We can change one 6 into 9.

Changing the first 6 gives:

9969

Changing the second 6 gives:

9699

The maximum possible number is 9969.


4. EXPECTED OUTPUT
---------------------------------------------------------

num
----
9969


5. RECOMMENDED SQL SOLUTION USING REPLACE()
---------------------------------------------------------

SELECT
    CAST(
        REPLACE(CAST(9669 AS CHAR), '6', '9')
        AS UNSIGNED
    ) AS maximum_number;


Explanation:

1. CAST converts the number into a string.
2. REPLACE changes 6 into 9.
3. CAST converts the resulting string back into a number.

For input 9669, this produces 9999.

IMPORTANT:
This query is NOT the correct solution because
REPLACE() changes every occurrence of 6.

We must change at most one digit.

Use the following recommended solution instead:

SELECT
    CASE
        WHEN LOCATE('6', CAST(9669 AS CHAR)) > 0
        THEN CAST(
            CONCAT(
                SUBSTRING(
                    CAST(9669 AS CHAR),
                    1,
                    LOCATE('6', CAST(9669 AS CHAR)) - 1
                ),
                '9',
                SUBSTRING(
                    CAST(9669 AS CHAR),
                    LOCATE('6', CAST(9669 AS CHAR)) + 1
                )
            ) AS UNSIGNED
        )
        ELSE 9669
    END AS maximum_number;


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: CONVERT THE NUMBER INTO A STRING

SQL:

CAST(9669 AS CHAR)

Result:

'9669'

Why?

String functions such as LOCATE() and SUBSTRING()
operate on character data.


STEP 2: FIND THE FIRST OCCURRENCE OF 6

SQL:

LOCATE('6', CAST(9669 AS CHAR))

Result:

2

Explanation:

The first digit is 9.
The second digit is 6.

LOCATE() returns the position of the first occurrence.


STEP 3: CHANGE ONLY THE FIRST 6 INTO 9

We use SUBSTRING() to preserve the digits before
and after the first 6.

SQL:

CONCAT(
    SUBSTRING('9669', 1, 1),
    '9',
    SUBSTRING('9669', 3)
)

Result:

'9969'


STEP 4: CONVERT THE RESULT BACK TO A NUMBER

SQL:

CAST('9969' AS UNSIGNED)

Result:

9969

The final result is the maximum possible number.


STEP 5: HANDLE NUMBERS WITHOUT DIGIT 6

If the number contains only 9s, no replacement
is required.

Example:

9999

The maximum number remains 9999.


7. ALTERNATIVE SQL SOLUTION USING REGEXP_REPLACE()
---------------------------------------------------------

SELECT
    CAST(
        REGEXP_REPLACE(
            CAST(9669 AS CHAR),
            '6',
            '9',
            1,
            1
        ) AS UNSIGNED
    ) AS maximum_number;

Explanation:

REGEXP_REPLACE() can replace a specified occurrence.

The occurrence argument is 1, so only the first
matching 6 is replaced.

Note:
This syntax is supported in MySQL 8.0.17 and later.


8. ALTERNATIVE SQL SOLUTION USING STRING FUNCTIONS
---------------------------------------------------------

SELECT
    CAST(
        CONCAT(
            SUBSTRING(
                CAST(9669 AS CHAR),
                1,
                LOCATE('6', CAST(9669 AS CHAR)) - 1
            ),
            '9',
            SUBSTRING(
                CAST(9669 AS CHAR),
                LOCATE('6', CAST(9669 AS CHAR)) + 1
            )
        ) AS UNSIGNED
    ) AS maximum_number
WHERE LOCATE('6', CAST(9669 AS CHAR)) > 0

UNION ALL

SELECT 9999
WHERE LOCATE('6', CAST(9669 AS CHAR)) = 0;


9. IMPORTANT SQL CONCEPTS
---------------------------------------------------------

Concept             Purpose
---------------------------------------------------------
CAST()              Converts numeric data to string
LOCATE()            Finds the position of a character
SUBSTRING()         Extracts part of a string
CONCAT()            Combines strings
CASE WHEN           Handles conditional logic
REGEXP_REPLACE()    Replaces matching characters
UNSIGNED            Converts the result to a number


10. COMMON MISTAKES
---------------------------------------------------------

1. Replacing every occurrence of 6 instead of only
   the first occurrence.

2. Forgetting that changing the leftmost 6 gives
   the maximum possible number.

3. Forgetting to convert the resulting string
   back into a numeric value.

4. Not handling a number containing only 9s.

5. Changing a 9 into 6, which decreases the number.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Find the maximum number by changing at most
   one digit from 6 to 9.

2. Find the minimum number by changing at most
   one digit from 9 to 6.

3. Count the number of occurrences of digit 6.

4. Replace only the first occurrence of a character
   in a string.

5. Find the first occurrence of a specified digit
   using LOCATE().


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important SQL string-processing
pattern:

NUMBER
   |
CAST TO STRING
   |
FIND FIRST OCCURRENCE
   |
REPLACE ONE CHARACTER
   |
CONVERT BACK TO NUMBER

String functions can be useful when solving problems
involving numeric transformations, data cleansing,
formatting and validation.


