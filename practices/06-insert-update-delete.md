# 06 - Modifying Data: DELETE, INSERT, UPDATE

> Summary of exercise sheet 06 of Databases 1. Not official material.

## Setting
Sixteen tasks change the employee and department tables: eight deletions, one insertion written two ways, and seven updates. Most conditions or new values come from a subquery.

> **Method (safe practice).** Work on copies, `CREATE TABLE emp2 AS SELECT * FROM emp;`, check the result with a SELECT, then `ROLLBACK` or drop the copy.

## DELETE (tasks 1-8)
`DELETE FROM t WHERE condition;` The condition grows from a simple test to subqueries:

| Task shape | Condition |
|---|---|
| NULL value / date before a day | `comm IS NULL`, `hiredate < TO_DATE(...)` |
| attribute of another table | `deptno IN (SELECT deptno FROM dept WHERE ...)` |
| below the overall average | `sal < (SELECT AVG(sal) FROM emp)` |
| below the average of the own group | correlated: `sal < (SELECT AVG(sal) FROM emp WHERE deptno = e.deptno)` |
| has the maximum | `sal = (SELECT MAX(sal) FROM emp)` |
| group that has a member with property | `EXISTS (... WHERE emp.deptno = dept.deptno)` |
| group with at least 2 such members | `deptno IN (SELECT deptno ... GROUP BY deptno HAVING COUNT(*) >= 2)` |

> **Rule.** The subquery is evaluated on the table as it was before the DELETE started, so deleting rows does not change the average used for the later rows.

> **Example.** Remove orders cheaper than the average of their own customer:

```sql
DELETE FROM Orders o
WHERE  o.amount < (SELECT AVG(amount) FROM Orders WHERE cust = o.cust);
```

## INSERT with a computed value (task 9)
A new row's value can come from a query. Two equivalent forms:

```sql
-- a) VALUES with a scalar subquery
INSERT INTO Item(id, name, added, price, cat)
VALUES (99, 'Sample', SYSDATE, (SELECT AVG(price) FROM Item WHERE cat = 3), 3);

-- b) INSERT ... SELECT, constants in the select list
INSERT INTO Item(id, name, added, price, cat)
SELECT 99, 'Sample', SYSDATE, AVG(price), 3 FROM Item WHERE cat = 3;
```
Columns not listed become NULL.

## UPDATE (tasks 10-16)
`UPDATE t SET col = expr WHERE condition;` Both `expr` and `condition` may contain subqueries.

| Task shape | Technique |
|---|---|
| raise by a percentage | `SET sal = sal * 1.2` |
| fixed raise for NULL or below-average rows | `WHERE comm IS NULL OR sal < (SELECT AVG ...)` |
| add the maximum to a nullable column | `SET comm = NVL(comm, 0) + (SELECT MAX(comm) ...)` |
| rename the row with the minimum | `WHERE sal = (SELECT MIN(sal) ...)` |
| rows with at least 2 subordinates | key `IN` the boss column grouped with `HAVING COUNT(*) >= 2` |
| rows that have / lack a subordinate | `empno IN (SELECT mgr ...)` / not in it |
| raise by the own group's average | correlated subquery in SET |

> **Pitfall (NULL arithmetic).** `NULL + 500` is NULL, so an update on a nullable column must use `NVL(col, 0)` or `COALESCE(col, 0)`, otherwise NULL rows stay NULL.

> **Pitfall (NOT IN with NULL).** If the subquery of `x NOT IN (SELECT mgr FROM emp)` returns a NULL (the top boss has no manager), every comparison becomes UNKNOWN and *no* row qualifies. Filter it out (`WHERE mgr IS NOT NULL`), map it with `COALESCE(mgr, 0)`, or use `NOT EXISTS` / `MINUS`.

> **Example.** Give each leaf node in `Node(id, parent, w, grp)` the average weight of its group:

```sql
UPDATE Node n SET w = w + (SELECT AVG(w) FROM Node WHERE grp = n.grp)
WHERE NOT EXISTS (SELECT * FROM Node c WHERE c.parent = n.id);
```

## Methods
- Copy tables before experimenting; verify with SELECT; undo with ROLLBACK.
- Condition from another table: `IN (subquery)` or correlated `EXISTS`.
- Compare with a group statistic: correlated subquery with the outer row's group.
- Groups with at least k members: `GROUP BY ... HAVING COUNT(*) >= k` inside `IN`.
- Insert computed rows: scalar subquery in VALUES, or INSERT ... SELECT.
- Nullable arithmetic: `NVL`/`COALESCE`; negation over nullable columns: NOT EXISTS or filter NULLs.
