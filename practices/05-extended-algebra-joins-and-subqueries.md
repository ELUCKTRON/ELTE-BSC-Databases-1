# 05 - Extended Relational Algebra, Joins and Subqueries

> Summary of exercise sheet 05 of Databases 1. Not official material.

## Setting
The sheet comes in three parts. Exercises 1-4 translate between SQL and extended relational algebra on two small tables `R(A,B,C)` and `S(C,D)` and evaluate expressions by hand. The remaining exercises are harder queries on the employee, department, salary-category and preference tables, each in SQL and algebra. The first query of exercise 1, written in SQL, is stored as a table for the compulsory part.

## Extended operators (bag semantics)
In the extended algebra relations are bags (duplicates allowed), as in SQL.

| Operator | Meaning | SQL counterpart |
|---|---|---|
| $\delta(R)$ | remove duplicates | `DISTINCT` |
| $\tau_{L}(R)$ | sort by list $L$ | `ORDER BY` |
| $\gamma_{G;\ agg \to name}(R)$ | group by $G$, compute aggregates | `GROUP BY` + aggregates |
| $\pi_{A+B \to E}(R)$ | extended projection with expressions and renaming | `SELECT A+B AS E` |
| $\pi_L(R)$ | projection that keeps duplicates | `SELECT` without DISTINCT |

> **Example.** Bag $`R(A,B) = \{(1,2), (1,3), (2,2), (2,2)\}`$. Then $`\delta(R) = \{(1,2),(1,3),(2,2)\}`$; $`\gamma_{A;\ SUM(B) \to s}(R) = \{(1,5),(2,4)\}`$; $`\pi_{A+B \to E}(R) = \{3,4,4,4\}`$; $`\gamma_{\ COUNT(*) \to n}(R) = \{4\}`$.

> **Method (evaluating by hand).** Apply the innermost operator first; write down every intermediate bag with its duplicates; only $\delta$ and $\gamma$ remove or merge rows.

> **Pitfall.** $\gamma$ with grouping attributes but no aggregate is a duplicate-free projection: $\gamma_A(R) = \delta(\pi_A(R))$.

## Translating between SQL and algebra (exercises 1-2)
> **Method.** FROM gives products or joins, WHERE a selection, GROUP BY with aggregates a $\gamma$, HAVING a selection on the $\gamma$ result, SELECT a projection, DISTINCT a $\delta$, ORDER BY a $\tau$.

```sql
SELECT A, AVG(D) AS av FROM R, S WHERE B >= 2 GROUP BY A HAVING AVG(D) > 10;
```
corresponds to $\sigma_{av > 10}(\gamma_{A;\ AVG(D) \to av}(\sigma_{B \ge 2}(R \times S)))$.

Subqueries become joins or differences:

| SQL | Algebra |
|---|---|
| `C IN (SELECT C FROM S WHERE D = 1)` | join with $\pi_C(\sigma_{D=1}(S))$ |
| `C NOT IN (SELECT C FROM S)` | $R \bowtie (\pi_C(R) \setminus \pi_C(S))$ |
| `NOT EXISTS (SELECT * FROM S WHERE R.C = S.C)` | same as NOT IN here |

## Typical query patterns (exercises 5-10)
> **Method (per-group maximum).** Compute the maximum per group with $\gamma$, rename the group column, and join it back to the table on group and value.

```sql
-- top-scoring student in each class
SELECT s.class, s.name, s.score
FROM   Student s,
       (SELECT class, MAX(score) AS m FROM Student GROUP BY class) t
WHERE  s.class = t.class AND s.score = t.m;
```

> **Method (relational division, "likes every").** Either compare counts, `HAVING COUNT(item) = (SELECT COUNT(DISTINCT item) FROM T)`, or without grouping: build all (person, item) pairs, subtract the real pairs to get what is *missing*, and remove everyone who misses something.

$$Missing = \pi_{p, i}(\pi_p(T) \times \pi_i(T)) \setminus T, \qquad Answer = \pi_p(T) \setminus \pi_p(Missing)$$

> **Method (aggregate over a subset).** "Lowest salary among people who have a subordinate": first restrict to the subset (`empno IN (SELECT mgr ...)` or a join with the renamed `mgr` column), then aggregate, then join the single value with the range table.

> **Method (values occurring in only one group).** `GROUP BY job HAVING COUNT(DISTINCT deptno) = 1`, then join back to get the department name. In algebra, project to (job, deptno) *before* counting so duplicates do not inflate the count.

> **Method (comparing with an overall value).** Build two temporary results with `WITH` (per-group average and overall average), then join them; the overall one has a single row, so a product suffices.

```sql
WITH g AS (SELECT class, AVG(score) a FROM Student GROUP BY class),
     o AS (SELECT AVG(score) oa FROM Student)
SELECT class, ROUND(a), ROUND(oa), ROUND(a - oa) AS diff FROM g, o;
```

Grouping by a computed value (only in SQL, since the algebra has no built-in functions): `GROUP BY TO_CHAR(hiredate, 'Month') HAVING COUNT(*) >= 2`.

> **Mistake.** "Groups with at least one member in category 1" written as a join returns a group once per matching member; add DISTINCT or use `IN`.

## Methods
- Bag evaluation of $\delta, \tau, \gamma$, extended projection by hand.
- SQL to algebra: FROM-WHERE-GROUP BY-HAVING-SELECT maps to $\times, \sigma, \gamma, \sigma, \pi$.
- IN / NOT IN / NOT EXISTS: join with, or subtract, the projected subquery.
- Maximum per group: aggregate, then join back on group and value.
- "For all": count comparison or "all pairs minus existing pairs".
- Multi-step queries: `WITH` blocks or inline views.
