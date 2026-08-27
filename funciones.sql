
-- =====================================================================
-- 1. Total de un pedido = pizzas + envío + IVA (19%)
-- =====================================================================
DELIMITER $$
 -- SE CREA LA FUNCION ESPERANDO UN ID DE PEDIDOS
CREATE FUNCTION calcular_total_pedido(p_id_pedido INT)
RETURNS DOUBLE
DETERMINISTIC
READS SQL DATA
BEGIN
-- SE CREAN DOS VARIABLES PARA GUARDAR EL SUBTOTAL Y EL COSTO DEL ENVIO
  DECLARE v_subtotal DOUBLE DEFAULT 0;
  DECLARE v_envio DOUBLE DEFAULT 0;
 -- GUARDAMOS EL COSTO DEL DOMICILIO EN LA VARIABLE v_envio Y LA SUMA DEL SUBTOTAL DEL DETALLE DEL PEDIDO
 -- YA QUE SI TIENE VARIOS DETALLES DEL PEDIDO SE SUMEN PARA QUE DE UN TOTAL PARA QUE SE SUMEN CON EL DOMICILIO
  SELECT domicilios.costo_envio, SUM(detalle_pedido.subtotal)
  INTO v_envio, v_subtotal
  FROM detalle_pedido
  -- SOLO LOS DOMICILISO QUE TENGAN EL MISMO ID DEL PEDIDO Y EL MISMO ID DEL PEDIDO EN DETALLE DEL PEDIDO
  LEFT JOIN domicilios ON domicilios.id_pedido = detalle_pedido.id_pedido
  -- DONDE EL ID DEL DETALLE DEL PEDIDO SEA EL QUE NOSOTROS INGRESAMOS
  WHERE detalle_pedido.id_pedido = p_id_pedido
  GROUP BY domicilios.costo_envio;
 -- DEVUELVE LA SUMA DE LOS VAROLES + EL IVA DE ESA MISMA SUMA
  RETURN v_subtotal + v_envio + (v_subtotal + v_envio) * 0.19;
END$$
 
DELIMITER ;
 
-- Uso: SELECT calcular_total_pedido(1);
 
 
-- =====================================================================
-- 2. Ganancia neta de un día = ventas - costo de ingredientes
--    (solo pedidos con estado 'Entregado')
-- =====================================================================
DELIMITER $$
 -- ESPERA LA FECHA DEL PEDIDO
CREATE FUNCTION ganancia_neta_diaria(p_fecha DATE)
RETURNS DOUBLE
DETERMINISTIC
READS SQL DATA
BEGIN
-- CREA UNA VARIABLE PARA ALMANECAR EL VALOR DE LAS VENTAS INCIALIZA EN 0
  DECLARE v_ventas DOUBLE DEFAULT 0;
-- VALOR DE LOS COSTOS INICIALIZA EN 0
  DECLARE v_costos DOUBLE DEFAULT 0;
 
  SELECT SUM(pedidos.total) -- SUMA EL TOTAL DE LAS VENTAS REALIZADAS EN LA TABLA PEDIDOS
  INTO v_ventas
  FROM pedidos
  -- SOLO DONDE COINCIDA EL ID DEL ESTADO DEL PEDIDO SEA IGUAL EN PEDIDOS
  LEFT JOIN estados_pedido ON estados_pedido.id_estado_pedido = pedidos.id_estado_pedido
  WHERE DATE(pedidos.fecha_hora) = p_fecha -- DONDE LA FECHA QUE NOSOTROS PONGAMOS SEA IGUAL A LA QUE INGRESEMOS
  -- Y EL ESTADO DEL PEDIDO ESTE EN ETREGADO
    AND estados_pedido.nombre_estado = 'Entregado';
 
 -- SI EL VALOR DE LAS VENTAS ES NULA PORQUE ESE DIA NO HUBO VENTAS EL VALOR DE VENTAS PASA A SER 0
  IF v_ventas IS NULL THEN
    SET v_ventas = 0;
  END IF;
 
 -- ESTAMOS CALCULANDO MULTIPLIANDO LA CANTIDAD DE PIZZAS VENDIDAS * LOS INGREDIENTES REQUERIDOS PARA CADA PIZZA 
 -- * EL PRECIO UNITARIO DE CADA INGREDIENTE
  SELECT SUM(detalle_pedido.cantidad * pizza_ingredientes.cantidad_requerida * ingredientes.precio_unitario)
-- SE GUARDA EN VALOR COSTOS
  INTO v_costos
  FROM detalle_pedido
  -- ACA COMPARAMOS IDS PARA FILTRAR QUE SEA EL MISMO DE LA TABLA PEDIDOS, ESTADO_PEDIDO, PIZZA_INGREDIENTES, INGREDIENTES
  LEFT JOIN pedidos ON pedidos.id_pedido = detalle_pedido.id_pedido
  LEFT JOIN estados_pedido ON estados_pedido.id_estado_pedido = pedidos.id_estado_pedido
  LEFT JOIN pizza_ingredientes ON pizza_ingredientes.id_pizza = detalle_pedido.id_pizza
  LEFT JOIN ingredientes ON ingredientes.id_ingrediente = pizza_ingredientes.id_ingrediente
-- DONDE LA FECHA SEA LA QUE NOSOTROS INGRESEMOS
  WHERE DATE(pedidos.fecha_hora) = p_fecha
-- Y EL PEDIDO ESTE EN ENTREGADO
    AND estados_pedido.nombre_estado = 'Entregado';
 
 -- SI LOS COSTOS NO EXISTEN PONERLOS EN0
  IF v_costos IS NULL THEN
    SET v_costos = 0;
  END IF;
 
 -- SE RESTAN Y SUELTA EL RESULTADO
  RETURN v_ventas - v_costos;
END$$
 
DELIMITER ;
 
-- Uso: SELECT ganancia_neta_diaria('2026-01-05');