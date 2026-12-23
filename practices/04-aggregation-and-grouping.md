# 04 - Aggregation and Grouping

> Summary of exercise sheet 04 of Databases 1. Not official material.

## Setting
All tasks use `EMP`, `DEPT` and the salary-range table `SAL_CAT`. They ask for totals, averages and counts, first over the whole table, then per group, then only for groups that pass a test. Each query is to be written in SQL and in extended relational algebra. A warm-up task stores the average salary per department as a new table.

## Aggregate functions, NULLs and empty sets
| Expression | Counts / computes |
|---|---|
| `COUNT(*)` | all rows |
| `COUNT(col)` | rows where `col` is not NULL |
| `COUNT(DISTINCT col)` | different non-NULL values |
| `SUM`, `AVG`, `MIN`, `MAX` | over the non-NULL values; `DISTINCT` allowed |

> **Rule (NULLs).** Aggregates skip NULLs; on an empty input `COUNT` gives 0 and every other aggregate gives NULL.

> **Example.** Values of `bonus` are 100, NULL, 100: `COUNT(*) = 3`, `COUNT(bonus) = 2`, `COUNT(DISTINCT bonus) = 1`, `SUM(bonus) = 200`, `AVG(bonus) = 100` (not 66.7).

## Whole-table aggregates (tasks 1-5)
One result row: `SELECT MAX(sal) FROM ...`, `SUM`, `AVG` with a WHERE filter first, `COUNT(DISTINCT job)` for "how many different", `COUNT(*) ... WHERE sal > x` for "how many with property".

## GROUP BY (tasks 6-8)
> **Rule (GROUP BY).** Rows with equal values in the grouping columns form one group; the result has one row per group. Every SELECT column must be a grouping column or inside an aggregate.

In extended algebra: $`\gamma_{deptno,\ AVG(sal) \to avg\_sal}(EMP)`$.

> **Example.** Number of books and average price per publisher city:

```sql
SELECT p.city, COUNT(*) AS n, ROUND(AVG(b.price)) AS avg_price
FROM   Book b, Publisher p
WHERE  b.pub = p.id
GROUP  BY p.city;
```

> **Mistake.** Selecting `d.deptno, loc, AVG(sal)` but grouping only by `d.deptno` is an error in Oracle, even if each department has one location. Add `loc` to the GROUP BY.

## HAVING (tasks 9-14)
> **Rule (WHERE vs HAVING).** WHERE filters single rows *before* grouping; HAVING filters whole groups *after* grouping and may use aggregates.

Order of evaluation: FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY.

| Question | HAVING condition |
|---|---|
| groups whose average exceeds x | `AVG(sal) > x` |
| groups with at least 4 members | `COUNT(*) >= 4` |
| categories with exactly 3 members | `COUNT(*) = 3` |
| categories whose members all share one department | `COUNT(DISTINCT deptno) = 1` |

> **Example.** Price bands (joined with `BETWEEN`) whose products all come from a single supplier:

```sql
SELECT b.band
FROM   Product p JOIN PriceBand b ON p.price BETWEEN b.low AND b.high
GROUP  BY b.band
HAVING COUNT(DISTINCT p.supplier) = 1;
```

In algebra, HAVING is a selection applied after $\gamma$: $`\sigma_{n \ge 4}(\gamma_{deptno,\ COUNT(*) \to n,\ AVG(sal) \to a}(EMP))`$.

## Grouping inside a subquery (tasks 15-16)
"Departments with at least two employees in category 1": group and count in a subquery, then use `deptno IN (subquery)` in the outer query to fetch names and locations.

## Grouping by an expression (task 17)
The grouping key can be computed: `GROUP BY MOD(id, 2)` splits rows into even and odd. `DECODE(expr, v1, r1, v2, r2)` (or `CASE`) turns the key into a label.

```sql
SELECT DECODE(MOD(id, 2), 0, 'even', 'odd') AS parity, COUNT(*)
FROM   Member GROUP BY MOD(id, 2);
```

## Text bars and empty groups (tasks 18-19)
- A bar with one `#` per 200: `RPAD('#', ROUND(AVG(sal) / 200), '#')`.
- Groups with no rows never appear after an inner join. To list departments without employees, use an outer join so the department row survives with NULLs, then `COUNT(empno)` gives 0 and `NVL(SUM(sal), 0)` turns the NULL sum into 0.

> **Pitfall.** With the outer join, `COUNT(*)` would count the NULL-padded row as 1; count a column of the employee side instead.

## Methods
- Totals over the whole table: aggregate without GROUP BY.
- Per-group values: GROUP BY all non-aggregated SELECT columns; algebra $\gamma$.
- Conditions on groups: HAVING with an aggregate; on rows: WHERE.
- "All in the same X": `COUNT(DISTINCT X) = 1`.
- Range categories: join with `BETWEEN`, then group by the category.
- Computed groups: GROUP BY an expression, label with DECODE.
- Groups that may be empty: outer join plus `COUNT(col)` and `NVL`.
