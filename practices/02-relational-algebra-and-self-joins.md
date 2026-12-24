# 02 - Relational Algebra and SQL with Self-Joins

> Summary of exercise sheet 02 of Databases 1. Not official material.

## Setting
The sheet repeats the questions of sheet 01 and adds harder ones, each to be answered both in relational algebra and in SQL. Tables: a preference table `LIKES(name, fruits)`, an employee table `EMP(empno, ename, job, mgr, sal, comm, deptno, ...)` where `mgr` points to another employee's `empno`, and `DEPT(deptno, dname, loc)`. Algebra queries can be tried in the browser tool RelaX, which uses set semantics and case-sensitive relation names.

## Counting with self-joins (tasks 8-11)
Without aggregate functions, "at least $k$ different values" is written with $k$ copies of the table.

> **Method (at least k).** Join $k$ copies on the same person and require all $k$ values to be pairwise different.

> **Method (at most k / exactly k).** At most $k$ = everyone minus "at least $k+1$". Exactly $k$ = "at least $k$" minus "at least $k+1$".

> **Example.** `Speaks(person, lang)`: people speaking at least two languages.

```sql
SELECT DISTINCT s1.person
FROM   Speaks s1, Speaks s2
WHERE  s1.person = s2.person AND s1.lang <> s2.lang;
```

In algebra: $\pi_{s1.person}(\sigma_{s1.person = s2.person \wedge s1.lang \neq s2.lang}(\rho_{s1}(Speaks) \times \rho_{s2}(Speaks)))$. For "at least three", add a third copy and three inequalities.

## Following a reference inside one table (tasks 16-19, 24-25)
`mgr` refers to another row of the same table, so "the manager of e" means a second copy of EMP.

> **Method (self-join on a reference).** Name the copies by role (`boss`, `worker`), join with `boss.empno = worker.mgr`, and put the condition on the right copy.

```sql
-- staff who earn more than their direct boss
SELECT w.ename
FROM   Staff w, Staff b
WHERE  w.mgr = b.empno AND w.sal > b.sal;
```

| Question | Shape |
|---|---|
| subordinates of a named person | 2 copies, name condition on the boss copy |
| people who manage someone but have another job title | 2 copies, `DISTINCT` on the boss |
| boss of the boss is X | 3 copies chained by two `mgr = empno` conditions |
| has a subordinate with salary > s | 2 copies, condition on the worker copy |
| has *no* such subordinate | all employees minus the previous result |

> **Mistake.** Mixing up the copies: `w.mgr = b.empno` makes `b` the boss. Writing `w.empno = b.mgr` silently swaps the roles and answers a different question.

## Joining two tables (tasks 20-23, 26-27)
Employee and department information is connected by `deptno`.

- Location is A or B: join, then `loc IN ('A', 'B')`.
- Location is neither: join, then `loc NOT IN (...)`.
- High salary *or* department in city C: a join plus an OR condition, or the union of two queries.
- Departments with no employee: $\pi_{deptno}(DEPT) \setminus \pi_{deptno}(EMP)$.
- Departments with no employee of a given job: all departments minus those that have one.

> **Pitfall.** "Departments without X" can never be found with a join plus a `<>` condition: a department with one X and one non-X employee would still appear. Negation needs a difference.

## Maximum without aggregates (task 28)
> **Method (maximum by difference).** The rows that are *not* maximal are those that are smaller than some other row; subtract them from all rows.

$$\pi_{name}(R) \setminus \pi_{r1.name}(\sigma_{r1.val < r2.val}(\rho_{r1}(R) \times \rho_{r2}(R)))$$

> **Example.** Highest-scoring players in `Score(player, pts)`: all players minus `SELECT a.player FROM Score a, Score b WHERE a.pts < b.pts`.

## From SQL to algebra
A single-block SQL query maps to $`\pi_{SELECT}(\sigma_{WHERE}(\rho_{a}(R) \times \rho_{b}(S)))`$; aliases become $\rho$, MINUS/UNION/INTERSECT become $\setminus, \cup, \cap$.

## Methods
- At least k values per person: k-fold self-join with pairwise `<>`.
- At most / exactly k: difference with the "at least k+1" query.
- Hierarchies in one table: self-join with role-named aliases, one copy per level.
- Combining two tables: join on the shared key, then filter.
- "No ... exists": all candidates minus those that have one.
- Maximum: all rows minus rows smaller than some other row.
