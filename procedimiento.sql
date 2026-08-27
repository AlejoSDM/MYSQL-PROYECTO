-- =====================================================================
-- Registrar entrega: guarda la hora y pasa el pedido a 'Entregado'
-- =====================================================================

-- ACTUALIZAR ANTES PARA PROBAR: UPDATE pedidos SET id_estado_pedido = 1;


DELIMITER $$
 -- SE ESPERA UN ID_DOMICILIO DE LA TABLA PEDIDOS
CREATE PROCEDURE registrar_entrega(IN p_id_domicilio INT)
BEGIN
-- SE CREAN VARIABLES PARA ALMACENAR LOS VALORES DEL ID DEL PEDIDO
-- EL VALOR DE LA HORA DE ENTREGA
-- EL VALOR DEL ID DEL ESTADO
  DECLARE v_id_pedido INT;
  DECLARE v_hora_entrega DATETIME;
  DECLARE v_id_estado INT;
 
 -- SE ALMACENAN LOS VALORES
  SELECT domicilios.id_pedido, domicilios.hora_entrega, estados_pedido.id_estado_pedido
  INTO v_id_pedido, v_hora_entrega, v_id_estado
  FROM domicilios
  
  -- DONDE EL ESTADO DEL PEDIDO ESTE EN ENTREGADO
  LEFT JOIN estados_pedido ON estados_pedido.nombre_estado = 'Entregado'
 -- DONDE EL ID DOMICILIO SE IGUAL AL QUE LE MANDAMOS
  WHERE domicilios.id_domicilio = p_id_domicilio;
 
 -- SI ESTA REGISTRADA UNA HORA DE ENTREGA
  IF v_hora_entrega IS NOT NULL THEN
  -- SE ACTUALIZA LA TABLA PEDIDOS DONDE EL ESTADO DEL PEDIDO VA A PASAR A SER ENTREGADO
  -- PORQUE ES LO QUE SE GUARDA EN LA VARIABLE EN EL LEFT JOIN
    UPDATE pedidos
    SET id_estado_pedido = v_id_estado
    -- DONDE EL ID DEL PEDIDO VA A SER EL QUE TENEMOS GUARDADO EN ESTE CASO EL EL ID DEL PEDIDO EN LA TABLA DOMICLIOS
    WHERE id_pedido = v_id_pedido;
  END IF;
END$$
 
DELIMITER ;
 
-- Uso: CALL registrar_entrega(1);