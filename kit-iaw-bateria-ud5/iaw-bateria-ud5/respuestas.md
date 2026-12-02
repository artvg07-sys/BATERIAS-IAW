# UD5 · Respuestas
1. Gunicorn carga app.py al iniciar cada worker y lo mantiene en memoria. PHP-FPM suele ejecutar el script por petición; la configuración y ciertas cachés requieren recarga.
2. try_files busca el fichero estático; si no existe, usa @app. Nginx sirve estilo.css y Gunicorn/Flask genera la portada.
3. X-Forwarded-For transmite la IP y X-Forwarded-Proto el esquema original. ProxyFix confía en un proxy; sin estas cabeceras la app vería el proxy y HTTP.
4. Flask firma las cookies, no las cifra. Sin la llave no se puede generar una firma válida; publicar la llave permite falsificarlas. Debe ser local y rotarse si se filtra.
5. FLASK_DEBUG=0 impide exponer trazas y depurador. Consultamos logs/gunicorn-errores.log o docker compose logs app.
