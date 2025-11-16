SELECT * FROM DEPARTMENTS2;

SET SERVEROUTPUT ON;

DECLARE
    v_dept_id NUMBER := 2000;
    v_inicio TIMESTAMP;
    v_fin TIMESTAMP;
BEGIN
    -- Marcar inicio de transacción
    v_inicio := SYSTIMESTAMP;
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('INICIO DE TRANSACCIÓN: ' || TO_CHAR(v_inicio, 'DD/MM/YYYY HH24:MI:SS.FF3'));
    DBMS_OUTPUT.PUT_LINE('==============================================');
    
    -- Insertar primer registro
    INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
    VALUES (v_dept_id, 'Big Data', 100, 1700);
    DBMS_OUTPUT.PUT_LINE('✓ Registro insertado: ' || v_dept_id || ' - Big Data');
    
    -- Insertar segundo registro
    v_dept_id := v_dept_id + 1;
    INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
    VALUES (v_dept_id, 'Cloud Computing', 101, 1700);
    DBMS_OUTPUT.PUT_LINE('✓ Registro insertado: ' || v_dept_id || ' - Cloud Computing');
    
    -- Actualizar un registro
    UPDATE DEPARTMENTS2 
    SET DEPARTMENT_NAME = 'Big Data Analytics'
    WHERE DEPARTMENT_ID = 2000;
    DBMS_OUTPUT.PUT_LINE('✓ Registro actualizado: 2000 → Big Data Analytics');
    
    -- Confirmar transacción
    COMMIT;
    
    -- Marcar fin de transacción
    v_fin := SYSTIMESTAMP;
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('FIN DE TRANSACCIÓN: ' || TO_CHAR(v_fin, 'DD/MM/YYYY HH24:MI:SS.FF3'));
    DBMS_OUTPUT.PUT_LINE('Duración: ' || ROUND(EXTRACT(SECOND FROM (v_fin - v_inicio)), 3) || ' segundos');
    DBMS_OUTPUT.PUT_LINE('✓ Transacción completada exitosamente');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    
EXCEPTION
    WHEN OTHERS THEN
        -- En caso de error, deshacer transacción
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('==============================================');
        DBMS_OUTPUT.PUT_LINE('✗ ERROR EN TRANSACCIÓN');
        DBMS_OUTPUT.PUT_LINE('Código: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Mensaje: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('✓ Transacción revertida (ROLLBACK)');
        DBMS_OUTPUT.PUT_LINE('==============================================');
END;
/

SELECT * FROM DEPARTMENTS2;

-- Ver estado actual
SELECT * FROM DEPARTMENTS2;

-- Insertar un registro temporal
INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
VALUES (3000, 'Departamento Temporal', 100, 1700);

-- Verificar que se insertó
SELECT * FROM DEPARTMENTS2 WHERE DEPARTMENT_ID = 3000;

-- Deshacer la inserción
ROLLBACK;

-- Verificar que desapareció
SELECT * FROM DEPARTMENTS2 WHERE DEPARTMENT_ID = 3000;

-- Estado inicial
SELECT COUNT(*) AS "Filas iniciales" FROM DEPARTMENTS2;

-- Operación 1: Insertar DevOps
INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
VALUES (3001, 'DevOps', 100, 1700);

-- Crear punto de guardado 1
SAVEPOINT sp1;

-- Operación 2: Insertar QA Testing
INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
VALUES (3002, 'QA Testing', 101, 1700);

-- Crear punto de guardado 2
SAVEPOINT sp2;

-- Operación 3: Insertar Data Science
INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
VALUES (3003, 'Data Science', 102, 1700);

-- Ver todas las inserciones
SELECT * FROM DEPARTMENTS2 WHERE DEPARTMENT_ID >= 3001;

-- Deshacer solo la última operación (volver a sp2)
ROLLBACK TO SAVEPOINT sp2;

-- Ver qué quedó (Data Science debe haber desaparecido)
SELECT * FROM DEPARTMENTS2 WHERE DEPARTMENT_ID >= 3001;

-- Confirmar los cambios restantes
COMMIT;

-- Verificación final
SELECT * FROM DEPARTMENTS2 WHERE DEPARTMENT_ID >= 3001;

SET SERVEROUTPUT ON;
SET DEFINE OFF;

DECLARE
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('Iniciando transacción con manejo de errores');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    
    -- Operación 1: Correcta
    INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
    VALUES (5000, 'Blockchain', 100, 1700);
    DBMS_OUTPUT.PUT_LINE('✓ Operación 1: Blockchain insertado (ID: 5000)');
    
    -- Operación 2: Correcta
    INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
    VALUES (5001, 'IoT', 101, 1700);
    DBMS_OUTPUT.PUT_LINE('✓ Operación 2: IoT insertado (ID: 5001)');
    
    -- Operación 3: Error - DEPARTMENT_ID demasiado grande (NUMBER(4) solo permite hasta 9999)
    INSERT INTO DEPARTMENTS2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID)
    VALUES (99999, 'Error Department', 102, 1700);
    DBMS_OUTPUT.PUT_LINE('✓ Operación 3: OK');
    
    -- Si llegamos aquí, hacer commit
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('✓ COMMIT: Todas las operaciones confirmadas');
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('==============================================');
        DBMS_OUTPUT.PUT_LINE('✗ ERROR DETECTADO');
        DBMS_OUTPUT.PUT_LINE('Código: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Mensaje: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('✓ ROLLBACK: Todas las operaciones revertidas');
        DBMS_OUTPUT.PUT_LINE('==============================================');
END;
/

-- Verificar que NO se insertó nada (porque hubo ROLLBACK)
SELECT * FROM DEPARTMENTS2 WHERE DEPARTMENT_ID IN (5000, 5001);

SELECT name, log_mode FROM v$database;

-- Verificar el usuario actual y sus privilegios
SELECT user AS usuario_actual,
       'Usuario HR (sin privilegios DBA)' AS tipo_usuario
FROM dual;

-- Ver qué objetos tenemos acceso
SELECT COUNT(*) AS tablas_accesibles
FROM user_tables;

ARCHIVE LOG LIST;

SELECT 
    group#,
    thread#,
    sequence#,
    bytes/1024/1024 AS size_mb,
    members,
    status,
    archived
FROM v$log
ORDER BY group#;

SELECT user AS usuario_actual,
       'Usuario HR (sin privilegios DBA)' AS tipo_usuario
FROM dual;

SELECT COUNT(*) AS tablas_accesibles
FROM user_tables;

ARCHIVE LOG LIST;

SELECT log_mode FROM v$database;
-- Resultado: NOARCHIVELOG

SELECT log_mode FROM v$database;
-- Resultado: ARCHIVELOG