```sql
/*
=========================================================
LeetCode Problem : 1324
Problem Name     : Print Words Vertically
Difficulty       : Medium
Topics           : String Functions, Recursive CTE,
                   SUBSTRING(), LENGTH(), CONCAT()
Database         : MySQL 8.0+

GitHub Path:
06-LeetCode/Medium/1324-print-words-vertically.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given a string s containing words separated
by single spaces.

Write a SQL solution to print the words vertically.

The vertical output is created by placing each word
in a separate column and reading characters from
top to bottom.

Requirements:

1. Each character of a word appears in its respective
   vertical position.
2. If a word is shorter than the longest word,
   treat the missing positions as spaces.
3. Remove trailing spaces from every output row.
4. Return the vertical rows in top-to-bottom order.


2. TABLE STRUCTURE
---------------------------------------------------------

This problem provides a single string input:

s

There is no database table to query.

Example input:

s = 'HOW ARE YOU'


3. SAMPLE DATA
---------------------------------------------------------

Input:

HOW ARE YOU

The words are:

HOW
ARE
YOU

Arrange the words vertically:

H A Y
O R O
W E U

Each row represents one vertical output string.


4. EXPECTED OUTPUT
---------------------------------------------------------

HAY
ORO
WEU


5. RECOMMENDED SQL SOLUTION USING RECURSIVE CTE
---------------------------------------------------------

MySQL does not provide a direct SQL function for
printing words vertically.

We can use a recursive CTE to generate character
positions and then construct each output row.

For the example, we first create a word-position
representation.

WITH RECURSIVE positions AS
(
    SELECT 1 AS pos

    UNION ALL

    SELECT pos + 1
    FROM positions
    WHERE pos < 3
),

words AS
(
    SELECT
        1 AS word_pos,
        'HOW' AS word

    UNION ALL

    SELECT
        2,
        'ARE'

    UNION ALL

    SELECT
        3,
        'YOU'
)

SELECT
    p.pos,
    GROUP_CONCAT(
        SUBSTRING(w.word, p.pos, 1)
        ORDER BY w.word_pos
        SEPARATOR ''
    ) AS vertical_word

FROM positions p

JOIN words w
    ON CHAR_LENGTH(w.word) >= p.pos

GROUP BY p.pos

ORDER BY p.pos;


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: UNDERSTAND THE INPUT

Input:

HOW ARE YOU

There are three words:

Word 1 = HOW
Word 2 = ARE
Word 3 = YOU

Each word must be placed vertically.

STEP 2: GENERATE CHARACTER POSITIONS

We use a recursive CTE to generate positions.

SQL:

WITH RECURSIVE positions AS
(
    SELECT 1 AS pos

    UNION ALL

    SELECT pos + 1
    FROM positions
    WHERE pos < 3
)

Result:

pos
---
1
2
3

These positions represent character positions
within each word.

STEP 3: STORE WORDS WITH THEIR POSITIONS

SQL:

WITH words AS
(
    SELECT 1 AS word_pos, 'HOW' AS word
    UNION ALL
    SELECT 2, 'ARE'
    UNION ALL
    SELECT 3, 'YOU'
)

Result:

word_pos | word
----------------
1        | HOW
2        | ARE
3        | YOU

STEP 4: EXTRACT CHARACTERS

We use SUBSTRING() to extract the character
at each position.

SQL:

SUBSTRING(w.word, p.pos, 1)

For position 1:

HOW -> H
ARE -> A
YOU -> Y

Result:

HAY

For position 2:

HOW -> O
ARE -> R
YOU -> O

Result:

ORO

For position 3:

HOW -> W
ARE -> E
YOU -> U

Result:

WEU

STEP 5: COMBINE CHARACTERS

We use GROUP_CONCAT() to combine the characters
from each word in their original order.

SQL:

GROUP_CONCAT(
    SUBSTRING(w.word, p.pos, 1)
    ORDER BY w.word_pos
    SEPARATOR ''
)

STEP 6: ORDER THE OUTPUT

We use:

ORDER BY p.pos

This ensures that the vertical strings are returned
from the first character position to the last.


7. ALTERNATIVE SQL SOLUTION USING RECURSIVE CTE
---------------------------------------------------------

The following example uses a different approach
to generate the character positions.

WITH RECURSIVE character_positions AS
(
    SELECT 1 AS pos

    UNION ALL

    SELECT pos + 1
    FROM character_positions
    WHERE pos < 10
),

words AS
(
    SELECT 1 AS word_pos, 'HOW' AS word
    UNION ALL
    SELECT 2, 'ARE'
    UNION ALL
    SELECT 3, 'YOU'
)

SELECT
    cp.pos,

    GROUP_CONCAT(
        COALESCE(SUBSTRING(w.word, cp.pos, 1), ' ')
        ORDER BY w.word_pos
        SEPARATOR ''
    ) AS vertical_word

FROM character_positions cp

CROSS JOIN words w

GROUP BY cp.pos

HAVING MAX(CHAR_LENGTH(w.word)) >= cp.pos

ORDER BY cp.pos;


8. ALTERNATIVE SQL SOLUTION USING STRING FUNCTIONS
---------------------------------------------------------

We can also use SUBSTRING(), CHAR_LENGTH()
and GROUP_CONCAT() to construct the vertical output.

SELECT
    GROUP_CONCAT(
        SUBSTRING(word, pos, 1)
        ORDER BY word_pos
        SEPARATOR ''
    ) AS vertical_word
FROM
(
    SELECT 1 AS word_pos, 'HOW' AS word, 1 AS pos
    UNION ALL
    SELECT 2, 'ARE', 1
    UNION ALL
    SELECT 3, 'YOU', 1
) x
GROUP BY pos;


9. IMPORTANT SQL CONCEPTS
---------------------------------------------------------

Concept             Purpose
---------------------------------------------------------
Recursive CTE       Generates character positions
SUBSTRING()         Extracts individual characters
CHAR_LENGTH()       Finds the length of a word
GROUP_CONCAT()      Combines characters into a string
ORDER BY            Maintains original word order
CROSS JOIN          Generates word-position combinations
HAVING              Filters positions beyond word lengths
UNION ALL           Combines recursive and initial rows


10. COMMON MISTAKES
---------------------------------------------------------

1. Extracting characters without maintaining
   the original word order.

2. Forgetting that words can have different lengths.

3. Returning trailing spaces in output strings.

4. Using LENGTH() without considering character
   encoding when working with multibyte characters.

5. Generating too few character positions.

6. Forgetting to order the vertical output rows.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Print words vertically for the input:
   'TO BE OR NOT TO BE'.

2. Find the longest word in a sentence.

3. Extract the nth character from every word.

4. Generate a character-position sequence using
   a recursive CTE.

5. Convert a row-based string into a vertical format.


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important SQL string-processing
pattern:

INPUT STRING
    |
SEPARATE WORDS
    |
GENERATE CHARACTER POSITIONS
    |
EXTRACT CHARACTERS
    |
GROUP_CONCAT()
    |
VERTICAL OUTPUT

Recursive CTEs and string functions can be useful
in data transformation, text processing, reporting
and data engineering tasks.

