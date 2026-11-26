-- Práctica final de Bases de Datos · 1.º ASIR · Digitech FP Madrid
-- Hugo González García · https://hugogonzalezgarcia.es
-- 10 triggers MySQL para la gestión de pedidos de una tienda

DELIMITER $

-- 1. Registrar cada cliente nuevo
CREATE TRIGGER insertar_cliente AFTER INSERT ON clientes FOR EACH ROW
BEGIN
  INSERT INTO auditoria_general (tabla_afectada, operacion, descripcion)
  VALUES ('clientes', 'insert', CONCAT('Se ha insertado el cliente: ', NEW.nombre));
END $

-- 2. Copiar el precio del producto al detalle del pedido
CREATE TRIGGER precio_producto BEFORE INSERT ON detalle_pedidos FOR EACH ROW
BEGIN
  SET NEW.precio_unitario = (SELECT precio FROM productos WHERE id_producto = NEW.id_producto);
END $

-- 3. Calcular el subtotal
CREATE TRIGGER subtotal BEFORE INSERT ON detalle_pedidos FOR EACH ROW
BEGIN
  SET NEW.subtotal = NEW.cantidad * NEW.precio_unitario;
END $

-- 4. Sumar la línea al total del pedido
CREATE TRIGGER actualizar_pedido AFTER INSERT ON detalle_pedidos FOR EACH ROW
BEGIN
  UPDATE pedidos SET total = total + NEW.subtotal WHERE id_pedido = NEW.id_pedido;
END $

-- 5. Descontar el stock vendido
CREATE TRIGGER actualizar_stock AFTER INSERT ON detalle_pedidos FOR EACH ROW
BEGIN
  UPDATE productos SET stock = stock - NEW.cantidad WHERE id_producto = NEW.id_producto;
END $

-- 6. Bloquear pedidos sin stock suficiente
CREATE TRIGGER comprobar_stock BEFORE INSERT ON detalle_pedidos FOR EACH ROW
BEGIN
  DECLARE stock_actual INT;
  SELECT stock INTO stock_actual FROM productos WHERE id_producto = NEW.id_producto;
  IF stock_actual < NEW.cantidad THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para realizar pedido';
  END IF;
END $

-- 7. Avisar cuando el stock baja del mínimo
CREATE TRIGGER aviso_stock_minimo AFTER UPDATE ON productos FOR EACH ROW
BEGIN
  IF NEW.stock < NEW.stock_minimo THEN
    INSERT INTO aviso_stock (id_producto, mensaje)
    VALUES (NEW.id_producto, CONCAT('El producto ', NEW.nombre, ' tiene stock bajo: ', NEW.stock));
  END IF;
END $

-- 8. Guardar el historial de precios
CREATE TRIGGER cambio_precio AFTER UPDATE ON productos FOR EACH ROW
BEGIN
  IF OLD.precio <> NEW.precio THEN
    INSERT INTO auditoria_precios (id_producto, precio_anterior, precio_nuevo, fecha_cambio)
    VALUES (NEW.id_producto, OLD.precio, NEW.precio, NOW());
  END IF;
END $

-- 9. Recalcular el total al borrar una línea
CREATE TRIGGER recalcular_pedido AFTER DELETE ON detalle_pedidos FOR EACH ROW
BEGIN
  UPDATE pedidos
     SET total = (SELECT IFNULL(SUM(subtotal), 0) FROM detalle_pedidos WHERE id_pedido = OLD.id_pedido)
   WHERE id_pedido = OLD.id_pedido;
END $

-- 10. Devolver el stock al borrar una línea
CREATE TRIGGER devolver_stock AFTER DELETE ON detalle_pedidos FOR EACH ROW
BEGIN
  UPDATE productos SET stock = stock + OLD.cantidad WHERE id_producto = OLD.id_producto;
END $

DELIMITER ;
