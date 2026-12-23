# 11 - Recursive Queries: Recursive WITH and CONNECT BY

> Summary of exercise sheet 11 of Databases 1. Not official material.

## Setting
The sheet works on two graph-shaped tables: `FLIGHT(airline, orig, dest, cost)`, a directed graph that contains a cycle, and `PARENTOF(name, parent, money, city)`, a family tree. Five procedures are asked for: all routes between two cities with their total cost, people with a richer descendant, people whose descendants are richer on average, the cycles through a given city, and people with at least two ancestors from their own city. The compulsory part lists all direct and indirect subordinates of one employee who were hired after that employee.

## Route costs: from Datalog to recursive WITH (task 1)
> **Method.** First write Datalog rules for `Reaches(x, y, cost, route)`: a base rule from single flights and a recursive rule that extends a known route by one more flight. Then translate each rule into one branch of a recursive WITH.

```text
Reaches(x, y, c, x-y)        <- Flight(_, x, y, c)
Reaches(x, y, c1+c2, r-y)    <- Reaches(x, z, c1, r) AND Flight(_, z, y, c2) AND x <> y
```

```sql
WITH reach(src, dst, cost, route) AS (
    SELECT frm, too, price, frm || '-' || too FROM Rail
  UNION ALL
    SELECT r.src, t.too, r.cost + t.price, r.route || '-' || t.too
    FROM   reach r, Rail t
    WHERE  r.dst = t.frm AND r.src <> t.too
)
CYCLE src, dst SET is_cycle TO 'Y' DEFAULT 'N'
SELECT DISTINCT route, cost FROM reach WHERE src = 'A' AND dst = 'D';
```
In the procedure, this query becomes a cursor with the two cities as parameters, and a cursor FOR loop prints `route: cost` per row.

> **Pitfall.** Without the `CYCLE` clause (or a condition that blocks revisits), a cyclic graph makes the recursion run forever. Oracle also requires `UNION ALL` in recursive WITH.

> **Example.** Rails A to B (2), B to D (5), A to C (1), C to D (3): routes `A-B-D: 7` and `A-C-D: 4`.

## Hierarchical queries with CONNECT BY
Oracle's older syntax walks a tree from chosen start rows:

```sql
SELECT LEVEL, name, money
FROM   Family
START  WITH name = 'root person'
CONNECT BY PRIOR name = parent;      -- go down: my child has parent = me
```
| Element | Meaning |
|---|---|
| `START WITH cond` | rows where the walk begins (level 1) |
| `CONNECT BY PRIOR a = b` | next row's `b` equals the previous row's `a`; swapping sides walks upward |
| `LEVEL` | depth, 1 for the start row |
| `NOCYCLE`, `CONNECT_BY_ISCYCLE` | stop at, and flag, rows that would close a cycle |
| `CONNECT_BY_ROOT col` | value of `col` in the start row |
| `SYS_CONNECT_BY_PATH(col, '-')` | path from the start row to the current row as a string |
| `CONNECT_BY_ISLEAF` | 1 if the row has no children |

> **Rule.** The start person is at `LEVEL = 1`; descendants are the rows with `LEVEL > 1`. Nobody counts as their own descendant.

## Per-person subtree checks (tasks 2-3)
> **Method.** Loop over all people with a cursor FOR loop; for each one run a CONNECT BY query that starts at that person and aggregates over `LEVEL > 1` (`COUNT(*)` of richer descendants, or `AVG(money)`); print when the condition holds.

> **Example.** A person with 100 whose children have 50 and 80 and a grandchild with 300: a richer descendant exists (count 1), and the descendant average is about 143 > 100.

> **Pitfall.** For people without descendants `AVG` returns NULL, and `NULL > money` is not true, so they are correctly skipped; `COUNT` returns 0.

## Cycles through a city (task 4)
> **Method.** Start the walk at the given city with `CONNECT BY NOCYCLE PRIOR dest = orig`, keep only rows whose `dest = CONNECT_BY_ROOT orig`, and print `SYS_CONNECT_BY_PATH(orig, '-') || '-' || dest`.

> **Example.** Edges X to Y, Y to Z, Z to X: starting at X yields `-X-Y-Z-X` (strip the leading separator for exact output).

## Ancestors from the same city (task 5)
> **Method.** Walk *upward* from each person (`CONNECT BY PRIOR parent = name`), build the city path with `SYS_CONNECT_BY_PATH(city, '-')`, and count how often the person's own city occurs in it; the person contributes one occurrence, so at least 3 means at least two such ancestors. Alternatively count ancestor rows with `LEVEL > 1 AND city = own city`.

> **Mistake.** Counting substring matches in the path can be fooled by city names that contain each other (`York` inside `New York`). Comparing whole values with `city = ...` in the WHERE clause avoids that.

## Methods
- Reachability with accumulated values: Datalog rules, then recursive WITH with `UNION ALL` and a `CYCLE` clause.
- Trees: `START WITH` + `CONNECT BY PRIOR` (direction decides down or up), `LEVEL > 1` for proper descendants or ancestors.
- Per-row subtree statistics: cursor loop plus one hierarchical aggregate query per row.
- Paths and cycles: `SYS_CONNECT_BY_PATH`, `CONNECT_BY_ROOT`, `NOCYCLE`.
- Output procedures: wrap the query in a cursor and print each row.
