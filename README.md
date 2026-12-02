# Baterías IAW · UD4, UD5 y UD6 — soluciones y repaso

Tres laboratorios de 2.º ASIR, resueltos siguiendo los huecos originales. Los comprobadores, Compose y Dockerfiles se conservan. Se han revisado estáticamente las soluciones frente a los comprobadores, pero no se han ejecutado los contenedores desde GitHub. Los resultados indicados son esperados, no capturas ni resultados reales.

## Índice
- [UD4 — PHP y PHP-FPM](#ud4--php-y-php-fpm)
- [UD5 — Flask y Gunicorn](#ud5--flask-y-gunicorn)
- [UD6 — MariaDB, PDO y Git](#ud6--mariadb-pdo-y-git)
- [Repaso de examen](#repaso-de-examen)

## Cómo comprobar
Desde el repositorio actualizado, entra en cada kit por separado. Docker debe estar arrancado. Si Nginx del host ocupa algún puerto, comprueba los puertos antes de empezar. No ejecutes desde-cero en UD6 si necesitas conservar tus datos.

### UD4
```bash
cd kit-iaw-bateria-ud4/iaw-bateria-ud4
./bateria.sh arrancar
./bateria.sh comprobar
# ./bateria.sh comprobar 3  # solo bloque 3
./bateria.sh parar
```
URL: https://localhost:8447

### UD5
```bash
cd kit-iaw-bateria-ud5/iaw-bateria-ud5
./preparar-clave.sh
./bateria.sh arrancar
./bateria.sh comprobar
./bateria.sh parar
```
URL: https://localhost:8448. La clave local se genera con OpenSSL y no se sube a Git. El login de ejemplo del profesor es únicamente para este laboratorio.

### UD6
```bash
cd kit-iaw-bateria-ud6/iaw-bateria-ud6
./preparar-local.sh
./bateria.sh arrancar
./bateria.sh sql
./bateria.sh recargar
./preparar-git.sh
./bateria.sh comprobar
./bateria.sh parar
```
URL: https://localhost:8450. El script local genera una contraseña aleatoria y los archivos ignorados servidor/inventario.env y sql/bloque1.sql a partir de las plantillas. La configuración de Git del bloque 5 vive en un repositorio anidado local, no en el historial remoto exterior.

## UD4 — PHP y PHP-FPM
[Carpeta original](kit-iaw-bateria-ud4/iaw-bateria-ud4) · [Respuestas de defensa](kit-iaw-bateria-ud4/iaw-bateria-ud4/respuestas.md)

### Bloque 1: FastCGI
1.0–1.2 (ejemplos): nginx -t valida sintaxis; HTTP devuelve 301 a HTTPS; Nginx entrega estáticos.
1.3–1.4: en cafeteria.conf:
```nginx
location ~ \.php$ {
    try_files $uri =404;
    include fastcgi_params;
    fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    fastcgi_pass php:9000;
}
```
El patrón selecciona PHP, try_files evita enviar scripts inexistentes, fastcgi_params transmite los datos de petición, SCRIPT_FILENAME identifica el fichero y fastcgi_pass habla con PHP-FPM. Sin la regla puede descargarse el código.
Predicciones 1.a descarga; 1.b 404; 1.c 502; 1.d 504 (timeout).

### Bloque 2: carta.php
- 2.1: foreach ($platos as $p) recorre los seis platos y pinta un li por plato.
- 2.2: number_format($x, 2, ',', '.') . ' €' convierte 3.2 en 3,20 €.
- 2.3: array_sum(array_column($platos, 'precio')) suma 19,70 €.
- 2.4: array_filter($platos, fn($p) => $p['vegetariano']) conserva cuatro platos.
- Predicciones: 2.a true (== convierte tipos); 2.b 10 (suma); 2.c false (=== compara tipos); 2.d vacío (?? ofrece valor por defecto).

### Bloque 3: pedido.php
- 3.1: $_SERVER['REQUEST_METHOD'] se comprueba con in_array; si no es GET/POST, 405, Allow: GET, POST y exit.
- 3.2: filter_var con FILTER_VALIDATE_INT y min_range 1 / max_range 5. Devuelve false si no es válido.
- 3.3: foreach busca el nombre del plato y conserva el registro o null.
- 3.4: si hay errores, http_response_code(422); solo si no hay errores, $hecho=true.
- 3.5: e($nombre) y e($comentario) usan htmlspecialchars con ENT_QUOTES | ENT_HTML5 y UTF-8. Escapar al mostrar impide interpretar HTML introducido por el usuario.
- 3.6: dos tortillas a 2,80 € dan 5,60 €, respuesta 200.

### Bloque 4: zz-bateria.ini
4.1 memory_limit=128M (ejemplo). 4.2 expose_php=Off oculta X-Powered-By. 4.3 display_errors y display_startup_errors Off evitan mostrar trazas. 4.4 log_errors=On y error_log=/var/log/lab/php-errores.log conservan diagnóstico. 4.5 disable_functions=exec,shell_exec,system,passthru,proc_open,popen limita ejecución de comandos. 4.6 upload_max_filesize=2M, post_max_size=4M. 4.7 session.cookie_httponly=1 bloquea acceso JavaScript a la cookie.

### Bloque 5: pool
5.1 pm.max_requests=500 recicla procesos. 5.2 (512-112)/40=10: pm=dynamic, max_children=10, start_servers=3, min_spare_servers=2, max_spare_servers=4. 5.3 pm.status_path=/estado-fpm y location exacta con allow de redes privadas y deny all. 5.4 request_slowlog_timeout=3s y slowlog=/var/log/lab/php-lento.log. 5.5 location = /info.php { deny all; }. 5.6 location ^~ /inc/ { deny all; }; ^~ evita que la expresión regular PHP anule el bloqueo. require sigue funcionando localmente.

### Bloque 6: menu.php
6.1 header('Content-Type: application/json; charset=utf-8'). 6.2 json_encode(['platos'=>$platos], JSON_UNESCAPED_UNICODE) conserva tildes. 6.3 veg=1 filtra y array_values renumera para obtener una lista JSON. 6.4 métodos distintos de GET devuelven 405, Allow: GET y un error JSON.

## UD5 — Flask y Gunicorn
[Carpeta original](kit-iaw-bateria-ud5/iaw-bateria-ud5) · [Respuestas de defensa](kit-iaw-bateria-ud5/iaw-bateria-ud5/respuestas.md)

### Bloque 1: proxy
1.0–1.2 ejemplos: sintaxis, redirección y estáticos.
```nginx
location / { try_files $uri @app; }
location @app {
    proxy_pass http://app:8000;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```
1.3 reenvía a Gunicorn cuando no hay fichero; 1.4 transmite IP; 1.5 transmite esquema original. ProxyFix confía en un proxy.
Predicciones: 1.a 404; 1.b 502; 1.c 405; 1.d 502.

### Bloque 2: app.py
2.1 buscar_pista(id), si None abort(404). 2.2 methods=["GET","POST"] permite el formulario. 2.3 nombre obligatorio y hora entera 9–21. 2.4 se comprueba existencia, disponibilidad y coincidencia de pista/hora usando any(). 2.5 errores -> render_template(...),422; válido -> RESERVAS.append con pista, hora, nombre y comentario y muestra confirmación. Las listas no se comparten entre workers: para datos persistentes hace falta BD.

### Bloque 3: XSS
3.1 en reservar.html se elimina |safe del nombre. 3.2 en admin.html se elimina |safe del comentario. Jinja escapa por defecto en HTML. No usar safe con texto del usuario.

### Bloque 4: sesiones
4.1 ejemplo: check_password_hash valida credenciales y guarda usuario en session. 4.2 admin exige usuario autorizado, de lo contrario redirect(url_for("entrar")). 4.3 preparar-clave.sh crea SECRET_KEY local (openssl rand -hex 32). 4.4 app.secret_key=os.environ["SECRET_KEY"]. El entorno está fuera de Git; no publicar la clave.
Predicciones 4.a sí (cookie firmada, no cifrada); 4.b no (sin firma válida); 4.c no (rotar invalida sesiones); 4.d no (reiniciar workers).

### Bloque 5: producción
5.1 timeout=30 (ejemplo). 5.2 FLASK_DEBUG=0. 5.3 workers=2*4+1=9 (regla orientativa de clase); maestro + 9 workers. 5.4 errorlog="/var/log/lab/gunicorn-errores.log". Reiniciar Python tras editar.

### Bloque 6: API
6.1 jsonify(PISTAS) devuelve seis pistas. 6.2 request.args.get("libres")=="1" y comprensión de lista para las cuatro disponibles. 6.3 /api/pistas/<int:id> devuelve jsonify(p) o jsonify({"error":"No existe esa pista"}),404. HTML para personas, JSON para clientes API.

## UD6 — MariaDB, PDO y Git
[Carpeta original](kit-iaw-bateria-ud6/iaw-bateria-ud6) · [Respuestas de defensa](kit-iaw-bateria-ud6/iaw-bateria-ud6/respuestas.md)

### Bloque 1: SQL y permisos
1.0–1.1 ejemplos: ocho equipos e inv_lector con SELECT. 1.2 crear inv_web@% y dar solo SELECT, INSERT, UPDATE en inventario.*. 1.3 crear incidencias con id INT AUTO_INCREMENT PRIMARY KEY, equipo_id INT NOT NULL, descripcion VARCHAR(200) NOT NULL, fecha DATETIME DEFAULT CURRENT_TIMESTAMP. 1.4 DROP USER IF EXISTS 'root'@'%': root queda local. El SQL completo está en sql/bloque1.sql.example, y preparar-local.sh genera la versión privada.
Predicciones: 1.a 1142 (orden no autorizada); 1.b 1045 (autenticación); 1.c 1044 (base no autorizada); 1.d 2002 (conexión/host).

### Bloque 2: conexión
2.0 Nginx ya dirige PHP a FPM y API a Gunicorn. 2.1 servidor/inventario.env: DB_HOST, DB_NAME, DB_USER=inv_web, DB_PASS local. 2.2 web/inc/db.php lee leer_env y crea PDO con DSN mysql:host=...;dbname=...;charset=utf8mb4, usuario y contraseña externos. ERRMODE_EXCEPTION informa errores y FETCH_ASSOC da claves por nombre. 2.3 app.py usa pymysql.connect con os.environ para los cuatro datos y DictCursor. 2.4 no hay contraseñas escritas en web/app. PHP lee por petición; Python al arrancar.

### Bloque 3: inyección SQL
3.0 equipo.php ya usa consultas parametrizadas. 3.1 buscar.php:
```php
$st = $pdo->prepare('SELECT codigo, tipo, aula, estado FROM equipos WHERE aula = ? ORDER BY codigo');
$st->execute([$aula]);
$resultado = $st->fetchAll();
```
3.2 app.py:
```python
cur.execute("SELECT codigo, tipo, aula, estado FROM equipos WHERE aula = %s ORDER BY codigo", (aula,))
```
A12 devuelve cuatro equipos. Los datos no se concatenan como SQL. La coma crea la tupla de un elemento.
Predicciones 3.a no, htmlspecialchars no evita SQLi; 3.b sí, SELECT en inventario.* permite leer otras tablas si existe una inyección. Mínimo privilegio no reemplaza consultas parametrizadas.

### Bloque 4: copias
4.1 copia.sh carga . /srv/servidor/inventario.env, FECHA=$(date +%Y%m%d-%H%M%S), mysqldump --single-transaction --no-tablespaces con credenciales externas, escribe primero temporal y renombra tras éxito. 4.2 el comprobador restaura en inventario_prueba y cuenta ocho equipos; no se debe restaurar sobre producción para probar. 4.3 find /copias -type f -name 'inventario-*.sql' -mtime +7 -delete limpia antiguos. 4.4 sin contraseña escrita en el script.
Predicciones 4.a no (usuarios y permisos están en mysql); 4.b sí (los cambios posteriores al volcado se pierden al volver a ese punto).

### Bloque 5: Git
5.1 preparar-git.sh ejecuta git init en servidor/, configura identidad local, añade copia.sh y nginx/inventario.conf y crea commit.
5.2 servidor/.gitignore incluye inventario.env y *.key ANTES de git add; el .gitignore del kit también protege el SQL generado.
5.3 se añade un comentario de prueba a Nginx, se confirma con git commit y se revierte con git revert --no-edit HEAD. git revert crea un nuevo commit; git restore descarta/restaura cambios en archivos, no crea commit por sí mismo. Si se filtra una contraseña, rotarla: borrar el archivo en otro commit no elimina el historial.
El repositorio anidado y sus commits se crean localmente, porque GitHub no almacena la carpeta .git de otro repositorio.

### Bloque 6: incidencias
6.1 GET SELECT id,equipo_id,descripcion FROM incidencias ORDER BY id DESC y jsonify(fetchall()). 6.2 POST obtiene JSON, INSERT con %s, c.commit() y jsonify({"id":nuevo_id}),201. 6.3 descripción obligatoria de 1–200 caracteres, equipo_id entero y existente; si falla devuelve 422. 6.4 las comillas se conservan literalmente usando parámetros; no se interpretan como SQL.

## Repaso de examen
| Pregunta | Respuesta |
|---|---|
| FastCGI frente a proxy_pass | FastCGI conecta con PHP-FPM; proxy_pass reenvía HTTP a Gunicorn. |
| 301 / 302 | Redirección permanente / temporal. |
| 404 / 405 / 422 | Recurso inexistente / método no permitido / datos inválidos. |
| 500 / 502 / 504 | Error interno / backend no responde correctamente / tiempo de espera agotado. |
| XSS frente a SQLi | XSS ejecuta contenido en navegador; SQLi altera consultas. Escapar HTML y parametrizar SQL respectivamente. |
| GET frente a POST | Consultar / enviar datos para procesar. POST no cifra: HTTPS sí protege el transporte. |
| SECRET_KEY | Firma las cookies Flask, no las cifra. |
| PDO y DSN | Interfaz PHP a BD y cadena con datos de conexión. |
| commit SQL y commit Git | Persistir transacción de BD / guardar una revisión de archivos. |
| Mínimo privilegio | Dar solo los permisos imprescindibles. |
| Copia fiable | Probar restauración aislada, no solo existencia del fichero. |
| Por qué reiniciar Python | Gunicorn mantiene el código cargado en memoria. |

**Seguridad del kit:** contiene certificados, claves y credenciales de demostración originales (incluidas en los ZIP originales). No reutilizarlas en producción. No se han publicado nuevas claves de sesión ni contraseñas de aplicación. Los archivos .env de ejecución se generan localmente.