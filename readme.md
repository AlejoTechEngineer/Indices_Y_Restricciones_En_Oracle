# 📚 Laboratorio: Índices y Restricciones en Oracle Database

**Asignatura:** Bases de Datos  
**Tema:** Índices, Restricciones y Transacciones en Oracle 11g  
**Esquema:** HR (Human Resources)  
**Herramienta:** Oracle SQL Developer  
**Fecha:** Noviembre 2025

---

## 📋 Tabla de Contenidos

1. [Descripción General](#-descripción-general)
2. [Objetivos](#-objetivos)
3. [Requisitos Previos](#-requisitos-previos)
4. [Estructura del Proyecto](#-estructura-del-proyecto)
5. [Actividades Realizadas](#-actividades-realizadas)
6. [Resultados Obtenidos](#-resultados-obtenidos)
7. [Conclusiones Clave](#-conclusiones-clave)
8. [Cómo Ejecutar](#-cómo-ejecutar)
9. [Referencias](#-referencias)

---

## 🎯 Descripción General

Este laboratorio explora los mecanismos fundamentales de integridad, indexación y control transaccional en Oracle Database 11g. A través del esquema HR (Human Resources), se realizaron operaciones avanzadas de manipulación de restricciones, análisis de índices y gestión de transacciones bajo el modelo ACID.

### Conceptos Abordados

- ✅ Índices en bases de datos relacionales
- ✅ Restricciones de integridad (PK, FK, CHECK, UNIQUE)
- ✅ Desactivación y reactivación de constraints con CASCADE
- ✅ Transacciones y modelo ACID
- ✅ Bloques PL/SQL con manejo de excepciones
- ✅ Archivos REDO LOG y recuperación ante fallos
- ✅ Modos ARCHIVELOG vs NOARCHIVELOG

---

## 🎯 Objetivos

### Objetivo General

Comprender y manipular los mecanismos de control de integridad, indexación y transacciones en Oracle Database mediante ejercicios prácticos sobre el esquema HR.

### Objetivos Específicos

1. **Analizar índices:** Identificar y comprender los índices existentes en las tablas EMPLOYEES y DEPARTMENTS
2. **Gestionar restricciones:** Desactivar y reactivar restricciones de integridad utilizando ALTER TABLE
3. **Validar integridad:** Insertar datos inválidos y documentar el comportamiento de Oracle
4. **Controlar transacciones:** Implementar COMMIT, ROLLBACK y SAVEPOINT en bloques PL/SQL
5. **Explorar arquitectura:** Comprender el funcionamiento de archivos REDO LOG y modos de archivado

---

## 📦 Requisitos Previos

### Software Necesario

- Oracle Database 11g (o superior)
- Oracle SQL Developer
- Esquema HR instalado y desbloqueado

### Conocimientos Requeridos

- SQL básico (SELECT, INSERT, UPDATE, DELETE)
- DDL (CREATE, ALTER, DROP)
- Conceptos de claves primarias y foráneas
- Fundamentos de PL/SQL

### Configuración Inicial

```sql
-- Conectarse como usuario HR
Usuario: hr
Contraseña: hr (o la configurada en tu instalación)
Host: localhost
Puerto: 1521
SID: XE (u ORCL según tu instalación)
```

---

## 📁 Estructura del Proyecto

```
oracle-constraints-lab/
│
├── README.md                          # Este archivo
├── scripts/
│   ├── 01_consulta_indices.sql       # Consultas de índices
│   ├── 02_consulta_restricciones.sql # Consultas de constraints
│   ├── 03_desactivar_restricciones.sql
│   ├── 04_insertar_datos_invalidos.sql
│   ├── 05_reactivar_restricciones.sql
│   ├── 06_transacciones_departments2.sql
│   ├── 07_bloque_plsql_transaccion.sql
│   ├── 08_ejemplos_rollback.sql
│   └── 09_consultas_redo.sql
│
├── documentacion/
│   ├── manual_completo.pdf           # Documentación completa
│   ├── capturas/                     # Screenshots de resultados
│   └── diagramas/                    # Diagramas explicativos
│
└── resultados/
    ├── indices_employees.txt         # Resultados de consultas
    ├── restricciones_departments.txt
    └── logs_transacciones.txt
```

---

## 🔧 Actividades Realizadas

### Parte 1: Consulta de Índices ✅

**Objetivo:** Identificar los índices en EMPLOYEES y DEPARTMENTS

**Consultas ejecutadas:**

```sql
-- Ver índices de EMPLOYEES
SELECT index_name, index_type, uniqueness, status
FROM user_indexes
WHERE table_name = 'EMPLOYEES';

-- Ver columnas indexadas
SELECT ic.index_name, ic.column_name, i.uniqueness
FROM user_ind_columns ic
JOIN user_indexes i ON ic.index_name = i.index_name
WHERE ic.table_name = 'EMPLOYEES';
```

**Resultados:**

- EMPLOYEES: 6 índices (1 PK, 1 UK, 4 no únicos)
- DEPARTMENTS: 2 índices (1 PK, 1 no único)

---

### Parte 2: Consulta de Restricciones ✅

**Objetivo:** Analizar las restricciones de integridad

**Consultas ejecutadas:**

```sql
SELECT constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name = 'EMPLOYEES'
ORDER BY constraint_type;
```

**Resultados:**

- EMPLOYEES: 10 restricciones (1 PK, 3 FK, 5 CHECK, 1 UNIQUE)
- DEPARTMENTS: 4 restricciones (1 PK, 2 FK, 1 CHECK)

---

### Parte 3: Desactivación de Restricciones ✅

**Objetivo:** Desactivar restricciones temporalmente

**Comandos clave:**

```sql
-- Error inicial sin CASCADE
ALTER TABLE EMPLOYEES DISABLE CONSTRAINT EMP_EMP_ID_PK;
-- ORA-02297: no se puede desactivar - existen dependencias

-- Solución correcta con CASCADE
ALTER TABLE EMPLOYEES DISABLE CONSTRAINT EMP_EMP_ID_PK CASCADE;
ALTER TABLE DEPARTMENTS DISABLE CONSTRAINT DEPT_ID_PK CASCADE;
```

**Aprendizaje:** CASCADE es necesario para PKs con FKs dependientes

---

### Parte 4: Inserción de Datos Inválidos ✅

**Objetivo:** Demostrar que Oracle acepta datos inválidos con constraints desactivadas

**Datos insertados:**

```sql
-- Violación FK: DEPARTMENT_ID inexistente
INSERT INTO EMPLOYEES VALUES (99002, 'María', 'García', 'MGARCIA',
    '555.987.6543', SYSDATE, 'IT_PROG', 7000, 9999, NULL);

-- Violación CHECK: Salario negativo
INSERT INTO EMPLOYEES VALUES (99003, 'Carlos', 'López', 'CLOPEZ',
    '555.111.2222', SYSDATE, 'IT_PROG', -5000, NULL, NULL);
```

**Resultado:** ✅ Todas las inserciones aceptadas (4 filas insertadas)

---

### Parte 5: Reactivación de Restricciones ✅

**Objetivo:** Reactivar constraints y manejar conflictos

**Proceso:**

1. Intentar reactivar → **Error ORA-02293** (datos inválidos)
2. Limpiar datos inválidos → `DELETE` de registros problemáticos
3. Reactivar en orden correcto → PKs primero, luego FKs
4. Verificar estado → Todas ENABLED

**Comandos:**

```sql
-- Limpiar datos inválidos
DELETE FROM EMPLOYEES WHERE EMPLOYEE_ID >= 99001;
COMMIT;

-- Reactivar restricciones
ALTER TABLE DEPARTMENTS ENABLE CONSTRAINT DEPT_ID_PK;
ALTER TABLE EMPLOYEES ENABLE CONSTRAINT EMP_EMP_ID_PK;
ALTER TABLE EMPLOYEES ENABLE CONSTRAINT EMP_DEPT_FK;
```

---

### Parte 6: Transacciones y ROLLBACK Automático ✅

**Objetivo:** Demostrar el comportamiento de transacciones sin COMMIT

**Experimento:**

```sql
-- Crear tabla temporal
CREATE TABLE DEPARTMENTS2 AS SELECT * FROM DEPARTMENTS WHERE 1=0;

-- Insertar 3 registros
INSERT INTO DEPARTMENTS2 VALUES (1000, 'Desarrollo Web', 100, 1700);
INSERT INTO DEPARTMENTS2 VALUES (1001, 'Ciberseguridad', 101, 1700);
INSERT INTO DEPARTMENTS2 VALUES (1002, 'IA', 102, 1700);

-- Consultar (3 filas visibles)
SELECT * FROM DEPARTMENTS2;

-- Desconectar SIN COMMIT
-- [Cerrar sesión]

-- Reconectar y consultar
SELECT * FROM DEPARTMENTS2; -- 0 filas (ROLLBACK automático)
```

**Resultado:** Oracle ejecuta ROLLBACK automático al cerrar sesión sin COMMIT

---

### Parte 7: Bloque PL/SQL con Transacción ✅

**Objetivo:** Implementar control transaccional con marcas de tiempo

**Bloque ejecutado:**

```sql
SET SERVEROUTPUT ON;

DECLARE
    v_inicio TIMESTAMP;
    v_fin TIMESTAMP;
BEGIN
    v_inicio := SYSTIMESTAMP;
    DBMS_OUTPUT.PUT_LINE('INICIO: ' || v_inicio);

    INSERT INTO DEPARTMENTS2 VALUES (2000, 'Big Data', 100, 1700);
    INSERT INTO DEPARTMENTS2 VALUES (2001, 'Cloud Computing', 101, 1700);
    UPDATE DEPARTMENTS2 SET DEPARTMENT_NAME = 'Big Data Analytics'
    WHERE DEPARTMENT_ID = 2000;

    COMMIT;

    v_fin := SYSTIMESTAMP;
    DBMS_OUTPUT.PUT_LINE('FIN: ' || v_fin);
    DBMS_OUTPUT.PUT_LINE('Duración: ' ||
        EXTRACT(SECOND FROM (v_fin - v_inicio)) || ' segundos');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/
```

**Resultado:** ✅ Transacción completada en 0.004 segundos

---

### Parte 8: Ejemplos de ROLLBACK ✅

**Objetivo:** Demostrar diferentes técnicas de rollback

#### Ejemplo 1: ROLLBACK Simple

```sql
INSERT INTO DEPARTMENTS2 VALUES (3000, 'Temporal', 100, 1700);
ROLLBACK; -- Deshace el INSERT
```

#### Ejemplo 2: SAVEPOINT y ROLLBACK Parcial

```sql
INSERT INTO DEPARTMENTS2 VALUES (3001, 'DevOps', 100, 1700);
SAVEPOINT sp1;

INSERT INTO DEPARTMENTS2 VALUES (3002, 'QA Testing', 101, 1700);
SAVEPOINT sp2;

INSERT INTO DEPARTMENTS2 VALUES (3003, 'Data Science', 102, 1700);

ROLLBACK TO SAVEPOINT sp2; -- Solo deshace Data Science
COMMIT; -- Guarda DevOps y QA Testing
```

#### Ejemplo 3: Manejo de Errores con ROLLBACK Automático

```sql
DECLARE
BEGIN
    INSERT INTO DEPARTMENTS2 VALUES (5000, 'Blockchain', 100, 1700);
    INSERT INTO DEPARTMENTS2 VALUES (5001, 'IoT', 101, 1700);
    -- Error: ID muy grande
    INSERT INTO DEPARTMENTS2 VALUES (99999, 'Error', 102, 1700);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK; -- Deshace TODAS las operaciones
END;
/
```

**Resultado:** Error ORA-01438 → ROLLBACK automático → 0 filas insertadas

---

### Parte 9: Archivos REDO LOG ✅

**Objetivo:** Comprender el rol de REDO LOG en recuperación

**Consultas intentadas:**

```sql
-- Intentar consultar V$LOG (requiere DBA)
SELECT group#, sequence#, status FROM v$log;
-- ORA-00942: tabla o vista no existe

-- Verificar usuario
SELECT user FROM dual; -- HR (sin privilegios DBA)

-- Intentar ARCHIVE LOG LIST
ARCHIVE LOG LIST;
-- ORA-01031: Privilegios insuficientes
```

**Aprendizaje:** El usuario HR no tiene acceso a vistas del sistema

**Documentación teórica:**

- **NOARCHIVELOG:** Sin archivado, solo recuperación hasta último backup
- **ARCHIVELOG:** Con archivado, recuperación completa (PITR)
- **REDO LOG:** Garantiza durabilidad (ACID) y recuperación ante fallos

---

## 📊 Resultados Obtenidos

### Métricas del Ejercicio

| Aspecto                        | Resultado                           |
| ------------------------------ | ----------------------------------- |
| **Tablas analizadas**          | 2 (EMPLOYEES, DEPARTMENTS)          |
| **Índices identificados**      | 8 (6 + 2)                           |
| **Restricciones analizadas**   | 14 (10 + 4)                         |
| **Restricciones desactivadas** | 9                                   |
| **Datos inválidos insertados** | 4 registros                         |
| **Errores documentados**       | 3 (ORA-02297, ORA-02293, ORA-02270) |
| **Bloques PL/SQL ejecutados**  | 4                                   |
| **Transacciones probadas**     | 6 escenarios                        |

### Hallazgos Importantes

#### ✅ Sobre Índices

- Oracle crea automáticamente índices para PKs y UKs
- Los índices sobre FKs mejoran JOINs
- El índice compuesto `EMP_NAME_IX` optimiza búsquedas por nombre

#### ✅ Sobre Restricciones

- CASCADE es obligatorio para PKs con FKs dependientes
- El orden de reactivación importa: PKs → UKs → FKs
- No se pueden reactivar con datos inválidos presentes

#### ✅ Sobre Transacciones

- Sin COMMIT, los cambios se pierden al cerrar sesión
- SAVEPOINT permite rollbacks parciales
- Los bloques EXCEPTION ejecutan ROLLBACK automático

#### ✅ Sobre REDO LOG

- Garantizan durabilidad de transacciones confirmadas
- ARCHIVELOG es obligatorio en producción
- Sin REDO no hay recuperación ante fallos

---

## 💡 Conclusiones Clave

### 1. Integridad Referencial

> Las restricciones son la primera línea de defensa contra datos inconsistentes. Desactivarlas solo debe hacerse en escenarios controlados como ETL.

### 2. Dependencias entre Objetos

> Comprender las relaciones entre PKs y FKs es crucial antes de realizar operaciones DDL. La cláusula CASCADE maneja estas dependencias automáticamente.

### 3. Modelo ACID

> Oracle implementa estrictamente ACID. Las transacciones sin COMMIT se pierden, garantizando consistencia incluso ante fallos inesperados.

### 4. Programación Defensiva

> Los bloques PL/SQL con EXCEPTION y ROLLBACK son esenciales para mantener la integridad en procesos complejos.

### 5. Recuperación ante Fallos

> Los archivos REDO LOG son el corazón de la recuperación. Sin ellos, Oracle no puede garantizar durabilidad.

---

## 🚀 Cómo Ejecutar

### Paso 1: Preparación del Entorno

```sql
-- 1. Abrir Oracle SQL Developer
-- 2. Crear conexión HR
Usuario: hr
Contraseña: hr
Host: localhost
Puerto: 1521
SID: XE

-- 3. Probar conexión
SELECT user, TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI:SS') FROM dual;
```

### Paso 2: Ejecutar Scripts en Orden

```bash
# Orden de ejecución recomendado
scripts/01_consulta_indices.sql
scripts/02_consulta_restricciones.sql
scripts/03_desactivar_restricciones.sql
scripts/04_insertar_datos_invalidos.sql
scripts/05_reactivar_restricciones.sql
scripts/06_transacciones_departments2.sql
scripts/07_bloque_plsql_transaccion.sql
scripts/08_ejemplos_rollback.sql
scripts/09_consultas_redo.sql
```

### Paso 3: Habilitar DBMS_OUTPUT (para Parte 7)

```sql
-- En SQL Developer:
-- View → Dbms Output → Clic en "+" → Seleccionar HR → OK

SET SERVEROUTPUT ON;
```

### Paso 4: Tomar Capturas de Pantalla

- Resultado de cada consulta
- Errores obtenidos (ORA-XXXXX)
- Salida de DBMS_OUTPUT
- Verificaciones de estado

### Paso 5: Limpieza (Opcional)

```sql
-- Eliminar tabla temporal
DROP TABLE DEPARTMENTS2 PURGE;

-- Verificar que restricciones estén activas
SELECT constraint_name, status
FROM user_constraints
WHERE table_name IN ('EMPLOYEES', 'DEPARTMENTS');
```

---

## ⚠️ Advertencias y Buenas Prácticas

### ❌ NO Hacer

- ❌ NO desactivar restricciones en producción sin plan de contingencia
- ❌ NO cerrar sesión sin hacer COMMIT de cambios importantes
- ❌ NO ejecutar scripts sin leer y entender el código primero
- ❌ NO intentar ejecutar con usuario SYSTEM o SYS (innecesario)

### ✅ Sí Hacer

- ✅ Hacer backup antes de desactivar restricciones
- ✅ Documentar cada paso con capturas
- ✅ Usar transacciones explícitas en procesos complejos
- ✅ Verificar estado de restricciones después de reactivar
- ✅ Usar bloques EXCEPTION en PL/SQL

---

## 🐛 Solución de Problemas Comunes

### Error: ORA-00942 (tabla o vista no existe)

```
Causa: Intentar consultar vistas V$ sin privilegios DBA
Solución: Es normal con usuario HR. Documentar teóricamente.
```

### Error: ORA-02297 (no se puede desactivar - dependencias)

```
Causa: Intentar desactivar PK sin CASCADE
Solución: Agregar CASCADE al comando ALTER TABLE
```

### Error: ORA-02293 (no se puede validar - restricción violada)

```
Causa: Intentar reactivar restricción con datos inválidos
Solución: Limpiar datos inválidos primero con DELETE
```

### Error: ORA-00905 (falta palabra clave)

```
Causa: Orden incorrecto de CASCADE en ALTER TABLE
Correcto: ALTER TABLE ... DISABLE CONSTRAINT ... CASCADE;
Incorrecto: ALTER TABLE ... DISABLE CASCADE CONSTRAINT ...;
```

### Variables de sustitución (&)

```
Problema: Oracle pide valor para &AI en "ML & AI"
Solución: SET DEFINE OFF; antes del código
```

---

## 📚 Referencias

### Documentación Oficial Oracle 11g

- [Oracle Database 11g Administrator's Guide](https://docs.oracle.com/cd/E11882_01/server.112/e25494/toc.htm)
- [Oracle Database 11g SQL Language Reference](https://docs.oracle.com/cd/E11882_01/server.112/e41084/toc.htm)
- [Oracle Database 11g PL/SQL Language Reference](https://docs.oracle.com/cd/E11882_01/appdev.112/e25519/toc.htm)
- [Oracle Database 11g Backup and Recovery User's Guide](https://docs.oracle.com/cd/E11882_01/backup.112/e10642/toc.htm)

### Libros Recomendados

- Feuerstein, S., & Pribyl, B. (2014). _Oracle PL/SQL Programming_ (6.ª ed.). O'Reilly Media.
- Ramakrishnan, R., & Gehrke, J. (2019). _Database Management Systems_ (3.ª ed.). McGraw-Hill.
- Date, C. J. (2019). _An Introduction to Database Systems_ (8.ª ed.). Pearson.
- Silberschatz, A., et al. (2019). _Database System Concepts_ (7.ª ed.). McGraw-Hill.

### Recursos Online

- [Oracle Live SQL](https://livesql.oracle.com/)
- [Stack Overflow - Oracle Tag](https://stackoverflow.com/questions/tagged/oracle)
- [AskTOM - Oracle Q&A](https://asktom.oracle.com/)

---

## 👤 Autor

**[Alejandro De Mendoza]**  
Ingeniería Informática  
UNIR
Bases de Datos - 2025

**Profesor:** Ing. Deivis Eduard Ramírez Martínez

---

## 📄 Licencia

Este proyecto es material académico desarrollado con fines educativos.

---

## 📞 Contacto

¿Dudas o sugerencias? Contacta a través de:

- Email: [alekool83@gmail.com]
- GitHub: [AlejoTechEngineer]

---

**Última actualización:** Noviembre 2025

---

## 🎓 Agradecimientos

- Al profesor Ing. Deivis Eduard Ramírez Martínez por su guía y enseñanza
- A Oracle Corporation por proporcionar el esquema HR de ejemplo
- A la comunidad de Stack Overflow por su apoyo continuo

---

_"La integridad de los datos es la base de la confianza en los sistemas de información."_
