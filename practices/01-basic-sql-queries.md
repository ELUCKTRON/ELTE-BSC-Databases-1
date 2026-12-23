# 01 - Basic SQL Queries on One Table

> Summary of exercise sheet 01 of Databases 1. Not official material.

## Setting
The sheet works with two small tables: an employee table `EMP(empno, ename, job, mgr, hiredate, sal, comm, deptno)` and a two-column preference table `LIKES(name, fruits)`. The first task is practical: create your own table, fill it, and copy an existing one.

## Creating and filling tables
| Command | Effect |
|---|---|
| `CREATE TABLE t (col type, ...)` | new empty table |
| `CREATE TABLE t AS SELECT ...` | new table filled with a query result |
| `INSERT INTO t VALUES (...)` | add one row |
| `DELETE FROM t WHERE ...` | remove rows |
| `UPDATE t SET ... WHERE ...` | change rows |
| `DROP TABLE t` | remove the table |
| `COMMIT` | make the changes permanent |
| `GRANT SELECT ON t TO public` | let other users read the table |

Another user's table is read as `owner.table`. Dates are written with a conversion function, e.g. `TO_DATE('2024.03.15', 'YYYY.MM.DD')`.

```sql
CREATE TABLE Book (id NUMBER(4), title VARCHAR2(40), price NUMBER(6,2), year NUMBER(4));
INSERT INTO Book VALUES (1, 'Algebra', 25, 2019);
COMMIT;
CREATE TABLE BookCopy AS SELECT * FROM Book;   -- same columns and rows
```

> **Mistake.** Creating a table whose name already exists fails; drop the old one first. Forgetting `COMMIT` leaves inserted rows invisible to other sessions.

## Part 1: filtering one table
The 15 tasks list employees by a condition. Each is a `SELECT ... FROM EMP WHERE ...` with one new feature:

| Task type | Tool |
|---|---|
| numeric comparison, two departments | `>`, `OR`, or `IN (10, 20)` |
| commission not greater than a value | `NOT (comm > x)` |
| unknown commission, no manager | `IS NULL` |
| list of jobs with / without duplicates | `SELECT job` vs `SELECT DISTINCT job` |
| computed column | `SELECT ename, sal * 2` |
| hired after a date | compare with `TO_DATE(...)` |
| name contains a letter, or a letter twice | `LIKE '%A%'`, `LIKE '%L%L%'` |
| value in a range | `BETWEEN a AND b` (both ends included) |
| sorting, also by two keys | `ORDER BY sal DESC, ename ASC` |
| employees of a given manager | look up the manager's number, then `WHERE mgr = ...` |

> **Pitfall.** `comm > 600` and `NOT comm > 600` together do not cover all rows: rows with NULL commission are in neither result. Use `comm IS NULL` to find them.

> **Example.** Books between 20 and 30 euros, newest first, then by title: `SELECT title, price FROM Book WHERE price BETWEEN 20 AND 30 ORDER BY year DESC, title;`

## Part 2: set operations on a preference table
The seven tasks ask who likes what, and are solved by combining simple queries with `UNION`, `INTERSECT` and `MINUS` (which remove duplicates).

| Question shape | Method |
|---|---|
| A likes X | one selection |
| X or Y | union of two selections |
| both X and Y | intersection of two selections |
| X but not Y | difference |
| items A does not like but someone does | all items minus A's items |
| people not liking Y but liking something | all people minus those who like Y |

> **Example.** On `Reads(person, genre)`: who reads crime but not poetry?

```sql
SELECT person FROM Reads WHERE genre = 'crime'
MINUS
SELECT person FROM Reads WHERE genre = 'poetry';
```

> **Mistake.** "Likes X and Y" cannot be written as `WHERE fruits = 'X' AND fruits = 'Y'`: one row has only one value, so that condition is never true. Intersect two queries instead (or use a self-join).

## Methods
- Table handling: `CREATE TABLE`, `CREATE TABLE ... AS SELECT`, `INSERT`, `COMMIT`, `DROP`.
- Row filtering: `WHERE` with comparisons, `AND`/`OR`/`NOT`, `IN`, `BETWEEN`, `LIKE`.
- Missing values: `IS NULL` / `IS NOT NULL`, never `= NULL`.
- Duplicates: `DISTINCT` (synonym `UNIQUE` in Oracle).
- Ordering: `ORDER BY` with `ASC`/`DESC` and several keys.
- "and", "or", "but not" across rows: `INTERSECT`, `UNION`, `MINUS`.
