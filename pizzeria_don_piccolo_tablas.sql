CREATE DATABASE IF NOT EXISTS PizzeriaDonPiccolo CHARACTER SET utf8mb4;
USE PizzeriaDonPiccolo;

-- PERSONAS (datos comunes de clientes y empleados)
CREATE TABLE personas (
  id_persona INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(60) NOT NULL,
  apellido VARCHAR(60) NOT NULL,
  direccion VARCHAR(200) NOT NULL
);

-- TELEFONOS (una persona puede tener varios)
CREATE TABLE telefonos (
  id_telefono INT AUTO_INCREMENT PRIMARY KEY,
  numero VARCHAR(20) NOT NULL,
  persona_fk INT NOT NULL,
  FOREIGN KEY (persona_fk) REFERENCES personas(id_persona)
);

-- CLIENTES (subtipo de persona)
CREATE TABLE clientes (
  id_persona INT PRIMARY KEY,
  correo VARCHAR(120),
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_persona) REFERENCES personas(id_persona)
);

-- INGREDIENTES (aquí van los precios y el stock)
CREATE TABLE ingredientes (
  id_ingrediente INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL,
  precio_unitario DOUBLE NOT NULL,
  unidad_medida VARCHAR(20) NOT NULL,
  stock DOUBLE NOT NULL,
  stock_minimo DOUBLE NOT NULL
);

-- ZONAS DE REPARTO
CREATE TABLE zonas (
  id_zona INT AUTO_INCREMENT PRIMARY KEY,
  nombre_zona VARCHAR(60) NOT NULL,
  costo_envio_base DOUBLE NOT NULL
);

-- TAMAÑOS DE PIZZA
CREATE TABLE tamaños_pizza (
  id_tamaño INT AUTO_INCREMENT PRIMARY KEY,
  nombre_tamaño VARCHAR(30) NOT NULL
);

-- TIPOS DE PIZZA
CREATE TABLE tipos_pizza (
  id_tipo INT AUTO_INCREMENT PRIMARY KEY,
  nombre_tipo VARCHAR(30) NOT NULL
);

-- PIZZAS
CREATE TABLE pizzas (
  id_pizza INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL,
  tamaño_fk INT NOT NULL,
  tipo_fk INT NOT NULL,
  precio_base DOUBLE NOT NULL,
  FOREIGN KEY (tamaño_fk) REFERENCES tamaños_pizza(id_tamaño),
  FOREIGN KEY (tipo_fk) REFERENCES tipos_pizza(id_tipo)
);

-- PIZZA_INGREDIENTES (receta de cada pizza)
CREATE TABLE pizza_ingredientes (
  id_pizza INT NOT NULL,
  id_ingrediente INT NOT NULL,
  cantidad_requerida DOUBLE NOT NULL,
  PRIMARY KEY (id_pizza, id_ingrediente),
  FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza),
  FOREIGN KEY (id_ingrediente) REFERENCES ingredientes(id_ingrediente)
);

-- EMPLEADOS (subtipo de persona)
CREATE TABLE empleados (
  id_persona INT PRIMARY KEY,
  fecha_contratacion DATETIME NOT NULL,
  salario DOUBLE NOT NULL,
  FOREIGN KEY (id_persona) REFERENCES personas(id_persona)
);

-- REPARTIDORES (subtipo de empleado)
CREATE TABLE repartidores (
  id_persona INT PRIMARY KEY,
  id_zona INT NOT NULL,
  estado VARCHAR(20) NOT NULL,
  FOREIGN KEY (id_persona) REFERENCES empleados(id_persona),
  FOREIGN KEY (id_zona) REFERENCES zonas(id_zona)
);

-- METODOS DE PAGO
CREATE TABLE metodos_pago (
  id_metodo_pago INT AUTO_INCREMENT PRIMARY KEY,
  nombre_metodo VARCHAR(30) NOT NULL
);

-- ESTADOS DE PEDIDO
CREATE TABLE estados_pedido (
  id_estado_pedido INT AUTO_INCREMENT PRIMARY KEY,
  nombre_estado VARCHAR(30) NOT NULL
);

