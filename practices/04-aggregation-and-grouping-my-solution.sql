-- Practice 4: Aggregation, Grouping (SQL + Relational Algebra)
-- 1. Max salary
SQL:
SELECT MAX(sal) FROM emp;
Relational Algebra:
γ max_sal ← MAX(sal) (Emp)
-- 2. Sum of all salaries
SQL:
SELECT SUM(sal) FROM emp;
Relational Algebra:
γ sum_sal ← SUM(sal) (Emp)
-- 3. Sum and average salary
SQL:
SELECT SUM(sal) AS sum_sal, ROUND(AVG(sal)) AS avg_sal FROM emp;
Relational Algebra:
γ sum_sal ← SUM(sal), avg_sal ← AVG(sal) (Emp)
-- 4. Number of different jobs
SQL:
SELECT COUNT(DISTINCT job) AS num_jobs FROM emp;
Relational Algebra:
γ num_jobs ← COUNT(job) (π job (Emp))
-- 5. Number of employees with salary > 2000
SQL:
SELECT COUNT(ename) AS num_emps FROM emp WHERE sal > 2000;
Relational Algebra:
γ num_emps ← COUNT(ename) (σ sal > 2000 (Emp))
-- 6. Average salary by department
SQL:
SELECT deptno, AVG(sal) AS avg_sal FROM emp GROUP BY deptno;
Relational Algebra:
γ deptno; avg_sal ← AVG(sal) (Emp)
-- 7. Location and average salary by department
SQL:
SELECT d.deptno, d.loc, AVG(sal) AS avg_sal FROM emp e JOIN dept d ON e.deptno = d.deptno GROUP BY d.deptno, d.loc;
Relational Algebra:
γ deptno, loc; avg_sal ← AVG(sal) (Emp ⨝ Emp.deptno = Dept.deptno Dept)
-- 8. Number of employees by department
SQL:
SELECT deptno, COUNT(ename) AS num_emps FROM emp GROUP BY deptno;
Relational Algebra:
γ deptno; num_emps ← COUNT(ename) (Emp)
-- 9. Departments where average salary > 2000
SQL:
SELECT deptno, AVG(sal) AS avg_sal FROM emp GROUP BY deptno HAVING AVG(sal) > 2000;
Relational Algebra:
σ avg_sal > 2000 (γ deptno; avg_sal ← AVG(sal) (Emp))
-- 10. Departments with at least 4 employees
SQL:
SELECT deptno, AVG(sal) AS avg_sal FROM emp GROUP BY deptno HAVING COUNT(ename) >= 4;
Relational Algebra:
σ num_emps ≥ 4 (γ deptno; avg_sal ← AVG(sal), num_emps ← COUNT(ename) (Emp))
-- 11. Same as 10 but includes loc
SQL:
SELECT d.deptno, d.loc, AVG(sal) AS avg_sal FROM emp e JOIN dept d ON e.deptno = d.deptno GROUP BY d.deptno, d.loc HAVING COUNT(e.ename) >= 4;
Relational Algebra:
σ num_emps ≥ 4 (γ deptno, loc; avg_sal ← AVG(sal), num_emps ← COUNT(ename) (Emp ⨝ Emp.deptno = Dept.deptno Dept))
-- 12. Departments where avg salary > 2000 (show name, loc)
SQL:
SELECT d.dname, d.loc, AVG(sal) AS avg_sal FROM emp e JOIN dept d ON e.deptno = d.deptno GROUP BY d.dname, d.loc HAVING AVG(sal) > 2000;
Relational Algebra:
σ avg_sal > 2000 (γ dname, loc; avg_sal ← AVG(sal) (Emp ⨝ Emp.deptno = Dept.deptno Dept))
-- 13. Categories with exactly 3 employees
SQL:
SELECT s.category FROM emp e JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal GROUP BY s.category HAVING COUNT(ename) = 3;
Relational Algebra:
σ num_emps = 3 (γ category; num_emps ← COUNT(ename) (Emp ⨝ sal BETWEEN lowest_sal AND highest_sal Sal_cat))
-- 14. Categories where employees all work in the same department
SQL:
SELECT s.category FROM emp e JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal JOIN dept d ON e.deptno = d.deptno GROUP BY s.category HAVING COUNT(DISTINCT d.deptno) = 1;
Relational Algebra:
σ count_distinct_deptno = 1 (γ category; count_distinct_deptno ← COUNT(DISTINCT deptno) ((Emp ⨝ sal BETWEEN lowest_sal AND highest_sal Sal_cat)))
-- 15. Departments with at least one employee in category 1
SQL:
SELECT d.deptno, d.dname, d.loc FROM emp e JOIN dept d ON d.deptno = e.deptno JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal GROUP BY d.deptno, d.dname, d.loc HAVING SUM(CASE WHEN s.category = 1 THEN 1 ELSE 0 END) >= 1;
Relational Algebra:
σ cat1_count ≥ 1 (γ deptno, dname, loc; cat1_count ← COUNT(category = 1) (Emp ⨝ sal BETWEEN lowest_sal AND highest_sal Sal_cat ⨝ deptno Dept))
-- 16. Departments with at least 2 employees in category 1
SQL:
Same as above with HAVING ... >= 2
Relational Algebra:
Same as above with σ cat1_count ≥ 2
-- 17. Number of employees with even vs odd empno
SQL:
SELECT CASE WHEN MOD(empno,2) = 0 THEN 'Even' ELSE 'Odd' END AS parity, COUNT(empno) FROM emp GROUP BY MOD(empno,2);
Relational Algebra:
γ parity; num_emps ← COUNT(empno) (π parity ← IF MOD(empno,2)=0 THEN 'Even' ELSE 'Odd' (Emp))
-- 18. Job-wise employee count and salary bar
SQL:
SELECT job, COUNT(ename), AVG(sal), RPAD('#', AVG(sal)/200, '#') FROM emp GROUP BY job;
Relational Algebra:
γ job; num_emps ← COUNT(ename), avg_sal ← AVG(sal), str ← RPAD('#', AVG(sal)/200, '#') (Emp)
-- 19. All departments with emp count and salary sum (even if no employees)
SQL:
SELECT d.deptno, d.dname, COUNT(e.ename), SUM(CASE WHEN sal IS NULL THEN 0 ELSE sal END) FROM emp e RIGHT JOIN dept d ON d.deptno = e.deptno GROUP BY d.deptno, d.dname;
Relational Algebra:
γ deptno, dname; emp_count ← COUNT(ename), sum_sal ← SUM(sal) (Dept ⟕ Dept.deptno = Emp.deptno Emp)
