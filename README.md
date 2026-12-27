# Migración de Base de Datos `inventario_legacy`: MariaDB → SQL Server y Oracle Database

Repositorio de archivos complementarios para el informe académico de la asignatura **Mantenimiento de Software** (Universidad Técnica Estatal de Quevedo, Facultad de Ciencias de la Computación, periodo 2026–2027).

**Autor:** Luis David Quintero Rico  
**Docente:** Bryan Steven Cortez Chichande

## Contenido del repositorio

| Archivo | Descripción |
| --- | --- |
| `inventario_legacy_sqlserver.sql` | Script SQL reproducible para **Microsoft SQL Server 2022** (estructura, 75 registros, índices, columna calculada `PERSISTED`, vista, procedimiento almacenado y 3 triggers *set-based*). |
| `inventario_legacy_oracle.sql` | Script SQL/PL-SQL reproducible para **Oracle AI Database Free (23.26.4.0.0 / 26ai Free)** (estructura, 75 registros, índices, columna calculada `VIRTUAL`, vista, procedimiento almacenado con `SYS_REFCURSOR` / `DBMS_SQL.RETURN_RESULT` y 3 triggers `FOR EACH ROW`). |
| `erd_sqlserver.png` | Diagrama entidad-relación (ERD) generado automáticamente desde la base de datos implementada en SQL Server mediante **SchemaSpy**. |
| `erd_oracle.png` | Diagrama entidad-relación (ERD) generado automáticamente desde el esquema implementado en Oracle Database mediante **SchemaSpy**. |

## Reproducción rápida

### SQL Server 2022
```bash
sqlcmd -S localhost,1433 -U sa -P '<PASSWORD>' -C -i inventario_legacy_sqlserver.sql
```

### Oracle AI Database Free (23.26.4.0.0 / 26ai Free)
1. Crear el usuario/esquema `inventario_legacy` en `FREEPDB1` (instrucciones en el encabezado del script).
2. Ejecutar conectado como `inventario_legacy`:
```bash
NLS_LANG=.AL32UTF8 sqlplus inventario_legacy/'<PASSWORD>'@//localhost:1521/FREEPDB1 @inventario_legacy_oracle.sql
```

## Resultados esperados de validación
- **Tablas:** 6 (`categorias`, `proveedores`, `clientes`, `productos`, `ventas`, `detalle_venta`)
- **Total de registros:** 75 (`5 + 5 + 10 + 20 + 10 + 25`)
- **Total de ventas (`SUM(total)`):** `6737.00`
- **Valor de inventario (`SUM(stock * precio)`):** `63458.00`