-- PEDIDOS
CREATE TABLE pedidos (
  id_pedido INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente INT NOT NULL,
  fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_metodo_pago INT NOT NULL,
  id_estado_pedido INT NOT NULL,
  total DOUBLE NOT NULL,
  FOREIGN KEY (id_cliente) REFERENCES clientes(id_persona),
  FOREIGN KEY (id_metodo_pago) REFERENCES metodos_pago(id_metodo_pago),
  FOREIGN KEY (id_estado_pedido) REFERENCES estados_pedido(id_estado_pedido)
);

-- DETALLE_PEDIDO (pizzas de cada pedido)
CREATE TABLE detalle_pedido (
  id_detalle INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  id_pizza INT NOT NULL,
  cantidad INT NOT NULL,
  precio_unitario DOUBLE NOT NULL,
  subtotal DOUBLE NOT NULL,
  FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
  FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza)
);

-- DOMICILIOS (uno por pedido)
CREATE TABLE domicilios (
  id_domicilio INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL UNIQUE,
  id_repartidor INT NOT NULL,
  hora_salida DATETIME,
  hora_entrega DATETIME,
  distancia_km DOUBLE NOT NULL,
  costo_envio DOUBLE NOT NULL,
  FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
  FOREIGN KEY (id_repartidor) REFERENCES repartidores(id_persona)
);

-- ESTADOS DE PAGO
CREATE TABLE estados_pago (
  id_estado_pago INT AUTO_INCREMENT PRIMARY KEY,
  nombre_estado VARCHAR(30) NOT NULL
);

-- PAGOS (uno por pedido)
CREATE TABLE pagos (
  id_pago INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL UNIQUE,
  id_metodo_pago INT NOT NULL,
  monto DOUBLE NOT NULL,
  fecha_pago DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_estado_pago INT NOT NULL,
  FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
  FOREIGN KEY (id_metodo_pago) REFERENCES metodos_pago(id_metodo_pago),
  FOREIGN KEY (id_estado_pago) REFERENCES estados_pago(id_estado_pago)
);

-- HISTORIAL DE PRECIOS (auditoría de cambios de precio de pizzas)
CREATE TABLE historial_precios (
  id_historial INT AUTO_INCREMENT PRIMARY KEY,
  id_pizza INT NOT NULL,
  precio_anterior DOUBLE NOT NULL,
  precio_nuevo DOUBLE NOT NULL,
  fecha_cambio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza)
);

USE PizzeriaDonPiccolo;

-- ==========================================
-- PERSONAS
-- ==========================================

INSERT INTO personas (id_persona, nombre, apellido, direccion) VALUES
(1, 'Alejandro', 'Gómez', 'Calle 45 #12-30'),
(2, 'Mariana', 'Rodríguez', 'Carrera 18 #34-21'),
(3, 'Carlos', 'Martínez', 'Calle 52 #20-15'),
(4, 'Sofía', 'Hernández', 'Carrera 25 #40-10'),
(5, 'Daniel', 'López', 'Calle 30 #15-42'),
(6, 'Valentina', 'Pérez', 'Carrera 11 #50-22'),
(7, 'Andrés', 'Torres', 'Calle 60 #18-33'),
(8, 'Laura', 'Ramírez', 'Carrera 22 #28-16'),
(9, 'Mateo', 'Castro', 'Calle 41 #14-19'),
(10, 'Camila', 'Moreno', 'Carrera 16 #39-27'),

(11, 'Julián', 'Sánchez', 'Calle 10 #5-20'),
(12, 'Paula', 'Vargas', 'Carrera 8 #12-15'),
(13, 'Sebastián', 'Rojas', 'Calle 22 #8-30'),
(14, 'Felipe', 'Mendoza', 'Carrera 17 #25-12'),
(15, 'Natalia', 'Suárez', 'Calle 35 #10-18'),
(16, 'David', 'Navarro', 'Carrera 20 #16-25');


