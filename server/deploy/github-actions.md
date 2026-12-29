# Actualizar ZydroSync con GitHub Actions

El flujo **Publicar ZydroSync** se ejecuta manualmente desde la rama principal. Antes de publicar ejecuta las pruebas del servidor y comprueba que la revisión siga siendo la última de la rama. El entorno `production` debe protegerse en GitHub: restringe las ramas y configura revisores donde el plan lo permita. Crear el entorno por sí solo no activa una aprobación. Restringe quién puede modificar los workflows y ejecutarlos.

## Preparación

1. Verifica desde una consola de confianza el servidor que aloja Sync y su clave pública `ssh-ed25519`. En el entorno `production` de este repositorio configura las variables `LIGHTSAIL_HOST` (solo hostname o IP, sin usuario) y `LIGHTSAIL_HOST_KEY` (la línea de clave pública del servidor). No confíes en la salida de `ssh-keyscan` sin contrastarla.
2. Configura el secreto de entorno `LIGHTSAIL_SSH_KEY` con una clave privada sin contraseña y autorizada para el usuario de despliegue. Mantén la clave fuera del repositorio y de los logs. Considera una clave independiente para Sync y limita su alcance.
3. El mecanismo actual ejecuta Docker mediante `sudo`: esto equivale a privilegios de administrador sobre la máquina compartida. Una clave SSH separada no aísla los servicios. Antes de habilitarla, implanta y revisa un mecanismo de activación limitado o acepta expresamente ese alcance. Restringe el acceso al entorno de GitHub.
4. Comprueba los avisos públicos de las versiones reales de .NET, la imagen y el servidor y actualiza las afectadas. Verifica que las copias del volumen y los datos de configuración se pueden recuperar y comprueba compatibilidad de datos y migraciones con la versión anterior.
5. En Actions, ejecuta **Publicar ZydroSync** en la rama principal y revisa la ejecución y el endpoint HTTPS. No canceles mientras se intercambian contenedores.

El flujo solo actualiza una instalación existente. Exige contenedor, volumen, red, proxy conectado, temporizador de copias activo y salud previa. No configura Caddy ni instala el temporizador. Publica el binario compilado para Linux, conserva el volumen existente y devuelve el contenedor anterior si la nueva versión no arranca o no pasa la comprobación interna. Esta recuperación del contenedor no revierte cambios de esquema o datos; las copias y su restauración siguen siendo necesarias. Si la comprobación HTTPS posterior falla, hay que investigar y ejecutar el rollback operativo si procede.

El runner recibe la clave SSH de despliegue durante el trabajo y la guarda temporalmente con permisos restringidos; no recibe la configuración privada ni los datos del servicio. El flujo no configura la infraestructura, la cuenta SSH ni las reglas de protección. El puerto administrativo sigue vinculado al loopback del servidor.
