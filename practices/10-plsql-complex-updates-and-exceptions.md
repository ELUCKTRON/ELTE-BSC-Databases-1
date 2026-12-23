# 10 - PL/SQL Procedures: Complex Updates and Exceptions

> Summary of exercise sheet 10 of Databases 1. Not official material.

## Setting
Five subprograms with fixed signatures: two procedures that update salaries (one per department, one through a cursor) and three subprograms that rely on exception handling (weekday of a date string in two formats, reciprocal/square root/factorial of a number, and a sum of `+`-separated values that ignores non-numbers). The compulsory part stores name, hire date and hire weekday of above-average earners, which can reuse the weekday function. A checker procedure compares printed output exactly.

## Task 1: update the first-hired employee of each department
Raise the earliest-hired employee of every department by 100 times the number of *other* employees there; print the new average rounded to 2 decimals; end with ROLLBACK.

> **Method.** One UPDATE with two correlated subqueries: the WHERE picks rows whose date equals the department minimum; the SET counts the department's rows minus one.

```sql
UPDATE Player p
SET    score = score + 100 * ((SELECT COUNT(*) FROM Player WHERE team = p.team) - 1)
WHERE  joined = (SELECT MIN(joined) FROM Player WHERE team = p.team);
```

> **Pitfall.** Two employees hired on the same first day both match; the task's wording allows that, but be aware of it.

## Task 2: update through a cursor
Increase each salary in a given department by 10000 times the number of vowels in the name, print name and new salary, then ROLLBACK.

> **Method.** Cursor `... WHERE deptno = p FOR UPDATE`; for each row count vowels, `UPDATE ... WHERE CURRENT OF c`, and print the new value.

Counting vowels: loop over `SUBSTR(name, i, 1)` and test `IN ('A','E','I','O','U')`, or use `LENGTH(name) - LENGTH(TRANSLATE(name, 'xAEIOU', 'x'))`, which removes the vowels and compares lengths.

> **Example.** `'MONICA'` has O, I, A: 3 vowels, so the increment is 30000.

## Exception handling (tasks 3-5)
```sql
BEGIN
  ...                              -- may raise an error
EXCEPTION
  WHEN ZERO_DIVIDE   THEN ...
  WHEN VALUE_ERROR   THEN ...
  WHEN OTHERS        THEN DBMS_OUTPUT.PUT_LINE(SQLCODE);
END;
```
| Item | Meaning |
|---|---|
| `ZERO_DIVIDE` | division by zero |
| `VALUE_ERROR` | conversion, size or arithmetic error (e.g. overflow) |
| `INVALID_NUMBER` | text not convertible to a number inside SQL |
| `OTHERS` | any error not caught above |
| `SQLCODE`, `SQLERRM` | number and message of the current error |

> **Rule.** When an error is raised, control jumps to the EXCEPTION part of the innermost enclosing block; the rest of that block is skipped. To continue after an error, wrap the risky statement in its own nested `BEGIN ... EXCEPTION ... END;` block.

> **Method (try several formats).** Attempt `TO_DATE(s, 'yyyy.mm.dd')` in an inner block; if it fails, try `'dd.mm.yyyy'` in the handler (or another inner block); if that also fails, return `'wrong format'`. Then format the date with `TO_CHAR(d, 'Day', 'nls_date_language=english')`.

> **Example.** `'2021.03.08'` matches the first format, `'08.03.2021'` the second, both give Monday; `'xyz'` gives `wrong format`.

> **Method (three independent outputs).** Put reciprocal, square root and factorial each in its own inner block, so a failure in one still lets the others print. Print "not defined" for mathematically undefined cases (negative square root, factorial of a negative or non-integer) and `SQLCODE` for runtime errors like division by zero or overflow.

> **Example.** For $n = 0$: reciprocal raises ZERO_DIVIDE (print its code), square root is 0, factorial is 1. For $n = -4$: reciprocal $-0.25$, square root and factorial not defined.

> **Method (robust sum).** As in the earlier string-sum task, split on `+`, but convert each piece inside an inner block whose handler adds 0 instead of failing. Empty pieces between `++` count as 0 too.

> **Example.** `'5 + abc + 2 ++ -1'` gives pieces 5, abc, 2, empty, -1, so the sum is 6.

> **Mistake.** A single handler at the end of the function would stop at the first bad piece and lose the remaining numbers.

## Methods
- Per-group extreme row: correlated `MIN`/`MAX` subquery in WHERE; per-group count in SET.
- Row-wise computed update: `FOR UPDATE` cursor plus `WHERE CURRENT OF`, then print and ROLLBACK.
- Character counting: loop with `SUBSTR`, or length difference after `TRANSLATE`.
- Error handling: `EXCEPTION WHEN ... THEN`, named exceptions, `OTHERS`, `SQLCODE`.
- Keep going after errors: one nested block per risky step.
- Format detection: try conversions in turn and fall back in the handler.
