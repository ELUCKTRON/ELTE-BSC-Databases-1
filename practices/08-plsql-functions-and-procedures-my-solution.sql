-- ========================================
-- Compulsory Practice 8 – PL/SQL Solutions
-- ========================================
-- 1. Write a function which decides if the parameter number is prime or not.
--    In case of yes (no) the function returns 1 (0).
--    Test: SELECT prim(26388279066623) FROM dual;
CREATE OR REPLACE FUNCTION prim(x IN NUMBER) RETURN NUMBER
IS
BEGIN
    IF x <= 1 THEN
        RETURN 0;
    END IF;
    FOR i IN 2 .. x - 1 LOOP
        IF MOD(x, i) = 0 THEN
            RETURN 0;
        END IF;
    END LOOP;
    RETURN 1;
END;
/
-- SELECT prim(5) FROM dual;    -- returns 1
-- SELECT prim(12) FROM dual;   -- returns 0
------------------------------------------------------------
-- 2. Write a procedure which prints out the n-th Fibonacci number.
--    fib1 = 0, fib2 = 1, fib3 = 1, fib4 = 2 ... etc.
--    Test: EXECUTE fib(10);
CREATE OR REPLACE PROCEDURE fib(x NUMBER)
IS
    a NUMBER := 0;
    b NUMBER := 1;
    temp NUMBER;
BEGIN
    IF x = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Fibonacci number 0 is: 0');
    ELSIF x = 1 THEN
        DBMS_OUTPUT.PUT_LINE('Fibonacci number 1 is: 0');
    ELSIF x = 2 THEN
        DBMS_OUTPUT.PUT_LINE('Fibonacci number 2 is: 1');
    ELSE
        FOR i IN 3 .. x LOOP
            temp := a + b;
            a := b;
            b := temp;
        END LOOP;
        DBMS_OUTPUT.PUT_LINE('Fibonacci number ' || x || ' is: ' || b);
    END IF;
END;
/
-- SET SERVEROUTPUT ON;
-- EXECUTE fib(10);  -- Output: 34
------------------------------------------------------------
-- 3. Write a function which returns the greatest common divisor of two integers.
--    Test: SELECT gcd(3570, 7293) FROM dual;
CREATE OR REPLACE FUNCTION gcd(p1 INTEGER, p2 INTEGER) RETURN NUMBER
IS
    a NUMBER := p1;
    b NUMBER := p2;
    temp NUMBER;
BEGIN
    IF b = 0 THEN
        RETURN a;
    END IF;
    WHILE b <> 0 LOOP
        temp := b;
        b := MOD(a, b);
        a := temp;
    END LOOP;
    RETURN a;
END;
/
-- SELECT gcd(3570, 7293) FROM dual;  -- returns 51
------------------------------------------------------------
-- 4. (Alternative) Write a recursive function which returns the GCD.
--    Test: SELECT gcd_recursive(3570, 7293) FROM dual;
CREATE OR REPLACE FUNCTION gcd_recursive(p1 INTEGER, p2 INTEGER) RETURN NUMBER
IS
BEGIN
    IF p2 = 0 THEN
        RETURN p1;
    ELSE
        RETURN gcd_recursive(p2, MOD(p1, p2));
    END IF;
END;
/
-- SELECT gcd_recursive(3570, 7293) FROM dual;
------------------------------------------------------------
-- 5. Write a function which returns n factorial.
--    Test: SELECT factor(10) FROM dual;
CREATE OR REPLACE FUNCTION factor(n INTEGER) RETURN INTEGER
IS
BEGIN
    IF n = 0 OR n = 1 THEN
        RETURN 1;
    ELSE
        RETURN n * factor(n - 1);
    END IF;
END;
/
-- SELECT factor(10) FROM dual;  -- returns 3628800
------------------------------------------------------------
-- 6. Write a function which returns the number of times the first string parameter
--    contains the second string parameter.
--    Test: SELECT num_times('ab c ab ab de ab fg', 'ab') FROM dual;
CREATE OR REPLACE FUNCTION num_times(p1 VARCHAR2, p2 VARCHAR2) RETURN INTEGER
IS
    counter INTEGER := 0;
    pos     INTEGER := 1;
