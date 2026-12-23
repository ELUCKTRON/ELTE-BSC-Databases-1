# 09 - Datalog, Logical Rules and Recursion

> Summary of lecture 09 of Databases 1. Not official material.

## Logic as a query language
Datalog writes queries as if-then rules. Without recursion it has exactly the power of core relational algebra; with recursion it can express queries (like reachability) that algebra cannot. Rules are also useful for data integration: a global table can be described by rules over local sources, or a local source as a view of the global table.

## Rules, atoms and their meaning
> **Definition (rule).** `Head <- Sub1 AND Sub2 AND ...`: the head is one atom, the body is a conjunction of subgoals; read `<-` as "if".

> **Definition (atom).** A predicate (relation name, capitalized) applied to arguments that are variables (lower case) or constants, e.g. `Takes(s, c)`.

Variables in the head are *distinguished*, the others *nondistinguished*.

> **Rule (meaning).** The head holds for values of the distinguished variables if some values of the other variables make every subgoal of the body true.

> **Example.** `Busy(s) <- Takes(s, c) AND Takes(s, d) AND c <> d`: student `s` is busy if there are two different courses `c`, `d` that `s` takes.

Two ways to evaluate a rule:
1. try every assignment of values to the variables (can be infinite);
2. loop over the tuples of the relational subgoals, and when they give each variable a consistent value, add the head (finite for safe rules). Results are sets: each head tuple is added once.

Besides relational subgoals, a body may contain **arithmetic subgoals** (`x < y`) and **negated subgoals** (`NOT R(x, y)`).

## Safety
> **Definition (safe rule).** Every variable that occurs in the head, in an arithmetic subgoal or in a negated subgoal must also occur in some positive relational subgoal.

> **Example (unsafe).** `P(x) <- R(y)`, `P(x) <- R(y) AND NOT R(x)` and `P(x) <- R(y) AND x < y` all allow infinitely many `x` even if `R` is finite.

For safe rules, approach 2 binds all variables from the positive relational subgoals, after which the head, negated and arithmetic subgoals can be checked.

## Datalog programs
> **Definition (EDB / IDB).** EDB predicates are stored tables; IDB predicates are defined by rules. A predicate is never both, so EDB predicates do not appear in heads.

Without recursion, evaluate IDB predicates in an order where everything in a body is already computed. Several rules with the same head are combined by union.

> **Example.** Suppliers of parts that shop 1 does not stock: `Stocks1(p) <- Stock(1, p, q)` and `Ans(s) <- Supplies(s, p) AND NOT Stocks1(p)`.

## Datalog versus relational algebra
| Algebra | Datalog rule(s) |
|---|---|
| $R \cap S$ | `A(x,y) <- R(x,y) AND S(x,y)` |
| $R \setminus S$ | `A(x,y) <- R(x,y) AND NOT S(x,y)` |
| $R \cup S$ | `A(x,y) <- R(x,y)` and `A(x,y) <- S(x,y)` |
| $\sigma_{x=y}(R)$ | `A(x,y) <- R(x,y) AND x = y` |
| $\pi_x(R)$ | `A(x) <- R(x,y)` |
| $R \times S$ | `A(x,y,u,v) <- R(x,y) AND S(u,v)` |
| $R \bowtie S$ on common $y$ | `A(x,y,z) <- R(x,y) AND S(y,z)` |

Typical counting patterns on a relation `Plays(person, sport)`:
- at least two sports: two subgoals with different variables and `s1 <> s2`;
- at most two: compute `AtLeast3` and subtract it with `NOT`;
- exactly two: `AtLeast2(p) AND NOT AtLeast3(p)`;
- plays every sport: first build `Misses(p, s)` from all person-sport pairs that are not in `Plays`, then keep persons with no `Misses` row.

Each IDB predicate can be translated to a SQL `WITH name AS (SELECT ...)` block, and NOT becomes `MINUS`.

## Recursion
> **Definition (dependency graph).** Nodes are IDB predicates; an arc $X \to Y$ if some rule has $X$ in the head and $Y$ in the body. A cycle means the program is recursive.

> **Example.** Reachability over `Edge(a, b)`: `Reach(x,y) <- Edge(x,y)` and `Reach(x,y) <- Edge(x,z) AND Reach(z,y)`.

> **Method (naive evaluation).** For negation-free programs: start with all IDB relations empty, apply all rules to EDB plus current IDB, repeat until nothing changes.

**Seminaive evaluation** saves work: since the EDB is fixed, a new fact can only come from a rule application that uses at least one fact found in the previous round, so only those combinations are tried.

Most systems allow only **linear recursion**: each rule body contains at most one subgoal that is mutually recursive with the head. `Reach(x,y) <- Reach(x,z) AND Reach(z,y)` is not linear; using `Edge(x,z)` instead of the first `Reach` makes it linear.

## Recursion in SQL
```sql
WITH Reach(src, dst) AS (
    SELECT a, b FROM Edge
  UNION ALL
    SELECT e.a, r.dst FROM Edge e, Reach r WHERE e.b = r.src
)
CYCLE src, dst SET is_cycle TO 'Y' DEFAULT 'N'   -- Oracle: stop on cycles
SELECT DISTINCT src, dst FROM Reach;
```
Standard SQL writes `WITH RECURSIVE`; Oracle detects recursion itself and needs `UNION ALL`, with the `CYCLE` clause preventing endless loops on cyclic data.

## Which recursions are legal
Recursion through negation can be meaningless: with `P = {1}` and `Q(x) <- P(x) AND NOT Q(x)`, assuming 1 is in Q gives that it is not, and vice versa.

> **Definition (monotone).** $P$ is monotone in $Q$ if inserting tuples into $Q$ can never remove tuples from $P$; union and selection are monotone, difference in its right operand and aggregates such as AVG are not.

> **Definition (stratum graph).** Nodes are the WITH relations and every (named) subquery; arcs go from a rule head or subquery to the relations and immediate subqueries it uses; an arc is marked "-" if the user is not monotone in it.

> **Rule (stratified = legal).** A SQL recursion is legal if every path in its stratum graph, including cycles, has a bounded number of "-" arcs; then seminaive evaluation gives its meaning.

> **Pitfall.** Replacing UNION by EXCEPT in a recursive definition puts a "-" arc on a cycle, so the number of "-" signs on paths is unbounded and the query is illegal.

## In one minute
- A rule `Head <- body` is true for head values if some values of the other variables satisfy all subgoals.
- Safe rule: every head, negated and arithmetic variable also occurs in a positive relational subgoal.
- EDB = stored, IDB = defined by rules; several rules for one head mean union.
- Nonrecursive Datalog = core relational algebra; NOT plays the role of difference.
- "Exactly k" = at least k AND NOT at least k+1; "for all" = NOT exists a counterexample.
- Recursion is a cycle in the dependency graph; evaluate by iterating to a fixed point, seminaively in practice.
- SQL recursion uses WITH; it is legal only if stratified (no unbounded negation along cycles).
