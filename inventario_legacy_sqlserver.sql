-- =============================================================================
-- Migracion de inventario_legacy (MariaDB 10.7 -> Microsoft SQL Server 2022)
-- Autor: Luis David Quintero Rico
-- Asignatura: Mantenimiento de Software - UTEQ (2026-2027)
-- Ejecucion: una sola vez en una instancia nueva de SQL Server
-- =============================================================================

IF DB_ID(N'inventario_legacy') IS NOT NULL
BEGIN
    ALTER DATABASE inventario_legacy SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE inventario_legacy;
END;
GO

CREATE DATABASE inventario_legacy
    COLLATE Latin1_General_100_CI_AS_SC_UTF8;
GO

USE inventario_legacy;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- =============================================================================
-- 1. DEFINICION DE TABLAS, RESTRICCIONES E INDICES
-- =============================================================================

CREATE TABLE dbo.categorias (
    id_categoria INT IDENTITY(1,1) NOT NULL,
    nombre       NVARCHAR(100) NOT NULL,
    descripcion  NVARCHAR(MAX) NULL,
    CONSTRAINT pk_categorias PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categorias_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.proveedores (
    id_proveedor INT IDENTITY(1,1) NOT NULL,
    nombre       NVARCHAR(150) NOT NULL,
    telefono     NVARCHAR(20) NULL,
    correo       NVARCHAR(100) NULL,
    CONSTRAINT pk_proveedores PRIMARY KEY (id_proveedor)
);
GO

CREATE TABLE dbo.clientes (
    id_cliente INT IDENTITY(1,1) NOT NULL,
    nombre     NVARCHAR(150) NOT NULL,
    cedula     NVARCHAR(10) NULL,
    correo     NVARCHAR(100) NULL,
    activo     BIT NOT NULL CONSTRAINT df_clientes_activo DEFAULT (1),
    CONSTRAINT pk_clientes PRIMARY KEY (id_cliente),
    CONSTRAINT uq_clientes_cedula UNIQUE (cedula)
);
GO

CREATE TABLE dbo.productos (
    id_producto    INT IDENTITY(1,1) NOT NULL,
    id_categoria   INT NOT NULL,
    id_proveedor   INT NOT NULL,
    nombre         NVARCHAR(150) NOT NULL,
    precio         DECIMAL(10,2) NOT NULL,
    stock          INT NOT NULL CONSTRAINT df_productos_stock DEFAULT (0),
    estado         VARCHAR(10) NOT NULL CONSTRAINT df_productos_estado DEFAULT ('ACTIVO'),
    fecha_registro DATETIME2(0) NULL CONSTRAINT df_productos_fecha_registro DEFAULT (CURRENT_TIMESTAMP),
    CONSTRAINT pk_productos PRIMARY KEY (id_producto),
    CONSTRAINT ck_productos_precio CHECK (precio >= 0),
    CONSTRAINT ck_productos_stock CHECK (stock >= 0),
    CONSTRAINT ck_productos_estado CHECK (estado IN ('ACTIVO', 'INACTIVO')),
    CONSTRAINT fk_productos_categoria FOREIGN KEY (id_categoria) REFERENCES dbo.categorias(id_categoria),
    CONSTRAINT fk_productos_proveedor FOREIGN KEY (id_proveedor) REFERENCES dbo.proveedores(id_proveedor)
);
GO

CREATE INDEX idx_producto_nombre ON dbo.productos(nombre);
GO

CREATE TABLE dbo.ventas (
    id_venta   INT IDENTITY(1,1) NOT NULL,
    id_cliente INT NOT NULL,
    fecha      DATETIME2(0) NULL CONSTRAINT df_ventas_fecha DEFAULT (CURRENT_TIMESTAMP),
    total      DECIMAL(12,2) NOT NULL CONSTRAINT df_ventas_total DEFAULT (0),
    CONSTRAINT pk_ventas PRIMARY KEY (id_venta),
    CONSTRAINT fk_ventas_cliente FOREIGN KEY (id_cliente) REFERENCES dbo.clientes(id_cliente)
);
GO

CREATE INDEX idx_venta_fecha ON dbo.ventas(fecha);
GO

CREATE TABLE dbo.detalle_venta (
    id_detalle      INT IDENTITY(1,1) NOT NULL,
    id_venta        INT NOT NULL,
    id_producto     INT NOT NULL,
    cantidad        INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal        AS (CAST(cantidad * precio_unitario AS DECIMAL(12,2))) PERSISTED,
    CONSTRAINT pk_detalle_venta PRIMARY KEY (id_detalle),
    CONSTRAINT ck_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT ck_detalle_precio_unitario CHECK (precio_unitario >= 0),
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta) REFERENCES dbo.ventas(id_venta),
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto) REFERENCES dbo.productos(id_producto)
);
GO

