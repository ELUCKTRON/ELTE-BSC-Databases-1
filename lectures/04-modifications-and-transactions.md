# 04 - Database Modifications and Transactions

> Summary of lecture 04 of Databases 1. Not official material.

## Modification statements
A query returns a relation; a modification returns nothing but changes the stored data. SQL has three: INSERT, DELETE and UPDATE.

## INSERT
```sql
INSERT INTO Enrolled VALUES ('Ann', 'DB1');               -- values in schema order
INSERT INTO Enrolled(course, student) VALUES ('DB1', 'Ann'); -- own order
INSERT INTO Enrolled(student) VALUES ('Bob');              -- others: DEFAULT or NULL
```
Naming the columns helps when you do not remember the column order, or when you only have some of the values.

> **Rule (missing columns).** A column left out of the INSERT list receives its DEFAULT value from CREATE TABLE, or NULL if there is none.

A whole query result can be inserted at once:

```sql
-- everyone who takes at least one course that Ann takes
INSERT INTO Classmates
  (SELECT e2.student
   FROM   Enrolled e1, Enrolled e2
   WHERE  e1.student = 'Ann' AND e2.student <> 'Ann'
     AND  e1.course = e2.course);
```

## DELETE
`DELETE FROM R WHERE cond;` removes every row satisfying `cond`. The condition may use subqueries with IN, EXISTS, ANY, ALL. Without WHERE, all rows are deleted but the table itself stays (unlike DROP TABLE).

> **Rule (two-phase deletion).** The DBMS first marks every row that satisfies the condition, evaluated on the original table, and only then removes the marked rows.

> **Example.** `DELETE FROM Product p WHERE EXISTS (SELECT * FROM Product WHERE supplier = p.supplier AND name <> p.name)` removes *all* products of a supplier with two or more products, not just all but the last one.

Without marking first, the result would depend on the order in which rows are visited: after deleting the first of two products, the second would look like a single product and survive.

## UPDATE
```sql
UPDATE R SET attr1 = expr1, attr2 = expr2 WHERE cond;
```

> **Example.** Cap all prices at 10: `UPDATE Item SET price = 10 WHERE price > 10;`

## Why transactions
Many users and programs access the database at once. Without control, interleaved statements can lose updates (two withdrawals from one account, one is overwritten) or show states that never logically existed.

> **Definition (transaction).** A group of queries and modifications executed as one unit, either a single statement or a block ended by COMMIT or ROLLBACK.

> **Definition (ACID).** Atomic: all or nothing. Consistent: constraints stay satisfied. Isolated: looks as if it ran alone. Durable: committed changes survive a crash.

- `COMMIT` ends the transaction and makes its changes permanent.
- `ROLLBACK` ends it by undoing all its changes. Errors such as division by zero or a constraint violation can also trigger a rollback automatically.

## Example of a bad interleaving
A shop sells two items at 2 and 3. Reader R runs (max) then (min) of its prices. Writer W runs (del) all its items, then (ins) one item at 4.

| Order | Prices seen | Result |
|---|---|---|
| (max) | {2, 3} | max = 3 |
| (del), (ins) | {4} | |
| (min) | {4} | min = 4 |

The reader concludes max < min. Grouping (max)(min) into one transaction fixes this: both see the same snapshot. A second problem: if W does not use a transaction and later rolls back, R may have seen the price 4 that never officially existed; as a transaction, W's changes are invisible until COMMIT.

## Isolation levels
`SET TRANSACTION ISOLATION LEVEL x;` sets what *this* transaction may see of concurrent ones. Only SERIALIZABLE gives full ACID behavior.

| Level | What the transaction may see |
|---|---|
| SERIALIZABLE | the database entirely before or entirely after each other transaction |
| REPEATABLE READ | only committed data; rows read once are seen again on rereading, but new rows may appear |
| READ COMMITTED | only committed data, but rereading may give different results |
| READ UNCOMMITTED | even uncommitted changes that may later be rolled back ("dirty reads") |

> **Note.** The isolation level is a personal choice: it only affects how this transaction sees the data, not what others see. Oracle supports SERIALIZABLE and READ COMMITTED.

> **Example.** In the shop example, under READ COMMITTED the bad order (max)(del)(ins)(min) is allowed if W commits; under REPEATABLE READ, (min) still sees 2 and 3 but may additionally see 4.

## In one minute
- INSERT with VALUES or with a subquery; columns not listed get their DEFAULT or NULL.
- DELETE first marks all matching rows on the unchanged table, then removes them.
- UPDATE ... SET ... WHERE changes selected attributes of selected rows.
- A transaction is a unit of work that ends with COMMIT (keep) or ROLLBACK (undo).
- ACID: atomic, consistent, isolated, durable.
- Concurrent statements without transactions can show inconsistent or never-committed states.
- Isolation levels from strongest to weakest: serializable, repeatable read, read committed, read uncommitted.
