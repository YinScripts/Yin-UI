# Comunidad — base en desarrollo

Esta carpeta contiene una primera base separada de la librería publicada. No está incluida en `src/template`, `dist` ni en el cargador de Yin-UI.

- `backend/worker.mjs`: API Worker con `GET /health`, `GET /posts`, `POST /posts` y `DELETE /posts/:id` para administradores mediante secreto de entorno. El borrado responde 503 si no hay secreto configurado.
- `backend/schema.sql`: tabla e índice D1.
- `backend/test.mjs`: prueba Node con D1 simulado.
- `client.lua`: constructor de pestaña que requiere adaptadores de transporte, captura y aplicación de ajustes. Los ID de Roblox se asignan directamente; para enlaces GitHub el host debe ofrecer `resolveImage`.
- `test_client.py`: simulación de la interfaz con Lua 5.4 y objetos falsos; no sustituye pruebas en Roblox.

La identidad y el nombre del autor son datos enviados por el cliente y **no están verificados**. No confiar en ellos para permisos. Las publicaciones son datos; la interfaz no ejecuta código enviado por otros usuarios. La API debe incorporar límites de uso antes de abrirse y el secreto administrativo nunca debe ir en scripts de cliente ni en Git. Todavía no hay edición, autenticación de autor, botones de administración, integración de temas o ajustes reales, resolución GitHub, ni presentación final adaptable. El Worker de pruebas existe con acceso público deshabilitado. No lo habilites hasta completar las funciones y probarlas en Evade.
