-- ========================================
-- Compulsory Practice 10 – PL/SQL Solutions
-- ========================================
------------------------------------------------------------
-- 1. Procedure: SAL_MOD
-- A more complicated update:
-- Updates the salary of the earliest-hired employee in each department
-- by n * 100, where n is the number of other employees in that department.
-- At the end, prints new average salary and rolls back.
-- Test:
--   SET SERVEROUTPUT ON;
--   EXECUTE sal_mod;
CREATE OR REPLACE PROCEDURE sal_mod
IS
    CURSOR emp_cursor IS
        SELECT
            e1.deptno,
            e1.empno,
            e2.n,
            e2.earliest_hire
        FROM emp e1
        JOIN (
            SELECT
                deptno,
                COUNT(empno) AS n,
                MIN(hiredate) AS earliest_hire
            FROM emp
            GROUP BY deptno
        ) e2
        ON e1.deptno = e2.deptno
        WHERE e1.hiredate = e2.earliest_hire;
    employee emp_cursor%ROWTYPE;
BEGIN
    FOR employee IN emp_cursor LOOP
        UPDATE emp
        SET sal = sal + (employee.n - 1) * 100
        WHERE empno = employee.empno;
    END LOOP;
    DECLARE
        avg_sal NUMBER;
    BEGIN
        SELECT ROUND(AVG(sal), 2) INTO avg_sal FROM emp;
        DBMS_OUTPUT.PUT_LINE('New average salary: ' || avg_sal);
    END;
    ROLLBACK;
END;
/
-- SET SERVEROUTPUT ON;
-- EXECUTE sal_mod;
------------------------------------------------------------
-- 2. Procedure: CURS_UPD(p_deptno)
-- Update salaries in a department based on number of vowels in names.
-- Salary += n * 10000, where n = number of vowels in ename.
-- Test:
--   SET SERVEROUTPUT ON;
--   EXECUTE curs_upd(10);
CREATE OR REPLACE PROCEDURE curs_upd(p_deptno INTEGER)
IS
    CURSOR emp_cursor IS
        SELECT * FROM emp WHERE deptno = p_deptno;
    employee emp_cursor%ROWTYPE;
    vow CHAR(1);
    n NUMBER;
BEGIN
    FOR employee IN emp_cursor LOOP
        n := 0;
        FOR i IN 1 .. LENGTH('AEIOU') LOOP
            vow := SUBSTR('AEIOU', i, 1);
            DECLARE
                nextPos NUMBER := 1;
                countPerVowel NUMBER := 0;
            BEGIN
                LOOP
                    nextPos := INSTR(UPPER(employee.ename), vow, nextPos);
                    EXIT WHEN nextPos = 0;
                    countPerVowel := countPerVowel + 1;
                    nextPos := nextPos + 1;
                END LOOP;
                n := n + countPerVowel;
            END;
        END LOOP;
        UPDATE emp
        SET sal = sal + n * 10000
        WHERE empno = employee.empno;
        DBMS_OUTPUT.PUT_LINE(employee.ename || ' got +' || (employee.sal + n * 10000));
    END LOOP;
    ROLLBACK;
END;
/
-- SET SERVEROUTPUT ON;
-- EXECUTE curs_upd(10);
------------------------------------------------------------
-- 3. Function: DAY_NAME(d VARCHAR2)
-- Gets a string date in 'yyyy.mm.dd' or 'dd.mm.yyyy' format.
-- Returns the name of the weekday or 'wrong format' otherwise.
-- Test:
--   SELECT day_name('2017.05.01'), day_name('02.05.2017'), day_name('abc') FROM dual;
CREATE OR REPLACE FUNCTION day_name(d VARCHAR2) RETURN VARCHAR2
IS
    result VARCHAR2(20);
    firstDot NUMBER;
    wrong_format EXCEPTION;
BEGIN
    firstDot := INSTR(d, '.');
    IF firstDot = 5 THEN
        result := TRIM(TO_CHAR(TO_DATE(d, 'yyyy.mm.dd'), 'day'));
    ELSIF firstDot = 3 THEN
        result := TRIM(TO_CHAR(TO_DATE(d, 'dd.mm.yyyy'), 'day'));
    ELSE
        RAISE wrong_format;
    END IF;
    RETURN result;
EXCEPTION
    WHEN wrong_format THEN
        RETURN 'wrong format';
    WHEN OTHERS THEN
        RETURN 'wrong format';
