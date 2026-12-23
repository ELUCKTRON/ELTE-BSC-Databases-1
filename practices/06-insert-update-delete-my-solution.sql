-- PRACTICE 6: DELETE, INSERT, UPDATE TASKS
-- Copy original tables
CREATE TABLE emp2 AS SELECT * FROM emp;
CREATE TABLE dept2 AS SELECT * FROM dept;
CREATE TABLE sal_cat2 AS SELECT * FROM sal_cat;
-- View copied table
SELECT * FROM emp2;
-- DELETE TASKS
-- 1. Delete employees whose commission is NULL
DELETE FROM emp2 WHERE comm IS NULL;
-- 2. Delete employees hired before 1982-01-01
DELETE FROM emp2 WHERE hiredate < TO_DATE('1982.01.01', 'yyyy.mm.dd');
-- 3. Delete employees whose department's location is DALLAS
DELETE FROM emp2
WHERE empno IN (
  SELECT e.empno
  FROM emp2 e
  JOIN dept2 d ON e.deptno = d.deptno
  WHERE d.loc = 'DALLAS'
);
-- 4. Delete employees with salary less than the average salary
DELETE FROM emp2
WHERE sal < (SELECT AVG(sal) FROM emp2);
-- 5. Delete employees with salary less than the department average
DELETE FROM emp2
WHERE empno IN (
  SELECT e.empno
  FROM emp2 e
  JOIN (
    SELECT deptno, AVG(sal) AS avg_sal
    FROM emp2
    GROUP BY deptno
  ) temp ON e.deptno = temp.deptno
  WHERE e.sal < temp.avg_sal
);
-- 6. Delete employee(s) with the greatest salary
DELETE FROM emp2
WHERE sal = (SELECT MAX(sal) FROM emp2);
-- 7. Delete departments that have at least one employee with salary category 2
DELETE FROM dept2
WHERE deptno IN (
  SELECT DISTINCT e.deptno
  FROM emp2 e
  JOIN sal_cat2 s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
  WHERE s.category = 2
);
-- 8. Delete departments that have at least two employees in salary category 2
DELETE FROM dept2
WHERE deptno IN (
  SELECT deptno
  FROM (
    SELECT e.deptno, COUNT(*) AS cnt
    FROM emp2 e
    JOIN sal_cat2 s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
    WHERE s.category = 2
    GROUP BY e.deptno
  ) temp
  WHERE cnt >= 2
);
-- INSERT TASKS
-- 9a. Insert using VALUES
INSERT INTO emp2 (empno, ename, deptno, hiredate, sal)
VALUES (
  1, 'Smith', 10, SYSDATE,
  (SELECT AVG(sal) FROM emp2 WHERE deptno = 10)
);
-- 9b. Insert using SELECT (no VALUES keyword)
INSERT INTO emp2 (empno, ename, deptno, hiredate, sal)
SELECT 2, 'Smith', 10, SYSDATE, AVG(sal)
FROM emp2
WHERE deptno = 10;
-- UPDATE TASKS
-- 10. Increase salary in dept 20 by 20%
UPDATE emp2
SET sal = sal * 1.2
WHERE deptno = 20;
-- 11. Increase salary by 500 for employees with NULL comm OR salary < avg
UPDATE emp2
SET sal = sal + 500
WHERE comm IS NULL OR sal < (SELECT AVG(sal) FROM emp2);
-- 12. Increase all commissions by the max commission (NULL treated as 0)
UPDATE emp2
SET comm = NVL(comm, 0) + (SELECT MAX(NVL(comm, 0)) FROM emp2);
-- 13. Rename the employee with lowest salary to 'Poor'
UPDATE emp2
SET ename = 'Poor'
WHERE sal = (SELECT MIN(sal) FROM emp2);
-- 14. Increase comm by 3000 for employees with ≥2 subordinates
UPDATE emp2
SET comm = NVL(comm, 0) + 3000
WHERE empno IN (
  SELECT mgr
  FROM emp2
  GROUP BY mgr
  HAVING COUNT(*) >= 2
);
-- 15. Increase salary by min salary for employees with a subordinate
UPDATE emp2
SET sal = sal + (SELECT MIN(sal) FROM emp2)
WHERE empno IN (
  SELECT mgr
  FROM emp2
  WHERE mgr IS NOT NULL
);
-- 16. Increase salary for employees without subordinates by dept avg
UPDATE emp2
SET sal = sal + (
  SELECT AVG(sal)
  FROM emp2 sub
  WHERE sub.deptno = emp2.deptno
)
WHERE empno NOT IN (
  SELECT DISTINCT mgr
  FROM emp2
  WHERE mgr IS NOT NULL
);
-- Final check
SELECT * FROM emp2;
SELECT * FROM dept2;
-- Drop if needed:
-- DROP TABLE emp2;
-- DROP TABLE dept2;
-- DROP TABLE sal_cat2;
COMMIT;
