# 01 - Relational Model and Relational Algebra

> Summary of lecture 01 of Databases 1. Not official material.

## Data models and relations
A data model fixes three things: how data is represented mathematically, which operations act on it, and which constraints it must satisfy. The relational model is the one behind SQL.

> **Definition (relation).** A relation is a table: its columns are named *attributes*, its rows are *tuples*.

> **Definition (schema).** A relation schema is the relation name plus its attribute list, e.g. `Beers(name, manf)`, optionally with types. A database schema is the set of all relation schemas of a database.

- Row order does not matter, and neither does column order as long as each value stays with its attribute name.
- A relation is a **set**: the same tuple cannot appear twice in the core model.
- Logical level: named tables. Physical level: the tables are stored in files.

## Creating and dropping tables in SQL
`CREATE TABLE name (attribute type, ...);` declares a relation. Common types:

| Type | Meaning |
|---|---|
| `INT` / `INTEGER` | whole number |
| `REAL` / `FLOAT` | floating-point number |
| `CHAR(n)` | string of exactly n characters (padded) |
| `VARCHAR(n)` | string of at most n characters |
| `DATE` | date literal, written `DATE 'yyyy-mm-dd'` |

Extra column options: `NOT NULL` forbids missing values; `DEFAULT v` fills in `v` when an insert does not mention the column.

```sql
CREATE TABLE Student (
  id    INT NOT NULL,
  city  VARCHAR(30) DEFAULT 'Unknown',
  email VARCHAR(50)
);
INSERT INTO Student(id) VALUES (7);   -- stored as (7, 'Unknown', NULL)
DROP TABLE Student;                   -- removes the table and its data
```

> **Mistake.** A column without a default that is left out of an INSERT becomes NULL; if that column is NOT NULL, the whole insert is rejected.

## Relational algebra: the core operators
An algebra has operands (here: relations) and operators that build new relations from old ones. The result of every operator is again a relation, so expressions can be nested.

> **Rule (set operators).** $R \cup S$, $R \cap S$, $R \setminus S$ need both operands to have the same attributes; the result has that schema too.

> **Definition (selection).** $\sigma_C(R)$ keeps the rows of $R$ for which condition $C$ is true; the schema does not change.

> **Definition (projection).** $\pi_L(R)$ keeps only the attributes in list $L$, in that order, and removes duplicate rows that appear as a result.

> **Definition (product).** $R \times S$ pairs every tuple of $R$ with every tuple of $S$; with $|R|=m$ and $|S|=n$ the result has $mn$ rows.

If both relations have an attribute `A`, the product keeps both and calls them `R.A` and `S.A`.

> **Definition (theta-join).** $R \bowtie_C S = \sigma_C(R \times S)$ for any boolean condition $C$.

> **Definition (natural join).** $R \bowtie S$ matches tuples that agree on all attributes with the same name and keeps one copy of each such attribute.

> **Definition (renaming).** $\rho_{T(A_1,\dots,A_n)}(R)$ is $R$ with new name $T$ and new attribute names; short form $T(A_1,\dots,A_n) := R$.

> **Example.** For `Emp(name, dept)` and `Dept(dept, floor)`, the expression $\pi_{name}(\sigma_{floor=3}(Emp \bowtie Dept))$ gives the names of employees working on floor 3.

## Building larger expressions
Three equivalent notations:
1. a sequence of assignments with temporary names, e.g. `T := R x S; U := sigma_C(T)`;
2. a single nested expression, e.g. $\sigma_C(R \times S)$;
3. an expression tree: leaves are relations, inner nodes are operators.

> **Rule (precedence).** Unary operators ($\sigma, \pi, \rho$) bind first, then products and joins, then intersection, and union and difference last; use parentheses when in doubt.

> **Example.** Bars that are on Main St. *or* sell cola under 2: $\pi_{name}(\sigma_{addr='Main St.'}(Bars)) \cup \rho_{(name)}(\pi_{bar}(\sigma_{beer='cola' \wedge price<2}(Sells)))$.

The renaming in the example is needed so that both sides of the union have the same attribute name.

## Schema of the result
| Operator | Result schema |
|---|---|
| $\cup, \cap, \setminus$ | the common schema of the operands |
| $\sigma$ | same as the operand |
| $\pi_L$ | the attributes in $L$ |
| $\times$, $\bowtie_C$ | all attributes of both (prefix duplicates with relation names) |
| $\bowtie$ | all attributes, shared names only once |
| $\rho$ | the names given in the operator |

## Monotonicity
> **Definition (monotone).** An expression $E$ is monotone if $R_i \subseteq S_i$ for all $i$ implies $E(R_1,\dots,R_n) \subseteq E(S_1,\dots,S_n)$.

> **Property.** Every core operator is monotone except difference: adding tuples to the right operand of $R \setminus S$ can remove tuples from the result.

This is why queries like "items that are *not* ..." or "for all ..." always need a difference somewhere.

## In one minute
- A relation is a set of tuples over a fixed list of named attributes; row and column order are irrelevant.
- `CREATE TABLE` declares columns with types; `NOT NULL` and `DEFAULT` control missing values; `DROP TABLE` removes a table.
- Core operators: union, intersection, difference, selection, projection, product, theta-join, natural join, renaming.
- Set operators need identical schemas, so renaming is often required first.
- Theta-join is a product followed by a selection; natural join equates same-named attributes and keeps one copy.
- Expressions can be written as assignments, nested formulas or trees; unary operators bind tightest.
- Difference is the only non-monotone operator, needed for negation and "for all" queries.