BEGIN
    IF p2 IS NULL OR LENGTH(p2) = 0 THEN
        RETURN 0;
    END IF;
    LOOP
        pos := INSTR(p1, p2, pos);
        EXIT WHEN pos = 0;
        counter := counter + 1;
        pos := pos + LENGTH(p2);
    END LOOP;
    RETURN counter;
END;
/
-- SELECT num_times('ab c ab ab de ab fg', 'ab') FROM dual;  -- returns 4
------------------------------------------------------------
-- 7. Write a function which returns the sum of the numbers in its string parameter.
--    The numbers are separated with a '+'.
--    Test: SELECT sum_of('1 + 4 + 13 + -1 + 0') FROM dual;
CREATE OR REPLACE FUNCTION sum_of(p_char VARCHAR2) RETURN NUMBER
IS
    total NUMBER := 0;
    pos   NUMBER := 1;
    next_plus NUMBER;
    current_part VARCHAR2(100);
BEGIN
    LOOP
        next_plus := INSTR(p_char, '+', pos);
        IF next_plus = 0 THEN
            current_part := TRIM(SUBSTR(p_char, pos));
            total := total + TO_NUMBER(current_part);
            EXIT;
        ELSE
            current_part := TRIM(SUBSTR(p_char, pos, next_plus - pos));
            total := total + TO_NUMBER(current_part);
            pos := next_plus + 1;
        END IF;
    END LOOP;
    RETURN total;
END;
/
-- SELECT sum_of('1 + 4 + 13 + -1 + 0') FROM dual;  -- returns 17
============================================================
-- 🔍 Built-in Functions Used in This Practice (with sample use)
============================================================
-- INSTR('string', 'substring' [, start])
-- Example: INSTR('hello world', 'o') → 5
-- SUBSTR('string', start [, length])
-- Example: SUBSTR('apple,banana', 1, 5) → 'apple'
-- TO_NUMBER('string')
-- Example: TO_NUMBER('42') → 42
-- MOD(n1, n2)
-- Example: MOD(10, 3) → 1
-- LENGTH('string')
-- Example: LENGTH('hello') → 5
-- TRIM('string')
-- Example: TRIM('  apple  ') → 'apple'
-- DBMS_OUTPUT.PUT_LINE('msg')
-- Example: DBMS_OUTPUT.PUT_LINE('Hello')
============================================================
-- 📦 Helper Functions
============================================================
-- 1. Extract First Word Before Comma
DECLARE
    full_str VARCHAR2(100) := 'apple,banana,cherry';
    first_word VARCHAR2(50);
BEGIN
    first_word := SUBSTR(full_str, 1, INSTR(full_str, ',') - 1);
    DBMS_OUTPUT.PUT_LINE(first_word); -- Output: 'apple'
END;
/
-- 2. Split Delimited String into Table
-- the type must exist before the function
CREATE OR REPLACE TYPE word_table AS TABLE OF VARCHAR2(100);
/
CREATE OR REPLACE FUNCTION split_string(p_input VARCHAR2, p_delim VARCHAR2)
RETURN word_table
IS
    result word_table := word_table();
    start_pos NUMBER := 1;
    delim_pos NUMBER;
    part VARCHAR2(100);
    idx NUMBER := 0;
BEGIN
    LOOP
        delim_pos := INSTR(p_input, p_delim, start_pos);
        IF delim_pos > 0 THEN
            part := SUBSTR(p_input, start_pos, delim_pos - start_pos);
            idx := idx + 1;
            result.EXTEND;
            result(idx) := TRIM(part);
            start_pos := delim_pos + LENGTH(p_delim);
        ELSE
            part := SUBSTR(p_input, start_pos);
            EXIT WHEN part IS NULL;
            idx := idx + 1;
            result.EXTEND;
            result(idx) := TRIM(part);
            EXIT;
        END IF;
    END LOOP;
    RETURN result;
END;
/
