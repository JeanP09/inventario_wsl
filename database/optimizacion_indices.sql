-- Índices recomendados para mejorar el rendimiento en listados y filtros frecuentes.
-- Ejecutar una sola vez en MySQL/MariaDB sobre la base de datos inventario_wsl.

ALTER TABLE productos
  ADD INDEX idx_productos_categoria (id_categoria),
  ADD INDEX idx_productos_stock (stock),
  ADD INDEX idx_productos_fecha (fecha),
  ADD INDEX idx_productos_codigo_32 (codigo(32));

ALTER TABLE ventas
  ADD INDEX idx_ventas_fecha (fecha),
  ADD INDEX idx_ventas_vendedor (id_vendedor),
  ADD INDEX idx_ventas_codigo (codigo);

ALTER TABLE clientes
  ADD INDEX idx_clientes_documento (documento),
  ADD INDEX idx_clientes_ultima_compra (ultima_compra);
