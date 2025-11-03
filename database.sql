/* ===========================================================
   SCRIPT COMPLETO - SISTEMA DE GESTIÓN DE PEDIDOS (MICROSERVICIOS)
   Crea las bases de datos, tablas, funciones y datos de prueba
   para los microservicios ms-productos y ms-pedidos.
   =========================================================== */


/* ===========================================================
   1. CREACIÓN DE BASES DE DATOS
   Ejecutar una sola vez en PostgreSQL global (no dentro de ninguna BD)
   =========================================================== */

CREATE DATABASE db_productos_dev;
CREATE DATABASE db_productos_qa;
CREATE DATABASE db_productos_prd;

CREATE DATABASE db_pedidos_dev;
CREATE DATABASE db_pedidos_qa;
CREATE DATABASE db_pedidos_prd;


/* ===========================================================
   2A. TABLAS PARA MS-PRODUCTOS
   Ejecutar dentro de:
   - db_productos_dev
   - db_productos_qa
   - db_productos_prd
   =========================================================== */

CREATE TABLE productos (
    id BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(255),
    descripcion TEXT,
    precio NUMERIC(10, 2),
    stock INTEGER,
    activo BOOLEAN,
    fecha_creacion TIMESTAMP
);


/* ===========================================================
   2B. TABLAS PARA MS-PEDIDOS
   Ejecutar dentro de:
   - db_pedidos_dev
   - db_pedidos_qa
   - db_pedidos_prd
   =========================================================== */

CREATE TABLE pedidos (
    id BIGSERIAL PRIMARY KEY,
    cliente VARCHAR(255),
    fecha TIMESTAMP,
    total NUMERIC(10, 2),
    estado VARCHAR(50)
);

CREATE TABLE detalle_pedidos (
    id BIGSERIAL PRIMARY KEY,
    pedido_id BIGINT REFERENCES pedidos(id),
    producto_id BIGINT,
    cantidad INTEGER,
    precio_unitario NUMERIC(10, 2)
);


/* ===========================================================
   3. PROCEDIMIENTOS ALMACENADOS (SOLO EN DB_PRODUCTOS)
   Ejecutar dentro de:
   - db_productos_dev
   - db_productos_qa
   - db_productos_prd
   =========================================================== */

-- Procedimiento para actualizar stock
CREATE OR REPLACE FUNCTION actualizar_stock(
    p_producto_id BIGINT,
    p_cantidad INTEGER
) RETURNS VOID AS $$
BEGIN
    UPDATE productos 
    SET stock = stock - p_cantidad
    WHERE id = p_producto_id;
END;
$$ LANGUAGE plpgsql;


-- Procedimiento para obtener productos con bajo stock
CREATE OR REPLACE FUNCTION productos_bajo_stock(
    p_minimo INTEGER
) RETURNS TABLE(
    id BIGINT,
    nombre VARCHAR,
    stock INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT p.id, p.nombre, p.stock
    FROM productos p
    WHERE p.stock < p_minimo AND p.activo = true;
END;
$$ LANGUAGE plpgsql;


/* ===========================================================
   4. DATOS DE PRUEBA (SOLO EN DB_PRODUCTOS_DEV)
   =========================================================== */

INSERT INTO productos (nombre, descripcion, precio, stock, activo, fecha_creacion)
VALUES 
('Laptop Dell', 'Laptop i7 16GB RAM', 1200.00, 10, true, NOW()),
('Mouse Logitech', 'Mouse inalámbrico', 25.00, 50, true, NOW()),
('Teclado Mecánico', 'Teclado RGB', 80.00, 30, true, NOW());

/* ===========================================================
   FIN DEL SCRIPT
   =========================================================== */