-- =============================================================================
-- 2. CARGA DE DATOS ORIGINALES (75 REGISTROS)
-- =============================================================================

INSERT INTO dbo.categorias (nombre, descripcion) VALUES
(N'Computación', N'Equipos'),
(N'Periféricos', N'Accesorios'),
(N'Redes', N'Conectividad'),
(N'Almacenamiento', N'Discos'),
(N'Oficina', N'Suministros');

INSERT INTO dbo.proveedores (nombre, telefono, correo) VALUES
(N'Proveedor Andino', N'0990000001', N'p1@example.com'),
(N'Tecnología Costa', N'0990000002', N'p2@example.com'),
(N'Red Digital', N'0990000003', N'p3@example.com'),
(N'Discos Ecuador', N'0990000004', N'p4@example.com'),
(N'Oficina Central', N'0990000005', NULL);

INSERT INTO dbo.clientes (nombre, cedula, correo, activo) VALUES
(N'Cliente 01', N'0000000001', N'cliente1@example.com', 1),
(N'Cliente 02', N'0000000002', N'cliente2@example.com', 1),
(N'Cliente 03', N'0000000003', N'cliente3@example.com', 1),
(N'Cliente 04', N'0000000004', N'cliente4@example.com', 1),
(N'Cliente 05', N'0000000005', N'cliente5@example.com', 1),
(N'Cliente 06', N'0000000006', N'cliente6@example.com', 1),
(N'Cliente 07', N'0000000007', N'cliente7@example.com', 1),
(N'Cliente 08', N'0000000008', N'cliente8@example.com', 1),
(N'Cliente 09', N'0000000009', N'cliente9@example.com', 1),
(N'Cliente 10', N'0000000010', N'cliente10@example.com', 0);

INSERT INTO dbo.productos (id_categoria, id_proveedor, nombre, precio, stock, estado) VALUES
(1, 1, N'Laptop', 650, 30, 'ACTIVO'),
(1, 1, N'Monitor', 150, 31, 'ACTIVO'),
(1, 1, N'Mini PC', 350, 32, 'ACTIVO'),
(1, 1, N'Tablet', 220, 33, 'ACTIVO'),
(2, 2, N'Teclado', 25, 34, 'ACTIVO'),
(2, 2, N'Ratón', 15, 35, 'ACTIVO'),
(2, 2, N'Cámara web', 40, 36, 'ACTIVO'),
(2, 2, N'Audífonos', 35, 37, 'ACTIVO'),
(3, 3, N'Router', 60, 38, 'ACTIVO'),
(3, 3, N'Switch', 45, 39, 'ACTIVO'),
(3, 3, N'Cable de red', 5, 40, 'ACTIVO'),
(3, 3, N'Adaptador WiFi', 20, 41, 'ACTIVO'),
(4, 4, N'SSD 500 GB', 55, 42, 'ACTIVO'),
(4, 4, N'SSD 1 TB', 90, 43, 'ACTIVO'),
(4, 4, N'Disco externo', 75, 44, 'ACTIVO'),
(4, 4, N'Memoria USB', 12, 45, 'ACTIVO'),
(5, 5, N'Papel A4', 6, 46, 'ACTIVO'),
(5, 5, N'Grapadora', 8, 47, 'ACTIVO'),
(5, 5, N'Calculadora', 18, 48, 'ACTIVO'),
(5, 5, N'Carpeta', 3, 49, 'INACTIVO');

INSERT INTO dbo.ventas (id_cliente, fecha) VALUES
(1, '2026-12-01T10:00:00'),
(2, '2026-12-02T10:00:00'),
(3, '2026-12-03T10:00:00'),
(4, '2026-12-04T10:00:00'),
(5, '2026-12-05T10:00:00'),
(6, '2026-12-06T10:00:00'),
(7, '2026-12-07T10:00:00'),
(8, '2026-12-08T10:00:00'),
(9, '2026-12-09T10:00:00'),
(10, '2026-12-10T10:00:00');

