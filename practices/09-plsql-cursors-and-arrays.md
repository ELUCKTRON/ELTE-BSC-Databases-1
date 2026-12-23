# 09 - PL/SQL with Queries, Cursors and Associative Arrays

> Summary of exercise sheet 09 of Databases 1. Not official material.

## Setting
The subprograms now read and change table data. Six tasks: average salary of a salary category (function), count and average for a given hiring weekday, the jobs of one department joined into one string, the first $n$ primes in an array, every second employee in an array, and a salary update by category. The compulsory part runs the update procedure on a private copy of the employee table. A provided checker procedure compares a subprogram's printed output character by character with the expected one, so output format matters.

## SELECT ... INTO (tasks 1-2)
> **Rule.** `SELECT expr1, expr2 INTO v1, v2 FROM ... WHERE ...;` copies a single-row result into variables. No row raises `NO_DATA_FOUND`, more than one row raises `TOO_MANY_ROWS`.

Aggregates without GROUP BY always return exactly one row, so they are safe with INTO.

```sql
CREATE OR REPLACE FUNCTION band_avg(p_band INTEGER) RETURN NUMBER IS
  v NUMBER;
BEGIN
  SELECT AVG(p.price) INTO v
  FROM   Product p, PriceBand b
  WHERE  p.price BETWEEN b.low AND b.high AND b.band = p_band;
  RETURN v;
END;
```

> **Pitfall.** `TO_CHAR(d, 'Day')` pads to the longest day name, so compare with `LIKE p_day || '%'`. Fix the language with `TO_CHAR(d, 'Day', 'nls_date_language=english')` to get the same result on every server.

## Cursors (tasks 3, 5)
A cursor is a named query whose rows are processed one at a time.

```sql
CURSOR c IS SELECT job FROM Emp WHERE deptno = p_dept ORDER BY ename;
r c%ROWTYPE;              -- record with the cursor's columns
...
OPEN c;
LOOP
  FETCH c INTO r;
  EXIT WHEN c%NOTFOUND;
  ...
END LOOP;
CLOSE c;
```

| Attribute | Meaning |
|---|---|
| `c%NOTFOUND` / `c%FOUND` | last FETCH returned no row / a row |
| `c%ROWCOUNT` | number of rows fetched so far |
| `c%ISOPEN` | whether the cursor is open |

The **cursor FOR loop** `FOR r IN c LOOP ... END LOOP;` opens, fetches and closes automatically.

> **Method (joined string).** Append each value plus a separator to a string variable; after the loop remove the trailing separator with `SUBSTR(s, 1, LENGTH(s) - 1)`.

> **Example.** Rows `red`, `green`, `blue` produce `red-green-blue-`, trimmed to `red-green-blue`.

## Associative arrays (tasks 4-5)
```sql
TYPE int_tab IS TABLE OF INTEGER INDEX BY BINARY_INTEGER;
t int_tab;
t(t.COUNT + 1) := 7;      -- append
```
`COUNT`, `FIRST`, `LAST` give size and boundary indices; elements can also be records (`TABLE OF c%ROWTYPE`).

> **Method (first n primes).** Test candidates 2, 3, 4, ... with the prime function from the previous sheet, append each prime and add it to a running sum, and stop when `COUNT = n`; print `t(t.LAST)` and the sum.

> **Example.** For $n = 5$: primes 2, 3, 5, 7, 11; last 11, sum 28.

> **Method (every second row).** In a cursor FOR loop, store the record when `MOD(c%ROWCOUNT, 2) = 1`; the next-to-last stored element is `t(t.COUNT - 1)`.

## Updating from PL/SQL (task 6)
Two ways to raise the salaries of a category by the minimum salary of each employee's own department:
1. **One UPDATE with a correlated subquery:** `UPDATE Emp e SET sal = sal + (SELECT MIN(sal) FROM Emp WHERE deptno = e.deptno) WHERE sal BETWEEN (lower bound) AND (upper bound);`
2. **Cursor with FOR UPDATE:** declare the cursor `... FOR UPDATE OF sal`, compute the increment per row with SELECT INTO, then `UPDATE ... WHERE CURRENT OF c`.

> **Pitfall.** In the cursor version, the minimum is read while earlier rows of the same department have already been raised. The single UPDATE evaluates all subqueries on the original data; the cursor version may give different results.

After the update, print the new average (`SELECT AVG(sal) INTO ...`). The procedure may end with `ROLLBACK` so it can be rerun on unchanged data; for the compulsory table, run it and `COMMIT`.

## Methods
- One-row query results: `SELECT ... INTO`, safe with aggregates.
- Row-by-row processing: explicit cursor with OPEN/FETCH/EXIT WHEN %NOTFOUND/CLOSE, or cursor FOR loop.
- Building output strings: concatenate with separator, trim the last one.
- Collections: `TABLE OF ... INDEX BY BINARY_INTEGER`, append at `COUNT + 1`.
- Position-based selection: `%ROWCOUNT` with MOD.
- Updates: correlated UPDATE, or `FOR UPDATE` cursor with `WHERE CURRENT OF`; ROLLBACK for repeatable tests.
