-- SQL Practice 3 (Built-in Functions + Category + Advanced Filters)
-- View salary categories
SELECT * FROM sal_cat;
-- 1. Salary divisible by 15
SELECT * FROM emp WHERE MOD(sal, 15) = 0;
-- 2. Hiredate after 1982.01.01
SELECT * FROM emp WHERE hiredate > TO_DATE('1982.01.01','yyyy.mm.dd');
-- 3. Second character is 'A'
SELECT * FROM emp WHERE SUBSTR(ename, 2, 1) = 'A';
-- 4. Name contains two 'L's
SELECT * FROM emp WHERE INSTR(ename,'L',1,2) != 0;
SELECT * FROM emp WHERE ename LIKE '%L%L%';
-- 5. Last 3 characters of ename
SELECT SUBSTR(ename, LENGTH(ename)-2, 3) FROM emp;
-- 6. 'T' in the penultimate position
SELECT * FROM emp WHERE SUBSTR(ename, LENGTH(ename)-1, 1) = 'T';
-- 7. Square root of salaries (rounded)
SELECT ROUND(SQRT(sal), 2) FROM emp;
-- 8. Month of ADAMS' hiredate
SELECT TO_CHAR(hiredate, 'Month') AS month FROM emp WHERE ename = 'ADAMS';
-- 9. Days/months since ADAMS was hired
SELECT SYSDATE - hiredate AS days_since_hired FROM emp WHERE ename = 'ADAMS';
SELECT MONTHS_BETWEEN(SYSDATE, hiredate) AS months_since_hired FROM emp WHERE ename = 'ADAMS';
-- 10. Hiredate was on a Tuesday
SELECT * FROM emp WHERE TRIM(TO_CHAR(hiredate, 'Day')) = 'Tuesday';
-- 11. Manager-employee pairs with equal name length
SELECT m.ename, e.ename
FROM emp m
JOIN emp e ON m.empno = e.mgr
WHERE LENGTH(m.ename) = LENGTH(e.ename);
-- 12. Employees in salary category 1
SELECT *
FROM emp e
JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
WHERE category = 1;
-- 13. Employees in even-numbered salary categories
SELECT *
FROM emp e
JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
WHERE MOD(category, 2) = 0;
-- 14. Date difference between KING and JONES
SELECT
  (SELECT hiredate FROM emp WHERE ename = 'KING') -
  (SELECT hiredate FROM emp WHERE ename = 'JONES') AS difference
FROM dual;
SELECT
  MONTHS_BETWEEN(
    (SELECT hiredate FROM emp WHERE ename = 'KING'),
    (SELECT hiredate FROM emp WHERE ename = 'JONES')
  ) AS months_difference
FROM dual;
-- 15. Last day of month of KING's hiredate
SELECT TO_CHAR(LAST_DAY(hiredate), 'Day') FROM emp WHERE ename = 'KING';
-- 16. First day of month of KING's hiredate
SELECT TO_CHAR(TRUNC(hiredate, 'MM'), 'Day') FROM emp WHERE ename = 'KING';
-- 17. Employees whose dept name has 'C' and sal_cat >= 4
SELECT *
FROM emp e
JOIN dept d ON e.deptno = d.deptno
JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
WHERE INSTR(d.dname,'C',1,1) != 0 AND s.category >= 4;
-- 18. Salary visualized with '#' per thousand
SELECT ename, sal, RPAD('#', ROUND(sal / 1000), '#') AS symbol FROM emp;
-- 19. Departments with at least one employee in salary category 1
SELECT UNIQUE d.dname, d.loc
FROM emp e
JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
JOIN dept d ON d.deptno = e.deptno
WHERE category = 1;
-- 20. Departments with no employee in salary category 1 (Option 1 - NOT IN)
SELECT UNIQUE d.dname, d.loc
FROM dept d
WHERE d.deptno NOT IN (
  SELECT e.deptno
  FROM emp e
  JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
  WHERE s.category = 1
);
-- 20. Departments with no employee in salary category 1 (Option 2 - HAVING)
SELECT d.dname, d.loc
FROM dept d
LEFT JOIN emp e ON d.deptno = e.deptno
LEFT JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
GROUP BY d.dname, d.loc
HAVING SUM(CASE WHEN s.category = 1 THEN 1 ELSE 0 END) = 0;
-- Relational Algebra
-- 19. Departments with at least one employee in salary category 1
π dname, loc (
  σ category = 1 (
    (ρ e(Emp) ⨝ e.sal ≥ s.lowest_sal ∧ e.sal ≤ s.highest_sal ρ s(Sal_cat))
    ⨝ e.deptno = d.deptno ρ d(Dept)
  )
)
-- 20. Departments with no employee in salary category 1
π dname, loc ρ d(Dept)
−
π dname, loc (
  σ category = 1 (
    ρ f (
      ρ e(Emp) ⨝ e.sal > s.lowest_sal ∧ e.sal < s.highest_sal ρ s(Sal_cat)
    )
    ⨝ f.deptno = d.deptno ρ d(Dept)
  )
)
