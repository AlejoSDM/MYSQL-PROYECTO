![alt text](image.png)
---
# Pizzería Don Piccolo 🍕

**Sistema de Gestión de Pedidos y Domicilios — MySQL**

Base de datos relacional desarrollada en **MySQL** que permite gestionar el proceso completo de venta de una pizzería: clientes, pizzas, ingredientes, pedidos, repartidores, domicilios y pagos. El sistema aplica funciones, procedimientos y triggers para automatizar los cálculos y reglas del negocio directamente en la base de datos.

---

# 🔍️ Problemática que resuelve

La Pizzería Don Piccolo manejaba sus pedidos de forma manual, lo que generaba retrasos en la atención y errores en los registros de clientes y entregas. No había control claro del stock de ingredientes, ni forma de saber qué repartidor estaba disponible, ni un historial de cambios de precios.

Para solucionar esta situación, se diseñó una base de datos relacional normalizada que permite registrar cada pedido desde que se hace hasta que se entrega y se paga, descontando automáticamente el stock de ingredientes usados, calculando el total de cada pedido (pizzas + envío + IVA) y dejando un historial de auditoría de los cambios de precio.

---

# ✨ Funcionalidades principales

- Registro y gestión de clientes, empleados y repartidores.✅
- Registro de pizzas, tamaños, tipos e ingredientes.✅
- Gestión de pedidos, detalle de pizzas y pagos.✅
- Asignación de domicilios y control de zonas de reparto.✅
- Cálculo automático del total del pedido (función).✅
- Cálculo de la ganancia neta diaria (función).✅
- Descuento automático de stock de ingredientes (trigger).✅
- Auditoría de cambios de precio de pizzas (trigger).✅
- Liberación automática del repartidor al terminar un domicilio (trigger).✅
- Vistas de resumen para consultas rápidas del negocio.✅

---

# 🦖 Estructura del proyecto

```
pizzeria_don_piccolo_tablas.sql   # Creación de la base de datos y las tablas
funciones.sql                     # Funciones de cálculo (total del pedido, ganancia diaria)
procedimiento.sql                 # Procedimiento para registrar la entrega de un domicilio
triggers.sql                      # Triggers de stock, auditoría de precios y disponibilidad
consultas.sql                     # Consultas de negocio (BETWEEN, JOIN, GROUP BY, HAVING, LIKE, subconsulta)
vistas.sql                        # Vistas de resumen
```

---

# 👤 Personas: clientes, empleados y repartidores

Todas comparten los datos comunes de `personas` (nombre, apellido, dirección):

- **`personas`** — tabla base.
- **`telefonos`** — teléfonos de cada persona (una persona puede tener varios).
- **`clientes`** — subtipo de persona: correo y fecha de registro.
- **`empleados`** — subtipo de persona: fecha de contratación y salario.
- **`repartidores`** — subtipo de empleado: zona asignada y estado (Disponible / No disponible).

---

# 🍕 Pizzas e ingredientes

- **`ingredientes`** — nombre, precio unitario (el costo), stock y stock mínimo.
- **`tamaños_pizza`** y **`tipos_pizza`** — catálogos de tamaño y tipo de pizza.
- **`pizzas`** — nombre, tamaño, tipo y precio de venta (`precio_base`).
- **`pizza_ingredientes`** — receta de cada pizza (qué ingredientes lleva y en qué cantidad).
- **`historial_precios`** — guarda cada cambio de precio de una pizza.

---

# 📦️ Pedidos, domicilios y pagos

- **`zonas`** — zonas de reparto y su costo de envío base.
- **`metodos_pago`**, **`estados_pedido`**, **`estados_pago`** — catálogos usados en varias tablas.
- **`pedidos`** — cliente, fecha, método de pago, estado y total.
- **`detalle_pedido`** — pizzas incluidas en cada pedido, con cantidad y precio al momento de ordenar.
- **`domicilios`** — repartidor asignado, hora de salida y entrega, distancia y costo de envío.
- **`pagos`** — método, monto, fecha y estado del pago de cada pedido.

