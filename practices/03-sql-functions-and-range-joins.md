# 03 - Built-in SQL Functions and Range Joins

> Summary of exercise sheet 03 of Databases 1. Not official material.

## Setting
The sheet uses the employee table `EMP`, the department table `DEPT`, and a new table `SAL_CAT(category, lowest_sal, highest_sal)` that splits salaries into ranges. Tasks 1-18 each exercise one Oracle built-in function; tasks 19-20 return to relational algebra. A warm-up task asks for (employee, manager) name pairs whose names have the same length, stored as a new table with `CREATE TABLE ... AS SELECT`.

## Numeric functions
| Function | Result | Example |
|---|---|---|
| `MOD(a, b)` | remainder of a / b | `MOD(17, 5) = 2` |
| `SQRT(x)` | square root | `SQRT(49) = 7` |
| `ROUND(x, d)` | round to d decimals; negative d rounds left of the point | `ROUND(3.456, 1) = 3.5`, `ROUND(1650, -3) = 2000` |
| `TRUNC(x, d)` | cut off without rounding | `TRUNC(3.99) = 3` |

> **Example.** Divisible by 7: `WHERE MOD(points, 7) = 0`. Even category: `MOD(category, 2) = 0`.

## String functions
| Function | Result |
|---|---|
| `SUBSTR(s, pos, len)` | part of `s`; a negative `pos` counts from the end |
| `INSTR(s, t, start, n)` | position of the n-th occurrence of `t`, or 0 |
| `LENGTH(s)` | number of characters |
| `RPAD(s, n, c)` | pad `s` on the right with `c` up to length `n` |

| Question | Condition |
|---|---|
| second letter is X | `SUBSTR(name, 2, 1) = 'X'` |
| last three letters | `SUBSTR(name, -3)` |
| X in the next-to-last position | `SUBSTR(name, -2, 1) = 'X'` |
| X occurs at least twice | `INSTR(name, 'X', 1, 2) > 0` |

> **Example (bar chart).** One `*` per hundred after rounding to hundreds: `RPAD('*', ROUND(amount, -2) / 100, '*')`. For `amount = 340` this gives `***`.

> **Pitfall.** In Oracle the empty string is NULL, so `RPAD('', n, '*')` is NULL. Start the padding from a one-character string, as above; a value that rounds to 0 then yields NULL instead of an empty bar.

## Date functions
| Function | Use |
|---|---|
| `TO_DATE('2020.05.01', 'YYYY.MM.DD')` | text to date |
| `TO_CHAR(d, 'Month')`, `TO_CHAR(d, 'day')` | name of month / weekday |
| `SYSDATE` | current date and time |
| `d1 - d2` | difference in days (may have a fractional part, use `TRUNC`) |
| `LAST_DAY(d)` | last day of `d`'s month |
| `TRUNC(d, 'month')` | first day of `d`'s month |

> **Pitfall.** `TO_CHAR(d, 'day')` pads names to the longest weekday, so `= 'monday'` fails; compare with `LIKE 'monday%'` or use `TRIM`. The result depends on the session language (`ALTER SESSION SET nls_date_language = 'english'`).

> **Example.** Weekday on which the month of an order date ended: `SELECT TO_CHAR(LAST_DAY(odate), 'day') FROM Orders WHERE id = 5;`

Differences between two rows' dates need two copies of the table: `SELECT a.d - b.d FROM T a, T b WHERE a.id = 1 AND b.id = 2;`

## Joining on a range instead of equality
`SAL_CAT` has no common column with `EMP`; an employee belongs to the category whose interval contains the salary.

> **Method (range join).** Join with `value BETWEEN low AND high` instead of `=`, then filter on the category.

```sql
-- products in price band 2 or higher, in a category whose name contains 'o'
SELECT p.name, b.band
FROM   Product p, PriceBand b, Category c
WHERE  p.price BETWEEN b.low AND b.high
  AND  p.cat = c.id AND c.cname LIKE '%o%' AND b.band >= 2;
```

## Back to algebra: "has one" vs "has none" (tasks 19-20)
> **Method.** "Groups that have a member with property P": join and select. "Groups with no such member": all groups minus the first result. In SQL: `MINUS`, or `NOT IN` / `<> ALL` with a subquery.

> **Example.** Shops without any product in price band 1:

```sql
SELECT sname FROM Shop
MINUS
SELECT s.sname FROM Shop s JOIN Product p ON p.shop = s.id, PriceBand b
WHERE  p.price BETWEEN b.low AND b.high AND b.band = 1;
```

RelaX writes `EXCEPT` instead of `MINUS` and translates SQL into algebra, which helps to see the correspondence.

## Methods
- Arithmetic tests: `MOD`, `ROUND`/`TRUNC` with negative digits for rounding to tens, hundreds, thousands.
- String tests: `SUBSTR` with negative start, `INSTR` with occurrence count, `LENGTH`, `RPAD` for text bars.
- Dates: `TO_DATE`/`TO_CHAR` with format masks, subtraction in days, `LAST_DAY`, `TRUNC(d, 'month')`.
- Lookup tables with intervals: join with `BETWEEN`.
- Absence of a property: difference (`MINUS`/`EXCEPT`) or `NOT IN`.
