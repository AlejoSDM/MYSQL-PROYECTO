-- =====================================================================
-- 1. Resumen de pedidos por cliente
--    (nombre, cantidad de pedidos, total gastado)
-- =====================================================================
CREATE VIEW vista_resumen_clientes AS
SELECT personas.nombre, personas.apellido,
       COUNT(pedidos.id_pedido) AS cantidad_pedidos,
       SUM(pedidos.total) AS total_gastado
FROM pedidos
LEFT JOIN clientes ON clientes.id_persona = pedidos.id_cliente
LEFT JOIN personas ON personas.id_persona = clientes.id_persona
GROUP BY personas.nombre, personas.apellido;
 
-- Uso: SELECT * FROM vista_resumen_clientes;
 
 
-- =====================================================================
-- 2. Desempeño de repartidores
--    (número de entregas, tiempo promedio de entrega, zona)
-- =====================================================================
CREATE VIEW vista_desempeno_repartidores AS
SELECT personas.nombre, personas.apellido,
       zonas.nombre_zona,
       COUNT(domicilios.id_domicilio) AS numero_entregas,
       AVG(TIMESTAMPDIFF(MINUTE, domicilios.hora_salida, domicilios.hora_entrega)) AS promedio_minutos
FROM domicilios
LEFT JOIN repartidores ON repartidores.id_persona = domicilios.id_repartidor
LEFT JOIN personas ON personas.id_persona = repartidores.id_persona
LEFT JOIN zonas ON zonas.id_zona = repartidores.id_zona
GROUP BY personas.nombre, personas.apellido, zonas.nombre_zona;
 
-- Uso: SELECT * FROM vista_desempeno_repartidores;
 
 
-- =====================================================================
-- 3. Ingredientes con stock por debajo del mínimo permitido
-- =====================================================================
CREATE VIEW vista_stock_bajo AS
SELECT id_ingrediente, nombre, stock, stock_minimo
FROM ingredientes
WHERE stock < stock_minimo;
 
-- Uso: SELECT * FROM vista_stock_bajo;