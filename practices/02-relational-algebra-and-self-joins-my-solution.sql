-- RELATIONAL ALGEBRA & SQL PRACTICE SET
-- Tables: EMP(empno, ename, job, mgr, hiredate, sal, comm, deptno)
--         DEPT(deptno, dname, loc)
--         LIKES(name, fruits)
-- LIKES PRACTICE
-- 1. Fruits that Winnie likes
SQL:
SELECT fruits FROM likes WHERE name = 'Winnie';
Relational Algebra:
π fruits σ name = 'Winnie' Likes
-- 2. Fruits Winnie doesn't like but someone else does
SQL:
SELECT fruits FROM likes WHERE name != 'Winnie'
MINUS
SELECT fruits FROM likes WHERE name = 'Winnie';
Relational Algebra:
π fruits σ name ≠ 'Winnie' Likes − π fruits σ name = 'Winnie' Likes
-- 3. Who likes apple
SQL:
SELECT name FROM likes WHERE fruits = 'apple';
Relational Algebra:
π name σ fruits = 'apple' Likes
-- 4. Names who don't like pear but like something else
SQL:
SELECT name FROM likes
MINUS
SELECT name FROM likes WHERE fruits = 'pear';
Relational Algebra:
π name Likes − π name σ fruits = 'pear' Likes
-- 5. Who likes raspberry or pear
SQL:
SELECT name FROM likes WHERE fruits = 'raspberry' OR fruits = 'pear';
Relational Algebra:
π name σ fruits = 'raspberry' ∨ fruits = 'pear' Likes
-- 6. Who likes both apple and pear
SQL:
SELECT l1.name FROM likes l1, likes l2
WHERE l1.name = l2.name AND l1.fruits = 'apple' AND l2.fruits = 'pear';
Relational Algebra:
π name σ fruits = 'apple' Likes ∩ π name σ fruits = 'pear' Likes
-- 7. Who likes apple but not pear
SQL:
SELECT name FROM likes WHERE fruits = 'apple'
MINUS
SELECT name FROM likes WHERE fruits = 'pear';
Relational Algebra:
π name σ fruits = 'apple' Likes − π name σ fruits = 'pear' Likes
-- 8-11. Group-based filtering on LIKES
SELECT name FROM likes GROUP BY name HAVING COUNT(fruits) >= 2;
SELECT name FROM likes GROUP BY name HAVING COUNT(fruits) >= 3;
SELECT name FROM likes GROUP BY name HAVING COUNT(fruits) <= 2;
SELECT name FROM likes GROUP BY name HAVING COUNT(fruits) = 2;
Relational Algebra (example for "at least 2"):
σ count ≥ 2 (γ name; count(fruits) → count Likes)
-- EMP + DEPT PRACTICE
-- 16. Employees whose manager is KING (dynamic)
SELECT ename FROM emp WHERE mgr IN (SELECT empno FROM emp WHERE ename = 'KING');
-- 17. People who are managers but not titled 'MANAGER'
SELECT emp1.ename FROM emp emp1, emp emp2
WHERE emp1.empno = emp2.mgr AND emp1.job != 'MANAGER';
-- 18. Employees who earn more than their manager
SELECT emp2.ename FROM emp emp1, emp emp2
WHERE emp1.empno = emp2.mgr AND emp1.sal < emp2.sal;
-- 19. Employees whose manager's manager is KING
SELECT emp2.ename
FROM emp emp1, emp emp2
WHERE emp1.empno = emp2.mgr
AND emp1.ename IN (
  SELECT ename FROM emp
  WHERE mgr IN (
    SELECT empno FROM emp WHERE ename = 'KING'
  )
);
-- 20. Employees NOT in DALLAS or CHICAGO
SELECT e.ename FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE d.loc != 'DALLAS' AND d.loc != 'CHICAGO';
-- 21. Employees with salary > 2000 OR in CHICAGO
SELECT e.ename FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE e.sal > 2000 OR d.loc = 'CHICAGO';
-- 22. Departments with no employees
SELECT d.dname FROM emp e RIGHT JOIN dept d ON e.deptno = d.deptno
WHERE e.deptno IS NULL;
-- 23. Employees with a subordinate earning > 2000
SELECT man.ename FROM emp man JOIN emp sub ON man.empno = sub.mgr
WHERE sub.sal > 2000;
-- 24. Employees who DO NOT have a subordinate earning > 2000
SELECT man.ename FROM emp man JOIN emp sub ON man.empno = sub.mgr
MINUS
SELECT man.ename FROM emp man JOIN emp sub ON man.empno = sub.mgr
WHERE sub.sal > 2000;
-- 25. Departments with at least one ANALYST
SELECT d.dname, d.loc FROM (SELECT * FROM emp WHERE job = 'ANALYST') emp1
JOIN dept d ON emp1.deptno = d.deptno;
-- 26. Departments with NO ANALYST
SELECT d.dname, d.loc
FROM emp e RIGHT JOIN dept d ON e.deptno = d.deptno
GROUP BY d.dname, d.loc
HAVING SUM(CASE WHEN e.job = 'ANALYST' THEN 1 ELSE 0 END) = 0;
-- 27. Employees with the greatest salary (SQL)
SELECT ename FROM emp WHERE sal = (SELECT MAX(sal) FROM emp);
-- 28. Employees with the greatest salary (Relational Algebra)
π ename (
  Emp ⨝ Emp.sal = maxsal.sal (
    ρ maxsal (
      π sal(Emp)
      −
      π emp1.sal (
        ρ emp1(Emp) ⨝ emp1.sal < emp2.sal ρ emp2(Emp)
      )
    )
  )
)
