-- DB1 Practice Set: Exercises 1 to 10 (excluding 3 & 4)
-- Exercise 1: Relational Algebra → SQL
-- RA: γ A; AVG(D) → av (σ B >= 2 (R × S))
SELECT A, AVG(D)
FROM (SELECT * FROM R, S WHERE B >= 2)
GROUP BY A;
-- RA: π A (σ av > 10 (γ A; AVG(D) → av (R ⋈ S)))
SELECT A
FROM (
  SELECT A, AVG(D) AS av
  FROM R NATURAL JOIN S
  GROUP BY A
) WHERE av > 10;
-- RA: π A (R ⋈ S)
SELECT DISTINCT A
FROM (SELECT * FROM R, S WHERE R.C = S.C);
-- RA: π A,C (σ B = 2 (R))
SELECT A, C
FROM R
WHERE B = 2
ORDER BY A;
-- RA: π A,B (σ D = 1 (R ⋈ S))
SELECT DISTINCT A, B
FROM (SELECT * FROM R, S WHERE R.C = S.C AND D = 1);
-- RA: π A (R ⋈ (π C (R) - π C (S)))
SELECT DISTINCT A
FROM R
NATURAL JOIN (
  (SELECT C FROM R)
  MINUS
  (SELECT C FROM S)
);
-- Exercise 2: SQL → Relational Algebra
-- SQL: SELECT A, AVG(D) FROM R, S WHERE R.B >= 2 GROUP BY A;
RA: γ A; AVG(D) → avg (σ R.B ≥ 2 (R × S))
-- SQL: SELECT A FROM R NATURAL JOIN S GROUP BY A HAVING AVG(S.D) > 10;
RA: π A (σ AVG > 10 (γ A; AVG(S.D) → avg (R ⨝ S)))
-- SQL: SELECT DISTINCT A FROM R, S WHERE R.C = S.C;
RA: ∂(π A (σ R.C = S.C (R × S)))
-- SQL: SELECT A, C FROM R WHERE B = 2 ORDER BY A;
RA: τ A (π A,C (σ B = 2 (R)))
-- SQL: SELECT DISTINCT A, B FROM R WHERE C IN (SELECT C FROM S WHERE D=1);
RA: ∂(π A,B ((π C (σ D = 1 (S))) ⨝ R))
-- SQL: SELECT A FROM R WHERE C NOT IN (SELECT C FROM S);
RA: π A (R − (R ⋉ (π C (S))))
-- SQL: SELECT A FROM R WHERE NOT EXISTS (SELECT * FROM S WHERE R.C = S.C);
RA: π A (R − (R ⋉ (σ R.C = S.C (R × S))))
-- Exercise 5: Max salary per department
-- RA:
π deptno, ename, sal (σ sal = max_sal (Emp ⨝ γ deptno; MAX(sal) → max_sal (Emp)))
SELECT e.deptno, e.ename, e.sal
FROM (
  SELECT deptno, MAX(sal) sal FROM emp GROUP BY deptno
) m
JOIN emp e ON m.deptno = e.deptno AND m.sal = e.sal;
-- Exercise 6: People who like every fruit
-- RA:
π name (γ name; COUNT(DISTINCT fruits) → f_count (Likes) ⨝ f_count = total (γ COUNT(DISTINCT fruits) → total (Likes)))
SELECT name
FROM likes
GROUP BY name
HAVING COUNT(DISTINCT fruits) = (
  SELECT COUNT(DISTINCT fruits) FROM likes
);
-- Exercise 7: Lowest manager salary and its category
-- RA:
π sal, category (σ sal = min_sal (γ MIN(sal) → min_sal (π sal, category (Emp ⨝ Emp.empno = Emp.mgr ⨝ Sal_cat))))
SELECT sal, category
FROM (
  SELECT man.ename AS man_name, sub.ename AS sub_name, man.sal, s.category
  FROM emp man
  JOIN emp sub ON man.empno = sub.mgr
  JOIN sal_cat s ON man.sal BETWEEN s.lowest_sal AND s.highest_sal
)
WHERE sal = (
  SELECT MIN(man.sal)
  FROM emp man
  JOIN emp sub ON man.empno = sub.mgr
  JOIN sal_cat s ON man.sal BETWEEN s.lowest_sal AND s.highest_sal
);
-- Exercise 8: Jobs that exist in only one department (job, dname)
-- RA:
π job, dname (σ dept_count = 1 (γ job; COUNT(DISTINCT deptno) → dept_count (Emp)) ⨝ Emp ⨝ Dept)
SELECT job, d.dname
FROM (
  SELECT DISTINCT job, deptno
  FROM emp
  WHERE job IN (
    SELECT job FROM emp GROUP BY job HAVING COUNT(DISTINCT deptno) = 1
  )
) temp
JOIN dept d ON d.deptno = temp.deptno;
-- Exercise 9: Department average vs general average
-- RA:
π dname, dept_avg, gen_avg, ABS(gen_avg - dept_avg) → diff
(γ deptno; AVG(sal) → dept_avg (Emp) ⨝ Dept) × γ AVG(sal) → gen_avg (Emp)
SELECT d.dname, t1.dept_avg, t2.gen_avg, ABS(t2.gen_avg - t1.dept_avg) AS diff
FROM dept d
JOIN (SELECT deptno, AVG(sal) AS dept_avg FROM emp GROUP BY deptno) t1 ON t1.deptno = d.deptno
CROSS JOIN (SELECT AVG(sal) AS gen_avg FROM emp) t2;
-- Exercise 10: Month names with at least 2 employees hired
-- RA:
π month_name, num_emps (σ num_emps ≥ 2 (γ TO_CHAR(hiredate, 'Month') → month_name; COUNT(*) → num_emps (Emp)))
WITH temp AS (
  SELECT TRIM(TO_CHAR(hiredate, 'Month')) AS month_name FROM emp
)
SELECT month_name, COUNT(month_name) AS num_emps
FROM temp
GROUP BY month_name
HAVING COUNT(month_name) >= 2;
