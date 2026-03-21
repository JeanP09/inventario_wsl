# Cómo medir si realmente mejoró el rendimiento

Esta guía te permite comparar **antes vs después** con números.

## 1) Medir tiempos HTTP de vistas y datatables

Usa el script:

```bash
./scripts/benchmark_datatables.sh "http://localhost/inventario_wsl" 30
```

Si la app requiere sesión, exporta cookies desde el navegador (o con curl) y pásalas como 3er parámetro:

```bash
./scripts/benchmark_datatables.sh "http://localhost/inventario_wsl" 30 "/ruta/cookies.txt"
```

También puedes definir carpeta de salida como 4to parámetro:

```bash
./scripts/benchmark_datatables.sh "http://localhost/inventario_wsl" 30 "" "reports"
```

### ¿Dónde veo los resultados?

El script muestra resultados en pantalla y además guarda 2 archivos:
- `reports/benchmark_YYYYMMDD_HHMMSS.txt`
- `reports/benchmark_YYYYMMDD_HHMMSS.csv`

Ahí verás por endpoint:
- **avg**: promedio global.
- **p95**: latencia de cola (muy importante para “sensación de lentitud”).
- **min/max**: mejor y peor caso.

## 2) Medir consultas SQL con EXPLAIN ANALYZE

Ejecuta en MySQL/MariaDB (ajusta base de datos):

```sql
USE inventario_wsl;

EXPLAIN ANALYZE
SELECT *
FROM productos
ORDER BY id;

EXPLAIN ANALYZE
SELECT *
FROM ventas
WHERE fecha BETWEEN '2025-03-01' AND '2025-03-31'
ORDER BY id DESC;
```

### ¿Dónde veo estos resultados?

- Si estás en consola MySQL: se imprimen directamente en la terminal.
- Si estás en phpMyAdmin: aparecen en el panel de resultados de la consulta.

Qué mirar:
- Si usa `index`/`range` y **no full table scan** cuando no corresponde.
- Menor “actual time” y menor número de filas examinadas.

## 3) Validar índices aplicados

Ejecuta el script de índices (una sola vez por entorno):

```bash
mysql -u root inventario_wsl < database/optimizacion_indices.sql
```

Verifica:

```sql
SHOW INDEX FROM productos;
SHOW INDEX FROM ventas;
SHOW INDEX FROM clientes;
```

## 4) Activar slow query log (opcional pero recomendado)

```sql
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 0.2;
SET GLOBAL log_queries_not_using_indexes = 'ON';
```

Después de unas pruebas de uso real, revisa el log de queries lentas y optimiza esas consultas primero.

## 5) Regla práctica para confirmar mejora real

Compara el mismo benchmark en igualdad de condiciones:
- misma data,
- mismo servidor,
- misma hora/carga,
- mismas iteraciones.

Considera que hubo mejora si:
- p95 baja al menos ~20-30%,
- y las consultas pesadas dejan de hacer escaneo completo.
