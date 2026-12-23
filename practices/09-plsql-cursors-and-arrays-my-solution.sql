-- ========================================
-- Compulsory Practice 9 – PL/SQL Solutions
-- ========================================
-- 1. SELECT ... INTO ...
-- Write a function which returns the average salary within a salary category (--> parameter).
CREATE OR REPLACE FUNCTION cat_avg(p_category INTEGER) RETURN NUMBER IS
    result NUMBER;
BEGIN
    SELECT NVL(ROUND(AVG(sal), 2), 0)
    INTO result
    FROM (
        SELECT * FROM emp e
        JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
        WHERE category = p_category
    );
    RETURN result;
END;
/
-- Test:
SELECT cat_avg(2) FROM dual;  -- Output example: 1266.67
------------------------------------------------------------
-- 2. SELECT ... INTO ...
-- Write a procedure which prints out the number of employees and average salary of the employees
-- whose hiredate was the day which is the parameter of the procedure (e.g. 'Monday').
CREATE OR REPLACE PROCEDURE day_avg(d VARCHAR2) IS
    emp_count NUMBER := 0;
    avg_sal   NUMBER := 0;
BEGIN
    SELECT COUNT(empno), AVG(sal)
    INTO emp_count, avg_sal
    FROM emp
    WHERE TRIM(TO_CHAR(hiredate, 'Day', 'nls_date_language=english')) = INITCAP(d);
    DBMS_OUTPUT.PUT_LINE('Number of emps: ' || emp_count || ' , Average sal: ' || ROUND(avg_sal, 2));
END;
/
-- Test:
SET SERVEROUTPUT ON;
CALL day_avg('Thursday');  -- Output example: Number of emps: 4, Average sal: 2481.25
------------------------------------------------------------
-- 3. Insert, Delete, Update
-- Write a procedure which increases the salary of the employees who has salary category p (p is the parameter).
-- The increment should be the minimal salary of the employee's own department.
-- After executing the update statement, the procedure should print out the new average salary rounded to 2 decimals.
-- At the very end the procedure should execute a ROLLBACK statement, so you can run it several times
-- on the original data.
CREATE OR REPLACE PROCEDURE upd_cat(p INTEGER) IS
    CURSOR employe_cursor IS
        SELECT * FROM emp e
        JOIN sal_cat s ON e.sal BETWEEN s.lowest_sal AND s.highest_sal
        WHERE s.category = p;
    employee employe_cursor%ROWTYPE;
    minimalSal NUMBER;
BEGIN
    FOR employee IN employe_cursor LOOP
        SELECT NVL(MIN(sal), 0)
        INTO minimalSal
        FROM emp
        WHERE deptno = employee.deptno;
        UPDATE emp
        SET sal = sal + minimalSal
        WHERE empno = employee.empno;
        DBMS_OUTPUT.PUT_LINE('For: ' || employee.ename || ' new salary: ' || (employee.sal + minimalSal));
    END LOOP;
    ROLLBACK;
END;
/
-- Test:
SET SERVEROUTPUT ON;
EXECUTE upd_cat(2);
------------------------------------------------------------
-- 4. Cursor (SELECT resulting several tuples)
-- Write a procedure which takes the employees working on the parameter department
-- in alphabetical order, and prints out the jobs of the employees in a concatenated string.
CREATE OR REPLACE PROCEDURE print_jobs(d_name VARCHAR2) IS
    CURSOR emp_cursor IS
        SELECT job FROM emp
        WHERE deptno = (SELECT deptno FROM dept WHERE UPPER(dname) = UPPER(d_name))
        ORDER BY ename;
    job_list VARCHAR2(1000) := '';
BEGIN
    FOR employee IN emp_cursor LOOP
        IF job_list IS NULL THEN
            job_list := employee.job;
        ELSE
            job_list := job_list || '-' || employee.job;
        END IF;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(job_list);
END;
/
-- Test:
SET SERVEROUTPUT ON;
CALL print_jobs('RESEARCH');  -- Output example: CLERK-ANALYST-MANAGER-ANALYST-CLERK
------------------------------------------------------------
-- 5. Cursor
-- Write a function which takes the employees working on the parameter department
-- in alphabetical order, and returns in a concatenated string the jobs of the employees.
CREATE OR REPLACE FUNCTION get_jobs(d_name VARCHAR2) RETURN VARCHAR2 IS
    CURSOR emp_cursor IS
        SELECT job FROM emp
        WHERE deptno = (SELECT deptno FROM dept WHERE UPPER(dname) = UPPER(d_name))
        ORDER BY ename;
    job_list VARCHAR2(1000) := '';
BEGIN
    FOR employee IN emp_cursor LOOP
        IF job_list IS NULL THEN
            job_list := employee.job;
        ELSE
            job_list := job_list || '-' || employee.job;
        END IF;
    END LOOP;
    RETURN job_list;
