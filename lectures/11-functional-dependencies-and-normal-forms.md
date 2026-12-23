# 11 - Functional Dependencies and Normal Forms

> Summary of lecture 11 of Databases 1. Not official material.

## Why design theory
A badly designed table stores the same fact many times. That redundancy causes anomalies:
- **update anomaly:** a fact is changed in one row but not in its other copies;
- **deletion anomaly:** deleting a row also loses an unrelated fact that was only stored there.

> **Example.** `Enroll(student, address, course, teacher)` repeats a student's address for each course and a course's teacher for each student; dropping the last student of a course forgets who teaches it.

The fix is to *decompose* the table; functional dependencies tell us how.

## Functional dependencies and keys
> **Definition (FD).** $X \to Y$ holds in $R$ if any two tuples that agree on all attributes of $X$ also agree on all attributes of $Y$.

Notation: $X, Y, Z$ are attribute sets, $A, B, C$ single attributes, and $ABC$ means $`\{A, B, C\}`$. An FD is *trivial* if $Y \subseteq X$; it then holds in every relation.

> **Rule (splitting / combining).** $X \to A_1 \dots A_n$ holds exactly when each $X \to A_i$ holds. Left sides cannot be split.

> **Definition (superkey, key).** $K$ is a superkey if $K \to$ all attributes; a key is a superkey with no proper subset that is also a superkey.

Keys come either from a direct statement ("id is the key") or are derived from given FDs. A sentence such as "a room hosts at most one course per time slot" becomes the FD `time room -> course`.

## Deriving FDs: the closure
> **Definition (closure).** $X^+$ is the set of all attributes $A$ such that $X \to A$ follows from the given FDs.

> **Method (closure algorithm).** Start with $X^+ = X$; whenever some FD $Y \to A$ has $Y \subseteq X^+$, add $A$; stop when nothing changes.

> **Rule (test).** $X \to B$ follows from the FDs exactly when $B \in X^+$; $X$ is a superkey exactly when $X^+$ contains every attribute.

> **Example.** $R(A,B,C,D,E)$ with $A \to B$, $B \to C$, $CD \to E$: $`\{A,D\}^+ = \{A,D,B,C,E\}`$, so $AD$ is a superkey; neither $A^+$ nor $D^+$ is everything, so $AD$ is a key.

If $B \notin X^+$, the two-row relation that agrees exactly on $X^+$ is a counterexample.

> **Rule (Armstrong's axioms).** Reflexivity: if $Y \subseteq X$ then $X \to Y$. Augmentation: from $X \to Y$ get $XZ \to YZ$. Transitivity: from $X \to Y$ and $Y \to Z$ get $X \to Z$.

These three rules derive every FD that follows from a given set. In the geometric view, each FD is the set of instances that satisfy it; a set of FDs implies $Y \to B$ when the intersection of their regions lies inside the region of $Y \to B$.

## Projecting FDs onto a decomposed table
When $R$ is split, the part $R_1$ keeps every FD that *follows* from the original set and uses only attributes of $R_1$, not just the FDs written down.

> **Method (projection).** For each subset $X$ of $R_1$'s attributes compute $X^+$ in $R$ and record $X \to A$ for each $A \in X^+ \cap R_1$, $A \notin X$. Skip supersets of sets whose closure is already everything, then reduce the result to a minimal basis.

> **Example.** $R(A,B,C)$ with $A \to B$, $B \to C$, projected onto $AC$: $A^+ = ABC$ gives $A \to C$, which is not among the given FDs but holds in the projection.

## Boyce-Codd normal form
> **Definition (BCNF).** $R$ is in BCNF if the left side of every nontrivial FD that holds in $R$ is a superkey.

If some implied FD violates BCNF, one of the given FDs does too, so it is enough to check the given ones.

> **Method (BCNF decomposition).** Pick a violation $X \to Y$, compute $X^+$, replace $R$ by $R_1 = X^+$ and $R_2 = X \cup (R \setminus X^+)$, project the FDs onto both, and repeat on any part that still violates BCNF.

> **Example.** `Course(cid, title, teacher, office)` with `cid -> title teacher` and `teacher -> office`: the key is `cid`, and `teacher -> office` violates BCNF. `teacher+ = {teacher, office}`, giving `R1(teacher, office)` and `R2(cid, title, teacher)`; both are in BCNF.

## Properties of a decomposition
1. it removes the anomalies;
2. **lossless join:** joining the projections gives back exactly $R$, with no extra tuples;
3. **dependency preservation:** every original FD can be checked inside a single decomposed table.

Every original tuple always reappears in the join, so only spurious extra tuples can make a join lossy. Example: $R(A,B,C)$ with only $A \to B$, split into $AB$ and $BC$; the rows $(1,x,2)$ and $(3,x,4)$ rejoin to also give $(1,x,4)$.

> **Method (chase test).** Build a tableau with one row per part $R_i$: unsubscripted letters on $R_i$'s attributes, subscripted ones elsewhere. Whenever two rows agree on an FD's left side, make their right sides equal (prefer the unsubscripted letter). An all-unsubscripted row means lossless; otherwise the final tableau is a counterexample.

> **Example.** $R(A,B,C)$ split into $AB$, $BC$ with $B \to C$. Rows: $(a, b, c_1)$ and $(a_2, b, c)$. They agree on $B$, so $c_1$ becomes $c$ and row 1 is $(a,b,c)$: lossless.

## Third normal form
BCNF decomposition is always lossless but can lose dependencies. Classic case: `street city -> zip`, `zip -> city`; BCNF forces splitting into (street, zip) and (city, zip), and then `street city -> zip` can only be checked by joining.

> **Definition (prime, 3NF).** An attribute is prime if it belongs to some key. $R$ is in 3NF if for every nontrivial $X \to A$, $X$ is a superkey or $A$ is prime.

| Normal form | Lossless join | Dependency preserving |
|---|---|---|
| BCNF | always achievable | not always |
| 3NF | always achievable | always achievable, together |

> **Definition (minimal basis).** An equivalent FD set with single-attribute right sides, no removable FD, and no removable attribute on any left side.

> **Example.** $`\{A \to BC, B \to C, AB \to D\}`$: split to $A \to B$, $A \to C$, $B \to C$, $AB \to D$; drop $A \to C$ (implied via $B$); $B$ is redundant in $AB \to D$ since $A^+ \ni B$. Result: $A \to B$, $B \to C$, $A \to D$.

> **Method (3NF synthesis).** Find a minimal basis; make one table $XA$ for each FD $X \to A$ in it; if no table contains a key of $R$, add one table consisting of a key.

> **Example.** $R(A,B,C,D,E)$ with $A \to B$, $B \to C$: tables $AB$, $BC$; the key is $ADE$, which no table contains, so add $ADE$.

Why it works: each basis FD lives in one table (preservation), and the chase makes the key table's row all-unsubscripted (lossless).

## In one minute
- Redundancy leads to update and deletion anomalies; decomposition removes them.
- $X \to Y$: equal on $X$ implies equal on $Y$; a key is a minimal set determining everything.
- Compute $X^+$ by repeatedly firing FDs; $X \to B$ follows iff $B \in X^+$.
- Projected tables inherit all implied FDs over their attributes, not only the listed ones.
- BCNF: every nontrivial FD has a superkey on the left; split on a violation into $X^+$ and $X \cup (R \setminus X^+)$.
- The chase decides whether a decomposition is lossless.
- 3NF relaxes BCNF for prime right sides and always allows a lossless, dependency-preserving decomposition via the minimal basis.
