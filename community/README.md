# Comunidad — base en desarrollo

Esta carpeta contiene una primera base separada de la librería publicada. No está incluida en `src/template`, `dist` ni en el cargador de Yin-UI.

- `backend/worker.mjs`: API Worker con `GET /health`, `GET /posts`, `POST /posts` y `DELETE /posts/:id` para administradores mediante secreto de entorno. El borrado responde 503 si no hay secreto configurado.
- `backend/schema.sql`: tabla e índice D1.
- `backend/test.mjs`: prueba Node con D1 simulado.
- `client.lua`: constructor de pestaña que requiere adaptadores de transporte, captura y aplicación de ajustes. Los ID de Roblox se asignan directamente; para enlaces GitHub el host debe ofrecer `resolveImage`.
- `test_client.py`: simulación de la interfaz con Lua 5.4 y objetos falsos; no sustituye pruebas en Roblox.
- `theme_adapter.lua`: captura y valida datos portables de temas; instala con nombres únicos y revierte la instalación si falla su aplicación. Requiere adaptadores del host Yin-UI y aún no está integrado.
- `test_theme_adapter.py`: pruebas aisladas de validación, colisiones y reversión.
- `github_images.lua`: resolutor y caché de imágenes PNG/JPEG/WebP de raw.githubusercontent.com para ejecutores compatibles.
- `test_github_images.py`: verifica caché, enlaces, formatos y recuperación de archivos dañados.

La identidad y el nombre del autor son datos enviados por el cliente y **no están verificados**. No confiar en ellos para permisos. Las publicaciones son datos; la interfaz no ejecuta código enviado por otros usuarios. La API debe incorporar límites de uso antes de abrirse y el secreto administrativo nunca debe ir en scripts de cliente ni en Git. Todavía no hay edición, autenticación de autor, botones de administración, integración de temas o ajustes reales, integración del resolutor de GitHub, ni presentación final adaptable. El Worker de pruebas existe con acceso público deshabilitado. No lo habilites hasta completar las funciones y probarlas en Evade.

## Contrato del adaptador de temas

El host suministra `getCurrentTheme`, `themeExists`, `installTheme`, `activateTheme` y `removeTheme`. La captura de la primera versión admite temas personalizados con paleta completa; rechaza recursos locales u otros que no puedan compartirse. Al instalar, asigna un nombre nuevo sin reemplazar otros temas. La configuración general y los toggles siguen pendientes.

D1 se comprobó con inserción, consulta y eliminación de una fila temporal. El Worker sigue sin acceso público; el prototipo y este adaptador todavía no están conectados a `CreateWindow` ni probados en Roblox.

## Imágenes de GitHub

El resolutor recibe un transporte HTTP del ejecutor y acepta imágenes mediante enlaces directos HTTPS en raw.githubusercontent.com. Verifica la firma del archivo, limita el resultado a 2 MiB y guarda la URL junto a la caché local para descartar colisiones. El límite se comprueba después de recibir la respuesta, ya que el transporte del ejecutor puede devolver el cuerpo completo. Si el ejecutor no dispone de lectura, escritura o getcustomasset, devuelve un error para que el cliente muestre una portada alternativa. Aún no se ha probado en un ejecutor real y los ID de Roblox deben comprobarse por separado.


La versión inicial del adaptador de temas solo acepta fondos que sean ID de Roblox. Los enlaces de GitHub se admiten como portadas mediante `github_images.lua`, pero todavía no como fondo del tema: la librería asigna el fondo directamente a ImageLabel y necesita convertir el enlace antes de poder usarlo. La integración y las pruebas de dispositivo siguen pendientes.


## Prueba integrada local

`test_integration.py` conecta el cliente, el adaptador de temas y el resolutor de imágenes con GUI y HTTP simulados: captura un tema, lo publica, muestra una portada GitHub simulada y lo aplica sin sobrescribir otro tema. Ejecutar junto con `node community/backend/test.mjs`, las pruebas individuales y la prueba en Roblox antes de activar el Worker. No prueba la red real ni reemplaza una prueba en el dispositivo.


## Puente preparado

`yinui_bridge.lua` une `client.lua`, `theme_adapter.lua` y `github_images.lua` mediante dependencias explícitas. En la simulación pasa el flujo de publicar, descargar portada y aplicar. El puente aún no se llama desde `CreateWindow`: queda conectar los registros privados de Yin-UI, persistencia de temas, transporte del ejecutor y la URL una vez que el servicio esté listo. Solo los temas están conectados; capturar y aplicar configuraciones devuelve explícitamente que está pendiente.


## Conexión preparada con el registro de Yin-UI

`yinui_theme_hooks.lua` adapta el registro de paletas y temas personalizados a la interfaz que espera `theme_adapter.lua`. Permite capturar paletas oficiales y temas personalizados, evita colisiones y revierte cambios de memoria si el guardado falla. La integración real debe entregar funciones concretas desde `CreateWindow`, incluida una función `persist` que confirme que el archivo se escribió. `test_yinui_hooks.py` valida los casos con objetos simulados. No está incorporado al cargador ni probado en Roblox.
