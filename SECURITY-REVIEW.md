# Informe de seguridad y funcionamiento

Revisión estática del proyecto. Los hallazgos de seguridad tienen confianza alta; los flujos no se pudieron validar en un servidor FiveM real.

## Vulnerabilidades

| # | Severidad | Archivo y líneas | Hallazgo | Impacto | Recomendación | Confianza |
|---|---|---|---|---|---|---|
| 1 | 🟡 MEDIUM | `server/main.lua:16-48` | `v-guncraft:server:processHit` confía en la distancia, el arma y `isHeadshot` enviados por el cliente. El control de frecuencia está solo en el cliente. | Un cliente puede falsificar impactos y acumular XP hasta el nivel máximo. | Validar en el servidor las entidades, arma, distancia y cooldown; corroborar el impacto con eventos confiables del juego y no aceptar distancia ni headshot del cliente. | 10/10 |
| 2 | 🟡 MEDIUM | `server/main.lua:52-56` | `v-guncraft:server:updateDurability` acepta el valor de durabilidad enviado por el cliente sin límites ni verificar disparos. | Un cliente puede restaurar la durabilidad y evitar el desgaste o los encasquillamientos. | Calcular el desgaste en el servidor o validar cada decremento contra disparos reales; limitar el valor a `[0,100]`. | 10/10 |
| 3 | 🟡 MEDIUM | `server/main.lua:65-80` | `v-guncraft:server:applyCleaning` no valida ni consume un kit de limpieza y el evento puede invocarse directamente. | Se puede restaurar durabilidad ilimitadamente, evitando el flujo previsto de mantenimiento. | Validar y consumir el kit en el servidor y comprobar que la solicitud corresponde a una limpieza válida antes de cambiar la durabilidad. | 10/10 |

## Defectos funcionales

| # | Severidad | Archivo y líneas | Hallazgo | Impacto | Recomendación |
|---|---|---|---|---|---|
| 1 | 🟠 HIGH | `server/main.lua:4-8` | `playerJoined` no es el evento estándar de conexión de jugador en FiveM y no se encontró una inicialización alternativa. | `PlayerWeaponStore[src]` puede no estar inicializado; los exports pueden fallar o devolver datos vacíos. | Inicializar el estado mediante el evento de conexión apropiado, por ejemplo `playerJoining`, y sincronizarlo. |
| 2 | 🟡 MEDIUM | `server/main.lua:1-12`, `server/main.lua:52-56` | Los datos se guardan solo en memoria; además, `updateDurability` ignora armas que aún no tienen entrada en el almacén. | La progresión y durabilidad se pierden al desconectar o reiniciar el recurso, y la durabilidad puede no guardarse antes del primer impacto. | Añadir persistencia e inicializar las armas cuando se accede a ellas. |
| 3 | 🟡 MEDIUM | `bridge/server.lua:60-62`, `client/main.lua:126-137` | El servidor emite `v-guncraft:client:useCleanKit`, pero no se encontró un handler cliente con ese nombre. | La limpieza iniciada mediante QBCore, ESX o el comando standalone puede no ejecutarse. | Implementar el handler o corregir el evento para usar el flujo de animación existente, manteniendo las validaciones del servidor. |
| 4 | 🟡 MEDIUM | `fxmanifest.lua:24-28` | El manifiesto declara el export cliente `CleanWeapon`, pero no se encontró su implementación. | Recursos externos que lo invoquen obtendrán un error de export inexistente. | Implementar el export o quitar la declaración y actualizar la API documentada. |
| 5 | ⚪ LOW | `server/main.lua:83-94` | `AddWeaponXP` no valida `targetSrc`, `weaponHash` ni `amount`. | Llamadas con tipos o valores inválidos pueden provocar errores, entradas no válidas o reducir XP. | Validar que el jugador exista, que el arma sea válida y que `amount` sea numérico y esté en un rango permitido. |

## Límites de la revisión

- No se ejecutó el proyecto en un servidor FiveM ni con instancias reales de QBCore, ESX u ox_inventory.
- No se incluyeron la base de datos, la configuración del inventario ni los recursos externos.
- El comportamiento de eventos, exports y animaciones requiere validación en la versión y configuración reales del servidor.