INSERT INTO dbo.detalle_venta (id_venta, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 650),
(2, 2, 2, 150),
(3, 3, 3, 350),
(4, 4, 1, 220),
(5, 5, 2, 25),
(6, 6, 3, 15),
(7, 7, 1, 40),
(8, 8, 2, 35),
(9, 9, 3, 60),
(10, 10, 1, 45),
(1, 11, 2, 5),
(2, 12, 3, 20),
(3, 13, 1, 55),
(4, 14, 2, 90),
(5, 15, 3, 75),
(6, 16, 1, 12),
(7, 17, 2, 6),
(8, 18, 3, 8),
(9, 19, 1, 18),
(10, 20, 2, 3),
(1, 1, 3, 650),
(2, 2, 1, 150),
(3, 3, 2, 350),
(4, 4, 3, 220),
(5, 5, 1, 25);
GO

-- Actualizacion inicial de totales en ventas
UPDATE v
SET v.total = (
    SELECT COALESCE(SUM(d.subtotal), 0)
    FROM dbo.detalle_venta d
    WHERE d.id_venta = v.id_venta
)
FROM dbo.ventas v;
GO

-- =============================================================================
-- 3. VISTA, PROCEDIMIENTO ALMACENADO Y TRIGGERS (SET-BASED)
-- =============================================================================

CREATE VIEW dbo.vista_inventario AS
SELECT
    p.id_producto,
    p.nombre,
    c.nombre AS categoria,
    p.stock,
    p.precio,
    CAST(p.stock * p.precio AS DECIMAL(12,2)) AS valor
FROM dbo.productos p
INNER JOIN dbo.categorias c ON p.id_categoria = c.id_categoria;
GO

CREATE PROCEDURE dbo.consultar_ventas_cliente
    @p_cliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT id_venta, id_cliente, fecha, total
    FROM dbo.ventas
    WHERE id_cliente = @p_cliente
    ORDER BY fecha;
END;
GO

-- Trigger AFTER INSERT (orientado a conjuntos para soportar DML multifila)
CREATE TRIGGER dbo.trg_detalle_insert
ON dbo.detalle_venta
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v
    SET v.total = v.total + s.monto
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(subtotal) AS monto
        FROM inserted
        GROUP BY id_venta
    ) s ON v.id_venta = s.id_venta;
END;
GO

-- Trigger AFTER DELETE (orientado a conjuntos)
CREATE TRIGGER dbo.trg_detalle_delete
ON dbo.detalle_venta
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v
    SET v.total = v.total - s.monto
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(subtotal) AS monto
        FROM deleted
        GROUP BY id_venta
    ) s ON v.id_venta = s.id_venta;
END;
GO

-- Trigger AFTER UPDATE (orientado a conjuntos, contempla cambios de id_venta)
CREATE TRIGGER dbo.trg_detalle_update
ON dbo.detalle_venta
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v
    SET v.total = v.total + s.delta
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(monto) AS delta
        FROM (
            SELECT id_venta, -subtotal AS monto FROM deleted
            UNION ALL
            SELECT id_venta, subtotal AS monto FROM inserted
        ) cambios
        GROUP BY id_venta
    ) s ON v.id_venta = s.id_venta;
END;
GO

-- =============================================================================
-- 4. CONSULTAS DE VALIDACION
-- =============================================================================

SELECT 'categorias' AS tabla, COUNT(*) AS registros FROM dbo.categorias
UNION ALL SELECT 'proveedores', COUNT(*) FROM dbo.proveedores
UNION ALL SELECT 'clientes', COUNT(*) FROM dbo.clientes
UNION ALL SELECT 'productos', COUNT(*) FROM dbo.productos
UNION ALL SELECT 'ventas', COUNT(*) FROM dbo.ventas
UNION ALL SELECT 'detalle_venta', COUNT(*) FROM dbo.detalle_venta;

SELECT SUM(total) AS total_ventas FROM dbo.ventas;
SELECT SUM(CAST(stock * precio AS DECIMAL(12,2))) AS valor_inventario FROM dbo.productos;
GO