El sistema se encarga de:

- Descontar el stock de ingredientes cuando se agrega una pizza a un pedido.
- Calcular el total del pedido con IVA incluido.
- Marcar un pedido como entregado cuando el domicilio registra su hora de entrega.
- Dejar libre al repartidor una vez termina su domicilio.

---

# Consultas y reportes 📄

El sistema permite realizar consultas como:

- Clientes con pedidos entre dos fechas.
- Pizzas más vendidas.
- Pedidos por repartidor.
- Promedio de tiempo de entrega por zona.
- Clientes que gastaron más de un monto determinado.
- Búsqueda de pizzas por coincidencia parcial de nombre.
- Clientes frecuentes (más de 5 pedidos en un mismo mes).

Ejemplos:

```sql
-- Total que debe pagar un pedido
SELECT calcular_total_pedido(1);

-- Ganancia neta de un día puntual
SELECT ganancia_neta_diaria('2026-08-26');

-- Marcar un domicilio como entregado
UPDATE domicilios SET hora_entrega = NOW() WHERE id_domicilio = 1;
CALL registrar_entrega(1);

-- Pizza más vendida
SELECT pizzas.nombre, COUNT(detalle_pedido.id_pizza) AS veces_vendida
FROM detalle_pedido
LEFT JOIN pizzas ON pizzas.id_pizza = detalle_pedido.id_pizza
GROUP BY pizzas.nombre
ORDER BY veces_vendida DESC;

-- Ingredientes que hay que reponer
SELECT * FROM vista_stock_bajo;
```

Estos reportes ayudan a la administración a mantener el control del inventario, las ventas y el desempeño de los repartidores.

---

# Tecnologías utilizadas 📱

| Herramienta | Uso |
|---|---|
| MySQL 8 | Motor de base de datos |
| MySQL Workbench | Diseño, ejecución y diagrama EER |

---

# Cómo ejecutar el proyecto

Ejecuta los scripts **en este orden** dentro de MySQL Workbench:

```sql
-- 1. Crear la base de datos y las tablas
SOURCE pizzeria_don_piccolo_tablas.sql;

-- 2. Insertar los catálogos básicos (necesarios para que funcionen las FK)
INSERT INTO estados_pedido (nombre_estado) VALUES ('Pendiente'),('En preparación'),('Entregado'),('Cancelado');
INSERT INTO estados_pago (nombre_estado) VALUES ('Pendiente'),('Completado'),('Fallido');
INSERT INTO metodos_pago (nombre_metodo) VALUES ('Efectivo'),('Tarjeta'),('App');
INSERT INTO tamaños_pizza (nombre_tamaño) VALUES ('Pequeña'),('Mediana'),('Grande'),('Familiar');
INSERT INTO tipos_pizza (nombre_tipo) VALUES ('Clásica'),('Vegetariana'),('Especial');

-- 3. Crear las funciones
SOURCE funciones.sql;

-- 4. Crear el procedimiento
SOURCE procedimiento.sql;

-- 5. Crear los triggers
SOURCE triggers.sql;

-- 6. Crear las vistas
SOURCE vistas.sql;

-- 7. Probar las consultas de negocio
SOURCE consultas.sql;
```

Para ver el diagrama entidad-relación: **Database → Reverse Engineer...**, elige la conexión y el schema `PizzeriaDonPiccolo`. Workbench arma el diagrama solo.

---

## 🧠 Autor

Este proyecto fue completamente diseñado, modelado y desarrollado por [ALEJANDRO SOLANO DURAN](alejosdml@gmail.com) como parte de su formación en Campusland.

---

## 📫 Contacto

¿Dudas o sugerencias? Puedes escribirme a:

- 📧 alejosdml@gmail.com

---

## 📌 Licencia

Este proyecto está disponible para fines educativos y de demostración. No usar en producción sin autorización.