-- ==========================================
-- TELÉFONOS
-- ==========================================

INSERT INTO telefonos (id_telefono, numero, persona_fk) VALUES
(1, '3001112233', 1),
(2, '3012223344', 2),
(3, '3023334455', 3),
(4, '3034445566', 4),
(5, '3045556677', 5),
(6, '3056667788', 6),
(7, '3067778899', 7),
(8, '3078889900', 8),
(9, '3081112233', 9),
(10, '3092223344', 10),

(11, '3103334455', 11),
(12, '3114445566', 12),
(13, '3125556677', 13),
(14, '3136667788', 14),
(15, '3147778899', 15),
(16, '3158889900', 16);


-- ==========================================
-- CLIENTES
-- ==========================================

INSERT INTO clientes (id_persona, correo, fecha_registro) VALUES
(1, 'alejandro@gmail.com', '2025-12-10 09:00:00'),
(2, 'mariana@gmail.com', '2025-12-15 10:30:00'),
(3, 'carlos@gmail.com', '2025-12-20 11:00:00'),
(4, 'sofia@gmail.com', '2026-01-02 14:00:00'),
(5, 'daniel@gmail.com', '2026-01-03 15:30:00'),
(6, 'valentina@gmail.com', '2026-01-05 09:20:00'),
(7, 'andres@gmail.com', '2026-01-08 16:10:00'),
(8, 'laura@gmail.com', '2026-01-10 13:45:00'),
(9, 'mateo@gmail.com', '2026-01-15 17:00:00'),
(10, 'camila@gmail.com', '2026-01-18 18:30:00');


-- ==========================================
-- EMPLEADOS
-- ==========================================

INSERT INTO empleados (id_persona, fecha_contratacion, salario) VALUES
(11, '2024-01-10 08:00:00', 1800000),
(12, '2024-03-15 08:00:00', 1900000),
(13, '2024-06-20 08:00:00', 1850000),
(14, '2025-01-12 08:00:00', 1750000),
(15, '2025-04-18 08:00:00', 1800000),
(16, '2025-08-22 08:00:00', 1850000);

-- ==========================================
-- ZONAS
-- ==========================================

INSERT INTO zonas (id_zona, nombre_zona, costo_envio_base) VALUES
(1, 'Zona Norte', 5000),
(2, 'Zona Centro', 7000),
(3, 'Zona Sur', 9000);


-- ==========================================
-- REPARTIDORES
-- ==========================================

INSERT INTO repartidores (id_persona, id_zona, estado) VALUES
(14, 1, 'disponible'),
(15, 2, 'disponible'),
(16, 3, 'disponible');

-- ==========================================
-- TAMAÑOS
-- ==========================================

INSERT INTO `tamaños_pizza` (id_tamaño, nombre_tamaño) VALUES
(1, 'Personal'),
(2, 'Mediana'),
(3, 'Grande'),
(4, 'Familiar');


-- ==========================================
-- TIPOS
-- ==========================================

INSERT INTO tipos_pizza (id_tipo, nombre_tipo) VALUES
(1, 'Clásica'),
(2, 'Especial'),
(3, 'Vegetariana');


-- ==========================================
-- PIZZAS
-- ==========================================

INSERT INTO pizzas
(id_pizza, nombre, tamaño_fk, tipo_fk, precio_base) VALUES
(1, 'Margarita', 2, 1, 25000),
(2, 'Pepperoni', 2, 1, 30000),
(3, 'Hawaiana', 3, 1, 35000),
(4, 'Carnes', 3, 2, 40000),
(5, 'Vegetariana', 2, 3, 28000),
(6, 'Pollo BBQ', 3, 2, 33000),
(7, 'Cuatro Quesos', 3, 2, 38000),
(8, 'Don Piccolo Especial', 4, 2, 45000);

-- ==========================================
-- INGREDIENTES
-- ==========================================

