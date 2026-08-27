
-- =====================================================================
-- 1. Clientes con pedidos entre dos fechas (BETWEEN)
-- =====================================================================
-- SELECCIONA LOS NOMBRES, APELLIDOS DE LA TABLA PERSONAS
-- SELECCIONA LOS IDS Y LA FECHA DE LA HORA A LA QUE VAMOS A FILTRAR DE LA TABLA PEDIDOS
SELECT personas.nombre, personas.apellido, pedidos.id_pedido, pedidos.fecha_hora
FROM pedidos
-- HACE LA COMPARACION CON EL ID DE LA PERSONA EN CLIENTES QUE TENGA EL MISMO ID EN EL ID CLIENTE EN PEDIDOS
LEFT JOIN clientes ON clientes.id_persona = pedidos.id_cliente
LEFT JOIN personas ON personas.id_persona = clientes.id_persona
WHERE pedidos.fecha_hora BETWEEN '2026-01-05' AND '2026-01-17';


-- =====================================================================
-- 2. Pizzas más vendidas (GROUP BY y COUNT)
-- =====================================================================

-- CUENTA LOS IDS DE LAS PIZZAS QUE SALEN EN LA TABLA DETALLE_PEDIDO 
SELECT pizzas.nombre, COUNT(detalle_pedido.id_pizza) AS veces_vendida
FROM detalle_pedido
-- SOLO CUENTA LOS IDS QUE EXISTAN EN LA TABLA PIZZAS Y LA TABLA DETALLE DE PEDIDOS
LEFT JOIN pizzas ON pizzas.id_pizza = detalle_pedido.id_pizza
-- AGRUPA POR EL NOMBRE
GROUP BY pizzas.nombre
-- ORDENA DE MAYOR A MENOR LAS VECES VENDIDAS QUE SERIAN LA CANTIDAD DE VECES QUE APARECEN LOS IDS
ORDER BY veces_vendida DESC;


-- =====================================================================
-- 3. Pedidos por repartidor (JOIN)
-- =====================================================================
-- CUENTA LOS IDS DE LOS DOMICILIOS QUE SALEN EN LA TABLA DOMICILIO
SELECT personas.nombre, personas.apellido, COUNT(domicilios.id_domicilio) AS total_pedidos
FROM domicilios
-- SOLO CUENTA LOS IDS QUE SEAN LOS MISMO EN LA TABLA REPARTIDORES Y EN LA TABLA DOMICILIOS DEL REPARTIDOR
LEFT JOIN repartidores ON repartidores.id_persona = domicilios.id_repartidor
-- AHORA LO MISMO PERO CON PERSONAS Y EN TABLA REPARTIDORS
LEFT JOIN personas ON personas.id_persona = repartidores.id_persona
GROUP BY personas.nombre, personas.apellido;


-- =====================================================================
-- 4. Promedio de entrega por zona (AVG y JOIN)
--    Minutos que pasan entre hora_salida y hora_entrega, por zona
-- =====================================================================
-- CALCULA EL PROMEDIO EN MINUTOS DE LA DIFERENCIA DE TIEMPO ENTRE LA HORA DE SALIDA, Y LA HORA DE ENTREGA EN LA TABLA DOMICILIOS
SELECT zonas.nombre_zona, AVG(TIMESTAMPDIFF(MINUTE, domicilios.hora_salida, domicilios.hora_entrega)) AS promedio_minutos
FROM domicilios
-- LOS FILTRA DEPENDIENDO EN QUE SEA EL MISMO ID DE REPARTIDOR EN EL ID DE LA PERSONA OSEA QUE SEA UN REPARTIDOR QUE SI EXISTE
-- Y QUE EXISTA EN LA TABLA DOMICILIOS YA QUE CADA REPARTIDOR ESTA PUESTO EN UNA ZONA
LEFT JOIN repartidores ON repartidores.id_persona = domicilios.id_repartidor
-- FILTRA DEPENDIENDO EN QUE EL ID DE LA ZONA COINCIDA CON LA ZONA ASIGNADA A LOS REPARTIDORES
LEFT JOIN zonas ON zonas.id_zona = repartidores.id_zona
GROUP BY zonas.nombre_zona;


-- =====================================================================
-- 5. Clientes que gastaron más de un monto (HAVING)
-- =====================================================================
-- SUMAMOS EL TOTAL DE LA TABLA PEDIDOS PARA CADA PERSONA
SELECT personas.nombre, personas.apellido, SUM(pedidos.total) AS total_gastado
FROM pedidos
-- ACA ES DONDE SE ESPECIFICA QUE SOLO SE SUMEN LOS PEDIDOS DE LOS CLIENTES QUE TIENEN EL ID PERSONA EN LA TABLA CLIENTES Y EN LA TABLA DE PEDIDOS
LEFT JOIN clientes ON clientes.id_persona = pedidos.id_cliente
-- DEPENDIENDO DE QUE EL ID DE LA PERSONA SEA EL MISMO EN LA TABLA PERSONA Y EN LA TABLA CLIENTES
LEFT JOIN personas ON personas.id_persona = clientes.id_persona
GROUP BY personas.nombre, personas.apellido
-- SOLO LOS PEDIDOS QUE SUPEREN LOS 100K
HAVING SUM(pedidos.total) > 100000;


-- =====================================================================
-- 6. Búsqueda por coincidencia parcial de nombre de pizza (LIKE)
-- =====================================================================
-- MUESTRA UNA SOLA PIZZA DONDE EL NOMBRE SEA PARECIDO A LO QUE PONEMOS EN EL LIKE
-- EL LIKE NOS PERMITE FILTRAR ALGO QUE SEA PARECIDO PARCIALMETE A SU NOMBRE
SELECT pizzas.id_pizza, pizzas.nombre, pizzas.precio_base
FROM pizzas
WHERE pizzas.nombre LIKE '%quesos%';


-- =====================================================================
-- 7. Subconsulta: clientes frecuentes (más de 5 pedidos en un mismo mes)
-- =====================================================================
-- MUESTRA EL NOMBRE Y APELLIDO DE LAS PERSONAS QUE CUMPLAN CON LA SUBCONSULTA
SELECT personas.nombre, personas.apellido
FROM personas
WHERE personas.id_persona IN (
    -- CONSULTA SI EL ID DE LA PERSONA SE ENCUENTRA EN LA SUBCONSULTA
    SELECT clientes.id_persona
    FROM pedidos
    -- RELACIONAMOS CADA CLIENTE QUE TENGA SU ID EN PERSONA Y EN PEDIDOS
    LEFT JOIN clientes ON clientes.id_persona = pedidos.id_cliente
    -- ESTO NOS PERMITE AGRUPAR A LOS CLIENTES POR GRUPO LEYENDO SUS PEDIDOS DE CADA CLIENTE POR MES Y AÑO
    GROUP BY clientes.id_persona, YEAR(pedidos.fecha_hora), MONTH(pedidos.fecha_hora)
    -- SOLO ENTREGANDO LOS QUE SUPEREN MAS DE 5 PEDIDOS SEGUN SU ID DE PEDIDOS
    HAVING COUNT(pedidos.id_pedido) > 5
);