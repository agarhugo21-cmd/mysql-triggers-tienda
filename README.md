# Triggers en MySQL para una tienda

Práctica final de **Bases de Datos** de 1.º de ASIR (Digitech FP Madrid).

Diez triggers que mantienen **solos** la coherencia de los pedidos de una tienda online: nadie tiene que acordarse de recalcular totales ni de tocar el stock a mano.

## Qué hace cada trigger

| # | Trigger | Cuándo salta | Qué hace |
|---|---------|--------------|----------|
| 1 | `insertar_cliente` | después de insertar un cliente | Lo anota en `auditoria_general` |
| 2 | `precio_producto` | antes de insertar una línea de pedido | Copia el precio actual del producto |
| 3 | `subtotal` | antes de insertar una línea | Calcula cantidad × precio |
| 4 | `actualizar_pedido` | después de insertar una línea | Suma la línea al total del pedido |
| 5 | `actualizar_stock` | después de insertar una línea | Descuenta las unidades vendidas |
| 6 | `comprobar_stock` | antes de insertar una línea | Bloquea la venta con `SIGNAL` si no hay stock |
| 7 | `aviso_stock_minimo` | después de actualizar un producto | Registra un aviso si baja del mínimo |
| 8 | `cambio_precio` | después de actualizar un producto | Guarda el historial de precios |
| 9 | `recalcular_pedido` | después de borrar una línea | Recalcula el total del pedido |
| 10 | `devolver_stock` | después de borrar una línea | Devuelve las unidades al stock |

Usa tres tablas de registro: `auditoria_general`, `aviso_stock` y `auditoria_precios`.

## Código

Todo está en [`triggers.sql`](triggers.sql).

---

Hugo González García · [hugogonzalezgarcia.es](https://hugogonzalezgarcia.es)