INSERT INTO ingredientes
(id_ingrediente, nombre, precio_unitario, unidad_medida, stock, stock_minimo) VALUES
(1, 'Harina', 2500, 'kg', 50, 10),
(2, 'Salsa de tomate', 4000, 'litro', 20, 5),
(3, 'Queso mozzarella', 18000, 'kg', 30, 8),
(4, 'Pepperoni', 22000, 'kg', 15, 5),
(5, 'Jamón', 16000, 'kg', 20, 5),
(6, 'Piña', 7000, 'kg', 12, 4),
(7, 'Carne de res', 24000, 'kg', 20, 5),
(8, 'Pollo', 18000, 'kg', 20, 5),
(9, 'Champiñones', 10000, 'kg', 8, 3),
(10, 'Aceitunas', 9000, 'kg', 6, 2);

-- ==========================================
-- PIZZA_INGREDIENTES
-- ==========================================

INSERT INTO pizza_ingredientes
(id_pizza, id_ingrediente, cantidad_requerida) VALUES

-- Margarita
(1, 1, 0.250),
(1, 2, 0.080),
(1, 3, 0.150),

-- Pepperoni
(2, 1, 0.250),
(2, 2, 0.080),
(2, 3, 0.150),
(2, 4, 0.080),

-- Hawaiana
(3, 1, 0.300),
(3, 2, 0.100),
(3, 3, 0.180),
(3, 5, 0.080),
(3, 6, 0.070),

-- Carnes
(4, 1, 0.300),
(4, 2, 0.100),
(4, 3, 0.180),
(4, 5, 0.080),
(4, 7, 0.100),

-- Vegetariana
(5, 1, 0.250),
(5, 2, 0.080),
(5, 3, 0.150),
(5, 9, 0.060),
(5, 10, 0.040),

-- Pollo BBQ
(6, 1, 0.300),
(6, 2, 0.100),
(6, 3, 0.180),
(6, 8, 0.100),

-- Cuatro Quesos
(7, 1, 0.300),
(7, 3, 0.250),

-- Don Piccolo Especial
(8, 1, 0.350),
(8, 2, 0.120),
(8, 3, 0.250),
(8, 4, 0.070),
(8, 5, 0.070),
(8, 8, 0.080),
(8, 10, 0.040);

-- ==========================================
-- MÉTODOS DE PAGO
-- ==========================================

INSERT INTO metodos_pago (id_metodo_pago, nombre_metodo) VALUES
(1, 'Efectivo'),
(2, 'Tarjeta'),
(3, 'Nequi'),
(4, 'Daviplata');


-- ==========================================
-- ESTADOS DEL PEDIDO
-- ==========================================

INSERT INTO estados_pedido (id_estado_pedido, nombre_estado) VALUES
(1, 'Pendiente'),
(2, 'Preparando'),
(3, 'En camino'),
(4, 'Entregado'),
(5, 'Cancelado');


-- ==========================================
-- ESTADOS DEL PAGO
-- ==========================================

INSERT INTO estados_pago (id_estado_pago, nombre_estado) VALUES
(1, 'Pendiente'),
(2, 'Pagado'),
(3, 'Rechazado');

-- ==========================================
-- PEDIDOS
-- ==========================================

INSERT INTO pedidos
(id_pedido, id_cliente, fecha_hora, id_metodo_pago, id_estado_pedido, total) VALUES

-- Cliente 1: 6 pedidos en enero
(1, 1, '2026-01-05 12:30:00', 1, 4, 107100),
(2, 1, '2026-01-08 13:15:00', 2, 4, 91630),
(3, 1, '2026-01-12 18:20:00', 3, 4, 102340),
(4, 1, '2026-01-17 19:10:00', 1, 4, 91630),
(5, 1, '2026-01-22 20:00:00', 4, 4, 95200),
(6, 1, '2026-01-28 18:45:00', 2, 4, 130900),

-- Cliente 2
(7, 2, '2026-01-10 13:20:00', 3, 4, 73780),
(8, 2, '2026-01-18 19:30:00', 1, 4, 105910),
(9, 2, '2026-01-26 20:15:00', 2, 4, 78540),

