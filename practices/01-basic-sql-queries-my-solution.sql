-- EMPLOYEE TABLE PRACTICE (EMP)
-- Structure: EMP(empno, ename, job, mgr, hiredate, sal, comm, deptno)
-- 1. List the employees whose salary is greater than 2800.
SQL:
SELECT * FROM emp WHERE sal > 2800;
-- 2. List the employees working in department 10 or 20.
SQL:
SELECT * FROM emp WHERE deptno = 10 OR deptno = 20;
-- 3. List the employees whose commission is greater than 600.
SQL:
SELECT * FROM emp WHERE comm > 600;
-- 4. List the employees whose commission is NOT greater than 600.
SQL:
SELECT * FROM emp WHERE NOT comm > 600;
-- 5. List the employees whose commission is NULL.
SQL:
SELECT * FROM emp WHERE comm IS NULL;
-- 6. List the jobs of the employees (with/without duplication).
SQL:
SELECT job FROM emp;
SELECT DISTINCT job FROM emp;
-- 7. Give the name and double salary of employees working in department 10.
SQL:
SELECT ename, sal * 2 AS newSal FROM emp WHERE deptno = 10;
-- 8. List the employees whose hiredate is after 1982.01.01.
SQL:
SELECT * FROM emp WHERE hiredate > TO_DATE('1982-01-01', 'YYYY-MM-DD');
-- 9. List the employees who don't have a manager.
SQL:
SELECT * FROM emp WHERE mgr IS NULL;
-- 10. List the employees whose name contains the letter 'A'.
SQL:
SELECT * FROM emp WHERE ename LIKE '%A%';
-- 11. List the employees whose name contains two letters 'L'.
SQL:
SELECT * FROM emp WHERE ename LIKE '%L%L%';
-- 12. List the employees whose salary is between 2000 and 3000.
SQL:
SELECT * FROM emp WHERE sal BETWEEN 2000 AND 3000;
-- 13. List the name and salary of employees ordered by salary.
SQL:
SELECT ename, sal FROM emp ORDER BY sal;
-- 14. List the name and salary of employees ordered by salary DESC, then name ASC.
SQL:
SELECT ename, sal FROM emp ORDER BY sal DESC, ename ASC;
-- 15. List the employees whose manager is KING (by reading empno from the table).
SQL:
SELECT * FROM emp WHERE mgr IN (SELECT empno FROM emp WHERE ename = 'KING');
-- LIKES TABLE PRACTICE (LIKES)
-- Structure: LIKES(NAME, FRUITS)
-- 1. List the fruits that Winnie likes.
SQL:
SELECT fruits FROM likes WHERE name = 'Winnie';
Relational Algebra:
π fruits σ name = 'Winnie' Likes
-- 2. List the fruits that Winnie doesn't like but someone else does.
SQL:
SELECT fruits
FROM likes
WHERE name != 'Winnie'
MINUS
SELECT fruits
FROM likes
WHERE name = 'Winnie';
Relational Algebra:
π fruits σ name ≠ 'Winnie' Likes - π fruits σ name = 'Winnie' Likes
-- 3. Who likes apple?
SQL:
SELECT name FROM likes WHERE fruits = 'apple';
Relational Algebra:
π name σ fruits = 'apple' Likes
-- 4. List those names who don't like pear but like something else.
SQL:
SELECT name
FROM likes
MINUS
SELECT name FROM likes WHERE fruits = 'pear';
Relational Algebra:
π name Likes - π name σ fruits = 'pear' Likes
-- 5. Who likes raspberry or pear?
SQL:
SELECT name FROM likes
WHERE fruits = 'raspberry' OR fruits = 'pear';
Relational Algebra:
π name σ fruits = 'pear' ∨ fruits = 'raspberry' Likes
-- 6. Who likes both apple and pear?
SQL:
SELECT l1.name
FROM likes l1, likes l2
WHERE l1.name = l2.name
  AND l1.fruits = 'apple'
  AND l2.fruits = 'pear';
Relational Algebra:
π name σ fruits = 'apple' Likes ∩ π name σ fruits = 'pear' Likes
-- 7. Who likes apple but doesn't like pear?
SQL:
SELECT name FROM likes
WHERE fruits = 'apple'
MINUS
SELECT name FROM likes
WHERE fruits = 'pear';
Relational Algebra:
π name σ fruits = 'apple' Likes - π name σ fruits = 'pear' Likes
