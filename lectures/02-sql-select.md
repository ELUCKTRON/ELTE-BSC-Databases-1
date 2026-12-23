# 02 - SQL SELECT Queries

> Summary of lecture 02 of Databases 1. Not official material.

## Why SQL
SQL is declarative: a query describes *what* result is wanted, and the database system decides *how* to compute it (query optimization). This saves the loops and data handling a procedural language would need.

## The basic SELECT-FROM-WHERE block
```sql
SELECT <attributes or expressions>
FROM   <one or more tables>
WHERE  <condition on the rows>;
```

> **Rule (meaning of one-table query).** Take the table in FROM, keep the rows where WHERE is true (selection), then compute the SELECT list (extended projection).

Operationally: a tuple variable walks over every row; if the row passes the WHERE test, the SELECT expressions are evaluated on it and emitted.

- `SELECT *` returns all attributes of the table.
- `expr AS newname` renames an output column.
- Any sensible expression is allowed in SELECT: arithmetic (`price * 1.27 AS gross`) or constants (`'in stock' AS status`).
- Constants are handy when merging data from several sources, e.g. adding the source name as a column.

## Conditions in WHERE
- Logical operators `AND`, `OR`, `NOT`; comparisons `=`, `<>`, `<`, `>`, `<=`, `>=`.
- `attr LIKE pattern` and `NOT LIKE`: in a pattern `%` matches any string, `_` exactly one character.

> **Example.** `WHERE phone LIKE '%-12__'` finds phone numbers ending in a dash, 12 and two more characters.

## NULL and three-valued logic
NULL marks a value that is either unknown (exists but not known) or inapplicable (makes no sense for this row).

> **Rule (comparison with NULL).** Comparing anything with NULL, even NULL itself, gives UNKNOWN, not TRUE or FALSE.

> **Rule (3-valued logic).** Read TRUE = 1, FALSE = 0, UNKNOWN = 1/2; then AND = min, OR = max, NOT x = 1 - x.

> **Rule (output).** A row is in the result only if the WHERE condition is TRUE; FALSE and UNKNOWN both drop it.

> **Pitfall.** `WHERE x < 5 OR x >= 5` does *not* return every row: rows with `x` NULL give max(1/2, 1/2) = 1/2, i.e. UNKNOWN. The law "p OR NOT p is true" fails in 3-valued logic.

## Queries over several tables
List several tables in FROM and connect them in WHERE. When two tables share an attribute name, write `Table.attr`.

> **Rule (meaning).** Form the product of the FROM tables, apply the WHERE selection, then project onto the SELECT list. Operationally: one tuple variable per table, trying every combination.

```sql
-- products bought by at least one customer from Berlin
SELECT o.product
FROM   Orders o, Customers c
WHERE  o.cust = c.id AND c.city = 'Berlin';
```

**Tuple variables (aliases)** are required when a table occurs twice (self-join):

```sql
-- pairs of products from the same supplier, each pair once
SELECT p1.name, p2.name
FROM   Product p1, Product p2
WHERE  p1.supplier = p2.supplier AND p1.name < p2.name;
```
Using `<` instead of `<>` removes both the pair (a, a) and the mirrored pair (b, a).

## Subqueries
A parenthesized SELECT can be used in place of a value or a table.

- **In FROM:** the subquery acts as a temporary table and needs an alias.
- **Scalar subquery:** if it returns exactly one row with one column it can be used as a value, e.g. `price = (SELECT price FROM ... )`. Zero or several rows cause a run-time error.

> **Definition (IN).** `t IN (subquery)` is true when tuple `t` occurs in the subquery's result; `NOT IN` is the negation.

> **Definition (EXISTS).** `EXISTS (subquery)` is true when the subquery returns at least one row.

> **Definition (ANY / ALL).** `x op ANY (sub)` holds if the comparison holds for at least one value of the one-column result; `x op ALL (sub)` if it holds for every value.

- `x <> ALL (sub)` means the same as `x NOT IN (sub)`.
- `x >= ALL (sub)` finds the maximum: no value in the subquery is larger than `x`.

> **Example (correlated subquery).** Products that are the only one of their supplier: `SELECT name FROM Product p WHERE NOT EXISTS (SELECT * FROM Product WHERE supplier = p.supplier AND name <> p.name)`.

An unqualified attribute in a subquery refers to the nearest enclosing FROM that has an attribute of that name.

> **Mistake.** A join and an IN query are not the same: `SELECT a FROM R, S WHERE R.b = S.b` outputs `a` once per matching S-row, while `SELECT a FROM R WHERE b IN (SELECT b FROM S)` outputs it once per R-row.

## Set operations and duplicates
`(q1) UNION (q2)`, `(q1) INTERSECT (q2)`, `(q1) MINUS (q2)` (standard SQL: `EXCEPT`).

| Construct | Default | Override |
|---|---|---|
| SELECT-FROM-WHERE | bag (keeps duplicates) | `SELECT DISTINCT` |
| UNION / INTERSECT / MINUS | set (removes duplicates) | `UNION ALL` etc. |

Reason: a projection can run row by row without removing duplicates cheaply, whereas set operations sort their inputs anyway, so duplicate removal costs almost nothing extra.

## Join expressions in FROM
| Syntax | Meaning |
|---|---|
| `R CROSS JOIN S` | product |
| `R NATURAL JOIN S` | natural join on equal attribute names |
| `R JOIN S ON cond` | theta-join |

These can stand alone or be used wherever a table is allowed.

## In one minute
- A SELECT block = product of FROM tables, then WHERE filter, then SELECT projection.
- `AS` renames columns; SELECT can compute expressions and constants; `LIKE` uses `%` and `_`.
- Any comparison with NULL is UNKNOWN; only TRUE rows are output; excluded middle fails.
- Use aliases for self-joins; `<` on a key avoids duplicate and mirrored pairs.
- Subqueries can appear in FROM, as scalar values, or with IN, EXISTS, ANY, ALL.
- `>= ALL` expresses maximum; `NOT EXISTS` expresses "no other row such that".
- SELECT keeps duplicates, set operators remove them; DISTINCT and ALL switch the behavior.
