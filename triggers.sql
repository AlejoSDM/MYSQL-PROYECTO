-- =====================================================================
-- 1. Al agregar una pizza a un pedido, se descuenta el stock
--    de cada ingrediente que usa esa pizza.
-- =====================================================================
DELIMITER $$
 
CREATE TRIGGER actualizar_stock_ingredientes
AFTER INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
  UPDATE ingredientes
  JOIN pizza_ingredientes ON pizza_ingredientes.id_ingrediente = ingredientes.id_ingrediente
  SET ingredientes.stock = ingredientes.stock - (pizza_ingredientes.cantidad_requerida * NEW.cantidad)
  WHERE pizza_ingredientes.id_pizza = NEW.id_pizza;
END$$
 
DELIMITER ;
 
-- Prueba: INSERT INTO detalle_pedido 
--  (id_pedido, id_pizza, cantidad, precio_unitario, subtotal)
--  VALUES (1, 1, 2, 25000, 50000);

-- SELECT * FROM ingredientes;
 
 
-- =====================================================================
-- 2. Cada vez que cambie el precio_base de una pizza, se guarda
--    el precio anterior y el nuevo en historial_precios.
-- =====================================================================
DELIMITER $$
 
CREATE TRIGGER auditar_precio_pizza
AFTER UPDATE ON pizzas
FOR EACH ROW
BEGIN
  IF OLD.precio_base <> NEW.precio_base THEN
    INSERT INTO historial_precios (id_pizza, precio_anterior, precio_nuevo, fecha_cambio)
    VALUES (NEW.id_pizza, OLD.precio_base, NEW.precio_base, NOW());
  END IF;
END$$
 
DELIMITER ;
 
-- Prueba: UPDATE pizzas SET precio_base = 30000 WHERE id_pizza = 1;
--         Después revisa: SELECT * FROM historial_precios;
 
 
-- =====================================================================
-- 3. Cuando un domicilio registra su hora_entrega, el repartidor
--    vuelve a quedar "Disponible" automáticamente.
-- =====================================================================
DELIMITER $$
 
CREATE TRIGGER liberar_repartidor
AFTER UPDATE ON domicilios
FOR EACH ROW
BEGIN
  IF NEW.hora_entrega IS NOT NULL AND OLD.hora_entrega IS NULL THEN
    UPDATE repartidores
    SET estado = 'Disponible'
    WHERE id_persona = NEW.id_repartidor;
  END IF;
END$$
 
DELIMITER ;
 
 PASAR HORA DE ENTREGA A NULA PARA PRUEBA:
 UPDATE domicilios
SET hora_entrega = NULL
WHERE id_domicilio = 1;
 PARA PROBAR PRIMERO PASARLOS A OCUPADOS:
 UPDATE repartidores SET estado = "ocupado" WHERE id_persona = 1;

-- Prueba: UPDATE domicilios SET hora_entrega = NOW() WHERE id_domicilio = 1;
--         Después revisa: SELECT * FROM repartidores;