-- Cliente 3
(10, 3, '2026-02-03 12:45:00', 1, 4, 95200),
(11, 3, '2026-02-12 18:00:00', 3, 4, 64260),
(12, 3, '2026-02-20 19:20:00', 4, 4, 77350),

-- Cliente 4
(13, 4, '2026-02-05 13:10:00', 2, 4, 95200),
(14, 4, '2026-02-15 18:30:00', 3, 4, 95200),
(15, 4, '2026-02-25 20:00:00', 1, 4, 101150),

-- Otros clientes
(16, 5, '2026-03-04 17:30:00', 2, 4, 108290),
(17, 6, '2026-03-10 19:00:00', 3, 4, 103530),
(18, 7, '2026-03-18 20:20:00', 1, 4, 79730),
(19, 8, '2026-04-02 18:15:00', 4, 4, 86870),
(20, 9, '2026-04-08 19:10:00', 2, 4, 89250),
(21, 10, '2026-04-15 20:30:00', 3, 4, 105910);

-- ==========================================
-- DETALLE PEDIDO
-- ==========================================

INSERT INTO detalle_pedido
(id_detalle, id_pedido, id_pizza, cantidad, precio_unitario, subtotal) VALUES

-- Pedido 1
(1, 1, 1, 2, 25000, 50000),
(2, 1, 3, 1, 35000, 35000),

-- Pedido 2
(3, 2, 2, 1, 30000, 30000),
(4, 2, 4, 1, 40000, 40000),

-- Pedido 3
(5, 3, 1, 1, 25000, 25000),
(6, 3, 5, 2, 28000, 56000),

-- Pedido 4
(7, 4, 3, 2, 35000, 70000),

-- Pedido 5
(8, 5, 6, 1, 33000, 33000),
(9, 5, 7, 1, 38000, 38000),

-- Pedido 6
(10, 6, 2, 2, 30000, 60000),
(11, 6, 8, 1, 45000, 45000),

-- Pedido 7
(12, 7, 1, 1, 25000, 25000),
(13, 7, 2, 1, 30000, 30000),

-- Pedido 8
(14, 8, 4, 2, 40000, 80000),

-- Pedido 9
(15, 9, 5, 1, 28000, 28000),
(16, 9, 6, 1, 33000, 33000),

-- Pedido 10
(17, 10, 3, 1, 35000, 35000),
(18, 10, 7, 1, 38000, 38000),

-- Pedido 11
(19, 11, 8, 1, 45000, 45000),

-- Pedido 12
(20, 12, 2, 2, 30000, 60000),

-- Pedido 13
(21, 13, 1, 3, 25000, 75000),

-- Pedido 14
(22, 14, 4, 1, 40000, 40000),
(23, 14, 6, 1, 33000, 33000),

-- Pedido 15
(24, 15, 7, 2, 38000, 76000),

-- Pedido 16
(25, 16, 5, 2, 28000, 56000),
(26, 16, 2, 1, 30000, 30000),

-- Pedido 17
(27, 17, 3, 1, 35000, 35000),
(28, 17, 8, 1, 45000, 45000),

-- Pedido 18
(29, 18, 1, 1, 25000, 25000),
(30, 18, 6, 1, 33000, 33000),

-- Pedido 19
(31, 19, 2, 1, 30000, 30000),
(32, 19, 7, 1, 38000, 38000),

-- Pedido 20
(33, 20, 4, 1, 40000, 40000),
(34, 20, 5, 1, 28000, 28000),

-- Pedido 21
(35, 21, 8, 1, 45000, 45000),
(36, 21, 3, 1, 35000, 35000);

-- ==========================================
-- DOMICILIOS
-- ==========================================

INSERT INTO domicilios
(id_domicilio, id_pedido, id_repartidor, hora_salida, hora_entrega, distancia_km, costo_envio) VALUES