END;
/
-- Test:
SELECT get_jobs('RESEARCH') FROM dual;  -- Output example: CLERK-ANALYST-MANAGER-ANALYST-CLERK
------------------------------------------------------------
-- 6. Associative array --> TABLE OF ... INDEX BY
-- Write a procedure which takes the first n (n is the parameter) prime numbers and puts them into
-- an associative array. The procedure should print out the last prime and the total sum of the prime numbers.
CREATE OR REPLACE PROCEDURE primes(n INTEGER) IS
    TYPE number_list IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
    nums number_list;
    counter   INTEGER := 1;
    summation INTEGER := 0;
    candidate INTEGER := 2;
    FUNCTION isPrime(num INTEGER) RETURN BOOLEAN IS
    BEGIN
        IF num < 2 THEN RETURN FALSE; END IF;
        FOR i IN 2 .. FLOOR(SQRT(num)) LOOP
            IF MOD(num, i) = 0 THEN RETURN FALSE; END IF;
        END LOOP;
        RETURN TRUE;
    END;
BEGIN
    WHILE counter <= n LOOP
        IF isPrime(candidate) THEN
            nums(counter) := candidate;
            summation := summation + candidate;
            counter := counter + 1;
        END IF;
        candidate := candidate + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Last prime: ' || nums(n));
    DBMS_OUTPUT.PUT_LINE('Sum of primes: ' || summation);
END;
/
-- Test:
SET SERVEROUTPUT ON;
EXECUTE primes(100);  -- Output example: 541 - 24133
------------------------------------------------------------
-- 7. Cursor and associative array
-- Write a plsql procedure which takes the employees in alphabetical order
-- and puts every second employee's name (1st, 3rd, 5th etc.) and salary into an associative array.
-- The program should print out the penultimate values (the one before the last) from the array.
CREATE OR REPLACE PROCEDURE curs_array IS
    CURSOR emp_cursor IS
        SELECT ename, sal FROM emp ORDER BY ename;
    TYPE emp_rec IS RECORD (
        ename emp.ename%TYPE,
        sal   emp.sal%TYPE
    );
    TYPE emp_table IS TABLE OF emp_rec INDEX BY PLS_INTEGER;
    empArray emp_table;
    counter NUMBER := 0;
    indexer NUMBER := 1;
BEGIN
    FOR employee IN emp_cursor LOOP
        counter := counter + 1;
        IF MOD(counter, 2) = 1 THEN  -- Store 1st, 3rd, 5th, etc.
            empArray(indexer).ename := employee.ename;
            empArray(indexer).sal := employee.sal;
            indexer := indexer + 1;
        END IF;
    END LOOP;
    IF empArray.COUNT >= 2 THEN
        DBMS_OUTPUT.PUT_LINE(empArray(indexer - 2).ename || '-' || empArray(indexer - 2).sal);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Not enough employees.');
    END IF;
END;
/
-- Test:
SET SERVEROUTPUT ON;
EXECUTE curs_array();  -- Output example: TURNER-1500
============================================================
-- 🔍 Built-in Functions Used
============================================================
-- INSTR, SUBSTR, TO_NUMBER, MOD, ROUND, TRIM, NVL, DBMS_OUTPUT.PUT_LINE
============================================================
-- ⚠️ Mistakes to Remember
============================================================
-- ❌ Trying to return from procedures
-- ❌ Assigning to undeclared array index
-- ❌ Not handling NULL or empty result in SELECT INTO
-- ✅ Always check spacing with TO_CHAR(..., 'Day')
============================================================
-- 🧩 Reference Snippets
============================================================
-- 1. Bulk Collect Numbers:
DECLARE
    TYPE num_list IS TABLE OF NUMBER;
    numbers num_list;
BEGIN
    SELECT empno BULK COLLECT INTO numbers
    FROM emp WHERE deptno = 10;
    FOR i IN 1 .. numbers.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Empno: ' || numbers(i));
    END LOOP;
END;
/
-- 2. Bulk Collect Records:
DECLARE
    TYPE emp_record IS RECORD (
        empno emp.empno%TYPE,
        ename emp.ename%TYPE
    );
    TYPE emp_table IS TABLE OF emp_record;
    employees emp_table;
BEGIN
    SELECT empno, ename BULK COLLECT INTO employees
    FROM emp WHERE deptno = 10;
    FOR i IN 1 .. employees.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Empno: ' || employees(i).empno || ', Name: ' || employees(i).ename);
    END LOOP;
END;
/
-- 3. Procedure with IN, OUT, IN OUT:
CREATE OR REPLACE PROCEDURE demo_params(
    p_name   IN     VARCHAR2,
    p_greet  OUT    VARCHAR2,
    p_count  IN OUT NUMBER
)
IS
BEGIN
    p_greet := 'Hello, ' || p_name;
    p_count := p_count + 1;
END;
/
-- Test:
DECLARE
    greet_msg VARCHAR2(100);
    call_count NUMBER := 0;
BEGIN
    demo_params('Ali', greet_msg, call_count);
    DBMS_OUTPUT.PUT_LINE(greet_msg);     -- Output: Hello, Ali
    DBMS_OUTPUT.PUT_LINE(call_count);    -- Output: 1
END;
/
