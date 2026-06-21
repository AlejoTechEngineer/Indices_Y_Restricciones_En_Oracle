<div align="center">

# 📁 Indices Y Restricciones En Oracle

### Desarrollo propio — Alejandro De Mendoza

[![Academic](https://img.shields.io/badge/Academic-Project-1565C0?style=for-the-badge)](#)
[![GitHub](https://img.shields.io/badge/GitHub-AlejoTechEngineer-181717?style=for-the-badge&logo=github)](https://github.com/AlejoTechEngineer)

*Proyecto desarrollado en el marco de la Ingeniería Informática, Especialización en IA e Ingeniería de Software y Maestría en Arquitectura de Software — Politécnico Grancolombiano*

</div>

---

## ¿Qué es esto?

Proyecto de desarrollo propio realizado por **Alejandro De Mendoza** como parte de su formación académica y profesional en Ingeniería Informática, especialización en Inteligencia Artificial e Ingeniería de Software, y Maestría en Arquitectura de Software.

---

## Arquitectura

```mermaid
flowchart TD
    A[Base de datos HR - Oracle] --> B[HR_Connection.sql - Conexion y consultas]
    B --> C{Consulta sobre}
    C --> D[Indices tabla EMPLOYEES - user_indexes + user_ind_columns]
    C --> E[Indices tabla DEPARTMENTS - user_indexes + user_ind_columns]
    C --> F[Restricciones EMPLOYEES - user_constraints]
    C --> G[Restricciones DEPARTMENTS - user_constraints]
    D & E --> H[Tipos: B-TREE - UNIQUE - NORMAL - BITMAP]
    F & G --> I[ALTER TABLE DISABLE EMP_DEPT_FK / EMP_JOB_FK]
    H & I --> J[Analisis de indice y rendimiento]
    J --> K[Informe PDF + DOCX]
```

## Autor

**Alejandro De Mendoza**  
Ingeniero Informático · Especialista en IA · Especialista en Ingeniería de Software · Máster en Arquitectura de Software

[![GitHub](https://img.shields.io/badge/GitHub-AlejoTechEngineer-181717?style=for-the-badge&logo=github)](https://github.com/AlejoTechEngineer)
