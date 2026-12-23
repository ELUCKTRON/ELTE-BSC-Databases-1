# 08 - Introduction to PL/SQL Functions and Procedures

> Summary of exercise sheet 08 of Databases 1. Not official material.

## Setting
The sheet introduces PL/SQL, Oracle's procedural extension of SQL. Six small subprograms with fixed names and signatures are to be written: a prime test, a Fibonacci printer, greatest common divisor, factorial, counting occurrences of a substring, and summing numbers in a string. The compulsory part uses the prime function inside a query to store the employees whose number is prime.

## Building blocks
```sql
CREATE OR REPLACE FUNCTION name(p1 INTEGER, p2 VARCHAR2) RETURN NUMBER IS
  v_local NUMBER := 0;          -- declarations
BEGIN
  ...                           -- statements
  RETURN v_local;
END;
/
```
A **procedure** has the same form without `RETURN type` and is started with `EXECUTE name(args);` or `CALL name(args);`. A **function** can be used inside SQL: `SELECT name(5) FROM dual;` (`dual` is a one-row dummy table).

| Construct | Syntax |
|---|---|
| assignment | `v := v + 1;` |
| condition | `IF c THEN ... ELSIF c2 THEN ... ELSE ... END IF;` |
| counting loop | `FOR i IN 1..n LOOP ... END LOOP;` (`REVERSE` counts down) |
| general loop | `LOOP ... EXIT WHEN c; END LOOP;` |
| early exit | `EXIT;` leaves the loop, `RETURN x;` leaves the function |
| output | `DBMS_OUTPUT.PUT_LINE(text);` |
| string concat | `a \|\| b` |

> **Mistake.** Output from `DBMS_OUTPUT` is invisible until `SET SERVEROUTPUT ON` is run in the session.

> **Note.** The loop variable of a FOR loop is declared implicitly; it must not be assigned inside the loop.

## Exercise patterns
> **Method (prime test).** Return 0 for $n < 2$; otherwise try divisors $2 \dots \lfloor\sqrt{n}\rfloor$ with `MOD(n, i) = 0` and return 0 at the first hit; return 1 if none divides.

Stopping at $\sqrt{n}$ instead of $n/2$ matters for the large test value: any composite $n$ has a divisor at most $\sqrt{n}$.

> **Method (Fibonacci, iterative).** Keep the last two values in two variables; in each step compute their sum and shift both forward. Handle the first two positions separately.

> **Example.** With $f_1 = 0, f_2 = 1$: step 3 gives 1, step 4 gives 2, step 5 gives 3, step 6 gives 5.

> **Method (gcd).** Euclid: while $b \neq 0$, replace $(a, b)$ by $(b, a \bmod b)$; the final $a$ is the gcd. Trying all candidates downwards from $\min(a,b)$ also works but is slow.

> **Example.** $\gcd(84, 36)$: $(84,36) \to (36,12) \to (12,0)$, so the answer is 12.

> **Method (factorial).** Start with 1 and multiply by $2, 3, \dots, n$ in a FOR loop.

> **Method (count occurrences).** Slide a window: for each start position $i$ from 1 to `LENGTH(s) - LENGTH(t) + 1` compare `SUBSTR(s, i, LENGTH(t))` with `t`.

> **Example.** In `'xaxaxa'` the substring `'xa'` matches at positions 1, 3 and 5, so the count is 3. Overlapping matches are counted (`'aaa'` contains `'aa'` twice).

> **Method (sum of numbers in a string).** Walk through the string; collect characters into a buffer until a `+`, then add `TO_NUMBER(buffer)` to the sum and clear the buffer; add the last buffer after the loop. `TO_NUMBER` ignores surrounding spaces and accepts a leading minus.

> **Example.** `' 3 + 10 + -2'` gives buffers `' 3 '`, `' 10 '`, `' -2'`, sum 11.

## Using a function inside SQL
```sql
CREATE TABLE OddPrimes AS
SELECT id, label FROM Item WHERE prim(id) = 1 AND MOD(id, 2) = 1;
```
The function is called once per row, like a built-in function.

## Preview: reading data into variables
`SELECT COUNT(*), AVG(x) INTO v_cnt, v_avg FROM t WHERE ...;` stores a one-row result in variables. Weekday names in a fixed language: `TO_CHAR(d, 'Day', 'nls_date_language=english')`, compared with `LIKE 'Monday%'` because of padding.

## Methods
- Function vs. procedure: function returns a value and is usable in SELECT; procedure is run with EXECUTE/CALL and prints.
- Number theory loops: divisor search up to the square root, Euclid's algorithm, running product.
- Sequences: two-variable sliding update.
- String scanning: `SUBSTR` window with `LENGTH`, buffer plus `TO_NUMBER` on separators.
- Testing: `SELECT f(...) FROM dual;` and `SET SERVEROUTPUT ON` before EXECUTE.
