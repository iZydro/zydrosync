# ZydroSync — instrucciones para agentes

## Contexto
Servicio independiente de sincronización de entrenamientos de Apple Health. `contract/openapi.yaml` es la fuente de verdad para iOS, API e importadores. Consultar el contexto transversal del workspace si está disponible; no copiar documentación privada a este repositorio público.

## Mapa
- `ios/`: SwiftUI, XcodeGen, iOS 17+, Swift 6. `Packages/ZydroCore/` separa Domain, HealthReading, SyncCore y Transport. Solo HealthReading importa HealthKit.
- `server/src/ZydroSync.Api/`: .NET 10, EF Core, SQLite. `Program.cs` configura políticas; `Workouts/WorkoutIngest.cs` y `WorkoutRead.cs` implementan ingesta y lectura; `Auth/` y `Login/` gestionan identidad y permisos.
- `server/tests/`, `tools/`: pruebas del servidor, contrato y herramientas de desarrollo.

## Invariantes
Preservar UUID de HealthKit por usuario, idempotencia, actualización con cursor creciente, paginación y límites de cuerpo/descompresión. No confundir duración activa con tiempo transcurrido; conservar UTC, zona horaria, unidades y arrays paralelos del contrato. No ampliar permisos de HealthKit ni escribir en Salud sin decisión explícita. Mantener cola persistente y semántica de reintentos.

Aislar datos por usuario. Solo device puede ingerir; integration/web y OIDC con audiencia y scope correctos permiten lectura según contrato. Mantener PKCE, state, secretos exclusivamente en backend y tokens de dispositivo en Keychain. No asumir que revocar acceso OIDC revoca tokens propios. No registrar datos sanitarios, rutas reales, secretos ni tokens. Usar fixtures sintéticos y directorios temporales.

## Validación
- `cd server && dotnet test` (SDK .NET 10).
- `cd ios/Packages/ZydroCore && swift test` en entorno compatible; validar HealthKit y firma en dispositivo Apple cuando proceda.
- `tools/contract_test.py` contra API local desechable con token de prueba; `tools/zydrologin_integration.py` para integración local autorizada.
- No ejecutar despliegues, túneles ni CLI contra producción sin autorización. Comprobar avisos públicos de seguridad de las versiones instaladas antes de exponer servicios.

## Cambios de contrato
Coordinar cambios compatibles con consumidores y actualizar esquema, implementación y pruebas conjuntamente. Verificar que los cursores no retroceden tras borrados y restauraciones. Informar de pruebas no ejecutadas; no afirmar soporte de background o importación sin verificar implementación.