END;
/
-- SELECT day_name('2017.05.01'), day_name('02.05.2017'), day_name('abc') FROM dual;
------------------------------------------------------------
-- 4. Procedure: NUMBERS(n NUMBER)
-- Prints reciprocal, square root, and factorial of the input number.
-- Handles exceptions and prints 'not defined' or error message.
-- Test:
--   SET SERVEROUTPUT ON;
--   EXECUTE numbers(0);
--   EXECUTE numbers(-2);
--   EXECUTE numbers(40);
CREATE OR REPLACE PROCEDURE numbers(n NUMBER) IS
    negative EXCEPTION;
    FUNCTION faktorial(x NUMBER) RETURN NUMBER IS
    BEGIN
        IF x < 0 THEN
            RAISE negative;
        ELSIF x = 0 OR x = 1 THEN
            RETURN 1;
        ELSE
            RETURN x * faktorial(x - 1);
        END IF;
    END;
BEGIN
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Reciprocal: ' || 1 / n);
    EXCEPTION
        WHEN ZERO_DIVIDE THEN
            DBMS_OUTPUT.PUT_LINE('Reciprocal: not defined');
    END;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Square root: ' || ROUND(SQRT(n), 2));
    EXCEPTION
        WHEN VALUE_ERROR THEN
            DBMS_OUTPUT.PUT_LINE('Square root: not defined');
    END;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Factorial: ' || faktorial(n));
    EXCEPTION
        WHEN negative THEN
            DBMS_OUTPUT.PUT_LINE('Factorial: not defined');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Factorial: error (' || SQLERRM || ')');
    END;
END;
/
-- SET SERVEROUTPUT ON;
-- EXECUTE numbers(0);
-- EXECUTE numbers(-2);
-- EXECUTE numbers(40);
------------------------------------------------------------
-- 5. Function: SUM_OF2
-- Returns sum of numbers in string separated by '+'. If invalid token, treat as 0.
-- Test:
--   SELECT sum_of2('1+21 + bubu + y1 + 2 + -1 ++') FROM dual;
CREATE OR REPLACE FUNCTION sum_of2(p_char VARCHAR2) RETURN NUMBER IS
    myResult NUMBER := 0;
    nextPosition NUMBER;
    currentPosition NUMBER := 1;
    currentNumber NUMBER;
BEGIN
    LOOP
        nextPosition := INSTR(p_char, '+', currentPosition);
        IF nextPosition = 0 THEN
            BEGIN
                currentNumber := TO_NUMBER(TRIM(SUBSTR(p_char, currentPosition)));
            EXCEPTION
                WHEN OTHERS THEN
                    currentNumber := 0;
            END;
            myResult := NVL(myResult, 0) + NVL(currentNumber, 0);
            EXIT;
        END IF;
        BEGIN
            currentNumber := TO_NUMBER(TRIM(SUBSTR(p_char, currentPosition, nextPosition - currentPosition)));
        EXCEPTION
            WHEN OTHERS THEN
                currentNumber := 0;
        END;
        myResult := NVL(myResult, 0) + NVL(currentNumber, 0);
        currentPosition := nextPosition + 1;
    END LOOP;
    RETURN myResult;
END;
/
-- SELECT sum_of2('1+21 + bubu + y1 + 2 + -1 ++') FROM dual;
-- =========================================
-- 🔧 Built-in Functions Used (examples)
-- =========================================
-- INSTR(string, substring, position)
-- → Finds position of substring
-- Example: INSTR('abc+def', '+') → 4
-- SUBSTR(string, start, length)
-- → Gets a portion of string
-- Example: SUBSTR('hello', 2, 3) → 'ell'
-- TO_NUMBER('42') → 42
-- TO_DATE('2023.01.01', 'yyyy.mm.dd')
-- TO_CHAR(SYSDATE, 'Day') → 'Tuesday'
-- ROUND(3.14159, 2) → 3.14
-- SQRT(9) → 3
-- NVL(NULL, 0) → 0
-- =========================================
-- 🧩 Helper Function (Optional Use)
-- =========================================
CREATE OR REPLACE FUNCTION count_vowels(p_input VARCHAR2) RETURN NUMBER IS
    cnt NUMBER := 0;
    c   CHAR(1);
BEGIN
    FOR i IN 1 .. LENGTH(p_input) LOOP
        c := UPPER(SUBSTR(p_input, i, 1));
        IF c IN ('A', 'E', 'I', 'O', 'U') THEN
            cnt := cnt + 1;
        END IF;
    END LOOP;
    RETURN cnt;
END;
/
