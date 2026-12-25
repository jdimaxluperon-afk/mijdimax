-- =====================================================================
-- MiJDIMAX – Portal de Autogestión para Clientes de un ISP
-- Script de creación de la base de datos (PostgreSQL 16)
-- Seminario de Proyecto II (ISW-411) · José Alexander González Cruz
-- Semana 4 · Modelo normalizado en 3FN
-- =====================================================================

DROP TABLE IF EXISTS seguimientos_averia, averias, tipos_averia, pagos,
  facturas, contratos, clientes, planes, usuarios, roles CASCADE;

-- 1. Roles del personal que usa el panel web
CREATE TABLE roles (
  id_rol        SERIAL PRIMARY KEY,
  nombre        VARCHAR(30)  NOT NULL UNIQUE,
  descripcion   VARCHAR(150)
);

-- 2. Usuarios del panel web (agentes, técnicos, supervisor)
CREATE TABLE usuarios (
  id_usuario     SERIAL PRIMARY KEY,
  id_rol         INT          NOT NULL REFERENCES roles(id_rol),
  nombre         VARCHAR(80)  NOT NULL,
  correo         VARCHAR(120) NOT NULL UNIQUE,
  password_hash  VARCHAR(255) NOT NULL,
  activo         BOOLEAN      NOT NULL DEFAULT TRUE,
  creado_en      TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- 3. Planes de internet que vende el ISP
CREATE TABLE planes (
  id_plan          SERIAL PRIMARY KEY,
  nombre           VARCHAR(50)   NOT NULL UNIQUE,
  velocidad_mbps   INT           NOT NULL CHECK (velocidad_mbps > 0),
  precio_mensual   NUMERIC(10,2) NOT NULL CHECK (precio_mensual > 0)
);

-- 4. Clientes residenciales (usuarios de la app móvil)
CREATE TABLE clientes (
  id_cliente   SERIAL PRIMARY KEY,
  cedula       VARCHAR(13)  NOT NULL UNIQUE,
  nombre       VARCHAR(80)  NOT NULL,
  telefono     VARCHAR(15)  NOT NULL,
  correo       VARCHAR(120),
  direccion    VARCHAR(200) NOT NULL,
  creado_en    TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- 5. Contratos de servicio (un cliente puede tener varios)
CREATE TABLE contratos (
  id_contrato     SERIAL PRIMARY KEY,
  numero          VARCHAR(12)  NOT NULL UNIQUE,
  id_cliente      INT          NOT NULL REFERENCES clientes(id_cliente),
  id_plan         INT          NOT NULL REFERENCES planes(id_plan),
  fecha_inicio    DATE         NOT NULL,
  estado          VARCHAR(12)  NOT NULL DEFAULT 'ACTIVO'
                  CHECK (estado IN ('ACTIVO','SUSPENDIDO','CANCELADO'))
);

-- 6. Facturas mensuales de cada contrato
CREATE TABLE facturas (
  id_factura        SERIAL PRIMARY KEY,
  id_contrato       INT           NOT NULL REFERENCES contratos(id_contrato),
  periodo           CHAR(7)       NOT NULL,          -- AAAA-MM
  monto             NUMERIC(10,2) NOT NULL CHECK (monto >= 0),
  fecha_emision     DATE          NOT NULL,
  fecha_vencimiento DATE          NOT NULL,
  estado            VARCHAR(10)   NOT NULL DEFAULT 'PENDIENTE'
                    CHECK (estado IN ('PENDIENTE','PAGADA','VENCIDA')),
  UNIQUE (id_contrato, periodo)
);

-- 7. Pagos reportados por el cliente con foto del comprobante
CREATE TABLE pagos (
  id_pago          SERIAL PRIMARY KEY,
  id_factura       INT           NOT NULL REFERENCES facturas(id_factura),
  monto            NUMERIC(10,2) NOT NULL CHECK (monto > 0),
  banco            VARCHAR(50)   NOT NULL,
  referencia       VARCHAR(40)   NOT NULL,
  ruta_comprobante VARCHAR(255)  NOT NULL,
  estado           VARCHAR(10)   NOT NULL DEFAULT 'PENDIENTE'
                   CHECK (estado IN ('PENDIENTE','APROBADO','RECHAZADO')),
  motivo_rechazo   VARCHAR(200),
  reportado_en     TIMESTAMP     NOT NULL DEFAULT NOW(),
  id_usuario_valida INT          REFERENCES usuarios(id_usuario),
  validado_en      TIMESTAMP
);

-- 8. Catálogo de tipos de avería
CREATE TABLE tipos_averia (
  id_tipo      SERIAL PRIMARY KEY,
  nombre       VARCHAR(40) NOT NULL UNIQUE
);

-- 9. Averías reportadas por el cliente
CREATE TABLE averias (
  id_averia      SERIAL PRIMARY KEY,
  numero_caso    VARCHAR(12)  NOT NULL UNIQUE,
  id_contrato    INT          NOT NULL REFERENCES contratos(id_contrato),
  id_tipo        INT          NOT NULL REFERENCES tipos_averia(id_tipo),
  descripcion    VARCHAR(500) NOT NULL,
  estado         VARCHAR(12)  NOT NULL DEFAULT 'ABIERTA'
                 CHECK (estado IN ('ABIERTA','EN_PROCESO','RESUELTA')),
  reportada_en   TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- 10. Historial de cambios de estado y notas de cada avería
CREATE TABLE seguimientos_averia (
  id_seguimiento SERIAL PRIMARY KEY,
  id_averia      INT          NOT NULL REFERENCES averias(id_averia),
  id_usuario     INT          NOT NULL REFERENCES usuarios(id_usuario),
  estado         VARCHAR(12)  NOT NULL
                 CHECK (estado IN ('ABIERTA','EN_PROCESO','RESUELTA')),
  nota           VARCHAR(300),
  registrado_en  TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_facturas_contrato ON facturas(id_contrato);
CREATE INDEX idx_pagos_estado      ON pagos(estado);
CREATE INDEX idx_averias_contrato  ON averias(id_contrato);

-- =====================================================================
-- Registros de prueba (mínimo 3 por tabla)
-- =====================================================================
INSERT INTO roles (nombre, descripcion) VALUES
 ('SUPERVISOR','Administra usuarios, importa datos y ve reportes'),
 ('AGENTE','Valida pagos y atiende averías'),
 ('TECNICO','Actualiza el estado de las averías en campo');

INSERT INTO usuarios (id_rol, nombre, correo, password_hash) VALUES
 (1,'María Rodríguez','supervisor@mijdimax.test','$2b$10$hashDePruebaSupervisor'),
 (2,'Carlos Peña','agente1@mijdimax.test','$2b$10$hashDePruebaAgente0001'),
 (3,'Luis Almonte','tecnico1@mijdimax.test','$2b$10$hashDePruebaTecnico001');

INSERT INTO planes (nombre, velocidad_mbps, precio_mensual) VALUES
 ('Hogar 50',50,1200.00),('Hogar 100',100,1650.00),('Hogar 200',200,2200.00);

INSERT INTO clientes (cedula, nombre, telefono, correo, direccion) VALUES
 ('031-0000001-1','Ana Martínez','809-555-0101','ana.m@correo.test','C/ Principal #12, Santiago'),
 ('031-0000002-2','Pedro Gómez','829-555-0102',NULL,'Av. Central #45, Santiago'),
 ('031-0000003-3','Rosa Jiménez','849-555-0103','rosa.j@correo.test','C/ 5 #8, Luperón');

INSERT INTO contratos (numero, id_cliente, id_plan, fecha_inicio, estado) VALUES
 ('C-10001',1,2,'2025-03-01','ACTIVO'),
 ('C-10002',2,1,'2025-07-15','SUSPENDIDO'),
 ('C-10003',3,3,'2026-01-10','ACTIVO');

INSERT INTO facturas (id_contrato, periodo, monto, fecha_emision, fecha_vencimiento, estado) VALUES
 (1,'2026-10',1650.00,'2026-10-01','2026-10-15','PAGADA'),
 (1,'2026-11',1650.00,'2026-11-01','2026-11-15','PAGADA'),
 (1,'2026-12',1650.00,'2026-12-01','2026-12-15','PENDIENTE'),
 (2,'2026-11',1200.00,'2026-11-01','2026-11-15','VENCIDA'),
 (3,'2026-12',2200.00,'2026-12-01','2026-12-15','PENDIENTE');

INSERT INTO pagos (id_factura, monto, banco, referencia, ruta_comprobante, estado, motivo_rechazo, id_usuario_valida, validado_en) VALUES
 (2,1650.00,'Banco Popular','TRX-884512','uploads/comprobantes/2026/11/c10001.jpg','APROBADO',NULL,2,'2026-11-10 10:20'),
 (3,1650.00,'Banreservas','TRX-990134','uploads/comprobantes/2026/12/c10001.jpg','PENDIENTE',NULL,NULL,NULL),
 (4,1200.00,'BHD','TRX-771203','uploads/comprobantes/2026/11/c10002.jpg','RECHAZADO','La foto no se lee; vuelva a subirla',2,'2026-11-20 15:05');

INSERT INTO tipos_averia (nombre) VALUES
 ('Sin internet'),('Internet lento'),('Conexión intermitente'),('Otro');

INSERT INTO averias (numero_caso, id_contrato, id_tipo, descripcion, estado) VALUES
 ('AV-000101',1,2,'La velocidad baja mucho en la noche','RESUELTA'),
 ('AV-000102',3,1,'No tengo internet desde ayer, la luz roja del equipo parpadea','EN_PROCESO'),
 ('AV-000103',1,3,'Se desconecta cada cierto tiempo','ABIERTA');

INSERT INTO seguimientos_averia (id_averia, id_usuario, estado, nota) VALUES
 (1,2,'EN_PROCESO','Se revisó la señal; se programó visita'),
 (1,3,'RESUELTA','Se cambió el conector de fibra'),
 (2,2,'EN_PROCESO','Técnico asignado para hoy en la tarde');

-- Verificación rápida: cantidad de registros por tabla
SELECT 'roles' AS tabla, COUNT(*) FROM roles UNION ALL
SELECT 'usuarios', COUNT(*) FROM usuarios UNION ALL
SELECT 'planes', COUNT(*) FROM planes UNION ALL
SELECT 'clientes', COUNT(*) FROM clientes UNION ALL
SELECT 'contratos', COUNT(*) FROM contratos UNION ALL
SELECT 'facturas', COUNT(*) FROM facturas UNION ALL
SELECT 'pagos', COUNT(*) FROM pagos UNION ALL
SELECT 'tipos_averia', COUNT(*) FROM tipos_averia UNION ALL
SELECT 'averias', COUNT(*) FROM averias UNION ALL
SELECT 'seguimientos_averia', COUNT(*) FROM seguimientos_averia;

-- Consulta de ejemplo (HU-02): balance pendiente por contrato
SELECT c.numero, cl.nombre, COALESCE(SUM(f.monto),0) AS balance_pendiente
FROM contratos c
JOIN clientes cl ON cl.id_cliente = c.id_cliente
LEFT JOIN facturas f ON f.id_contrato = c.id_contrato AND f.estado <> 'PAGADA'
GROUP BY c.numero, cl.nombre ORDER BY c.numero;