(1, 1, 14, '2026-01-05 12:50:00', '2026-01-05 13:20:00', 3.2, 5000),
(2, 2, 15, '2026-01-08 13:35:00', '2026-01-08 14:10:00', 4.5, 7000),
(3, 3, 16, '2026-01-12 18:45:00', '2026-01-12 19:25:00', 6.2, 9000),
(4, 4, 14, '2026-01-17 19:30:00', '2026-01-17 20:00:00', 2.8, 5000),
(5, 5, 15, '2026-01-22 20:20:00', '2026-01-22 21:00:00', 5.1, 7000),
(6, 6, 16, '2026-01-28 19:10:00', '2026-01-28 19:50:00', 7.3, 9000),

(7, 7, 14, '2026-01-10 13:40:00', '2026-01-10 14:10:00', 3.5, 5000),
(8, 8, 15, '2026-01-18 19:50:00', '2026-01-18 20:35:00', 5.4, 7000),
(9, 9, 16, '2026-01-26 20:35:00', '2026-01-26 21:20:00', 8.0, 9000),

(10, 14, 15, '2026-02-15 18:50:00', '2026-02-15 19:30:00', 4.7, 7000),
(11, 15, 16, '2026-02-25 20:20:00', '2026-02-25 21:05:00', 6.8, 9000),

(12, 16, 14, '2026-03-04 17:50:00', '2026-03-04 18:20:00', 2.9, 5000),
(13, 17, 15, '2026-03-10 19:20:00', '2026-03-10 20:00:00', 4.9, 7000),
(14, 18, 16, '2026-03-18 20:40:00', '2026-03-18 21:30:00', 7.1, 9000),

(15, 19, 14, '2026-04-02 18:35:00', '2026-04-02 19:05:00', 3.1, 5000),
(16, 20, 15, '2026-04-08 19:30:00', '2026-04-08 20:10:00', 4.6, 7000),
(17, 21, 16, '2026-04-15 20:50:00', '2026-04-15 21:35:00', 7.5, 9000);


-- ==========================================
-- PAGOS
-- ==========================================

INSERT INTO pagos
(id_pago, id_pedido, id_metodo_pago, monto, fecha_pago, id_estado_pago) VALUES

(1, 1, 1, 107100, '2026-01-05 13:25:00', 2),
(2, 2, 2, 91630, '2026-01-08 14:15:00', 2),
(3, 3, 3, 102340, '2026-01-12 19:30:00', 2),
(4, 4, 1, 91630, '2026-01-17 20:05:00', 2),
(5, 5, 4, 95200, '2026-01-22 21:05:00', 2),
(6, 6, 2, 130900, '2026-01-28 19:55:00', 2),

(7, 7, 3, 73780, '2026-01-10 14:15:00', 2),
(8, 8, 1, 105910, '2026-01-18 20:40:00', 2),
(9, 9, 2, 78540, '2026-01-26 21:25:00', 2),

(10, 10, 1, 95200, '2026-02-03 13:30:00', 2),
(11, 11, 3, 64260, '2026-02-12 18:50:00', 2),
(12, 12, 4, 77350, '2026-02-20 20:00:00', 2),

(13, 13, 2, 95200, '2026-02-05 13:55:00', 2),
(14, 14, 3, 95200, '2026-02-15 19:35:00', 2),
(15, 15, 1, 101150, '2026-02-25 21:10:00', 2),

(16, 16, 2, 108290, '2026-03-04 18:25:00', 2),
(17, 17, 3, 103530, '2026-03-10 20:05:00', 2),
(18, 18, 1, 79730, '2026-03-18 21:35:00', 2),

(19, 19, 4, 86870, '2026-04-02 19:10:00', 2),
(20, 20, 2, 89250, '2026-04-08 20:15:00', 2),
(21, 21, 3, 105910, '2026-04-15 21:40:00', 2);

-- ==========================================
-- HISTORIAL DE PRECIOS
-- ==========================================

INSERT INTO historial_precios
(id_historial, id_pizza, precio_anterior, precio_nuevo, fecha_cambio) VALUES
(1, 1, 23000, 25000, '2025-12-01 10:00:00'),
(2, 2, 28000, 30000, '2025-12-01 10:05:00'),
(3, 3, 32000, 35000, '2025-12-01 10:10:00');