-- ========================================
-- Compulsory Practice 11 – PL/SQL Solutions
-- ========================================
-- 1. ROUTE_COSTS
-- Write a procedure that prints the minimum cost between two cities using FLIGHT table.
CREATE OR REPLACE PROCEDURE route_costs(p_orig VARCHAR2, p_dest VARCHAR2) IS
    myResult NUMBER;
BEGIN
    WITH reaches(orig, dest, total_cost, path) AS (
        SELECT orig, dest, cost, orig || '-' || dest
        FROM flight
        WHERE orig = p_orig
        UNION ALL
        SELECT r.orig, f.dest, r.total_cost + f.cost, r.path || '-' || f.dest
        FROM reaches r
        JOIN flight f ON r.dest = f.orig
        WHERE INSTR(r.path, f.dest) = 0
    )
    SELECT MIN(total_cost)
    INTO myResult
    FROM reaches
    WHERE dest = p_dest;
    DBMS_OUTPUT.PUT_LINE('Min cost from ' || p_orig || ' to ' || p_dest || ': ' || myResult);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No route found from ' || p_orig || ' to ' || p_dest);
END;
/
SET SERVEROUTPUT ON;
EXECUTE route_costs('San Francisco','New York');
-- 2. RICH_DESCENDANT
-- Print people who have at least one descendant with more money than them.
CREATE OR REPLACE PROCEDURE rich_descendant IS
BEGIN
    FOR rec IN (
        -- look at all descendants, not only the children
        SELECT name, money
        FROM parentof p1
        WHERE EXISTS (
            SELECT 1
            FROM parentof d
            WHERE d.money > p1.money
            START WITH d.parent = p1.name
            CONNECT BY PRIOR d.name = d.parent
        )
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Person: ' || rec.name || ', Money: ' || rec.money);
    END LOOP;
END;
/
SET SERVEROUTPUT ON;
EXECUTE rich_descendant();
-- 3. RICH_AVG_DESCENDANT
-- Print people whose descendants have higher average money than themselves.
CREATE OR REPLACE PROCEDURE rich_avg_descendant IS
BEGIN
    FOR rec IN (
        -- average of all descendants, not only of the children
        SELECT name, money, avg_money
        FROM (
            SELECT p1.name, p1.money,
                   (SELECT AVG(d.money)
                    FROM parentof d
                    START WITH d.parent = p1.name
                    CONNECT BY PRIOR d.name = d.parent) AS avg_money
            FROM parentof p1
        )
        WHERE avg_money > money
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Person: ' || rec.name || ', Money: ' || rec.money ||
                             ', Avg_Money_of_Descendants: ' || ROUND(rec.avg_money, 2));
    END LOOP;
END;
/
SET SERVEROUTPUT ON;
EXECUTE rich_avg_descendant();
-- 4. FIND_CYCLE
-- Print all cycles (paths) that start and end at the given city in the FLIGHT table.
CREATE OR REPLACE PROCEDURE find_cycle(p_node VARCHAR2) IS
    TYPE table_path IS TABLE OF VARCHAR2(1000);
    paths table_path;
BEGIN
    WITH cycle_finder(orig, dest, path) AS (
        SELECT orig, dest, orig || '-' || dest
        FROM flight
        WHERE orig = p_node
        UNION ALL
        SELECT cf.orig, f.dest, cf.path || '-' || f.dest
        FROM cycle_finder cf
        JOIN flight f ON cf.dest = f.orig
        WHERE INSTR(cf.path, '-' || f.dest || '-') = 0 OR f.dest = p_node
    )
    SELECT path BULK COLLECT INTO paths
    FROM cycle_finder
    WHERE dest = p_node AND path != p_node || '-' || p_node;
    FOR i IN 1 .. paths.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Cycle: ' || paths(i));
    END LOOP;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No cycle found starting and ending at ' || p_node);
END;
/
SELECT * FROM flight;
SET SERVEROUTPUT ON;
EXECUTE find_cycle('Denver');
-- 5. ANCESTOR2
-- Print people who have at least two ancestors from the same city as themselves.
CREATE OR REPLACE PROCEDURE ancestor2 IS
BEGIN
    FOR rec IN (
        -- go up from every person and count the ancestors of the same city
        SELECT child.name, child.city
        FROM parentof child
        WHERE (
            SELECT COUNT(*)
            FROM parentof a
            WHERE a.city = child.city AND a.name != child.name
            START WITH a.name = child.name
            CONNECT BY PRIOR a.parent = a.name
        ) >= 2
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Name: ' || rec.name || ', City: ' || rec.city);
    END LOOP;
END;
/
SET SERVEROUTPUT ON;
EXECUTE ancestor2();
-- ========================================
-- 🔍 Built-in Functions Used
-- ========================================
-- INSTR       - To check if city already exists in path (avoid cycles)
-- ROUND       - Round numeric values
-- MIN / AVG   - Aggregate values
-- CONNECT BY  - Hierarchical query for parent-child chains
-- BULK COLLECT- Efficient array loading
-- DBMS_OUTPUT - Print to output console
-- ========================================
-- 🧩 Reference Snippets
-- ========================================
-- 1. BULK COLLECT with numbers:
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
-- 2. BULK COLLECT with records:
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
-- 3. IN OUT Procedure Example:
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
