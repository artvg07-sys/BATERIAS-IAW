# UD6 · Respuestas
1. Root tiene privilegios administrativos y la aplicación solo necesita leer, insertar y actualizar. inv_web@% permite conectar desde otros contenedores; localhost solo permite conexiones locales.
2. La contraseña está en servidor/inventario.env, fuera de la raíz web y de Git. PHP lee el fichero en cada petición y Python lee el entorno al arrancar.
3. En el ejemplo del laboratorio, la comilla cierra el literal, UNION SELECT intenta añadir filas de otra tabla y el comentario anula lo que queda. Una consulta parametrizada trata toda la entrada como dato, no como estructura SQL.
4. Se restaura en una base de prueba y se verifica su contenido. Un volcado de inventario no contiene los usuarios ni permisos del sistema MariaDB.
5. Borrar un fichero en otro commit no lo quita del historial. Se debe rotar la clave, retirarla del índice y, si procede, limpiar el historial coordinadamente. git restore recupera archivos; git revert crea un commit que invierte otro.
