# UD4 · Respuestas
1. Sin el location de PHP, Nginx puede entregar el código fuente como un fichero estático, exponiendo lógica y posibles credenciales.
2. try_files verifica la existencia del script antes de enviarlo por FastCGI; sin él, PHP-FPM puede responder File not found.
3. e() aplica htmlspecialchars al imprimir. Los datos se conservan y los caracteres especiales dejan de interpretarse como HTML.
4. display_errors Off evita exponer rutas y detalles internos; log_errors On permite al administrador diagnosticar mediante los logs.
5. (512-112)/40 = 10 workers. Pocos workers generan colas; demasiados pueden agotar la memoria.
