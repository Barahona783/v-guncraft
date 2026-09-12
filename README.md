# 🔫 v-guncraft | Sistema de Maestría, Bamboleo y Mantenimiento de Armas

![FiveM](https://img.shields.io/badge/Plataforma-FiveM-orange?style=for-the-badge)
![Lua](https://img.shields.io/badge/Lenguaje-CfxLua_5.4-blue?style=for-the-badge)
![Framework](https://img.shields.io/badge/Framework-Independiente_/_Standalone-green?style=for-the-badge)

**v-guncraft** es un sistema avanzado e independiente para servidores de FiveM que transforma por completo el comportamiento de las armas de fuego. Introduce un sistema de **progresión de maestría basado en la habilidad real del jugador**, físicas dinámicas de retroceso (*recoil*), inestabilidad al apuntar (*sway*), desgaste físico de durabilidad y mecánica de encasquillado por falta de mantenimiento.

---

## 🌟 Características Principales

- 📈 **Progresión por Maestría (Nivel 0 al 5):**
  - **Nivel 0 (Novato):** Retroceso elevado, sacudida de cámara pronunciada y bamboleo inestable al usar miras.
  - **Nivel 5 (Experto):** Control de disparo profesional, retroceso predecible y cero inestabilidad en la puntería.

- 🎯 **Sistema Anti-Farm Basado en Habilidad:**
  - La experiencia (**XP**) **NO** se obtiene por disparar al aire.
  - Se recompensa únicamente por: **Impactos Confirmados (Hits)**, **Disparos a la Cabeza (Headshots)** y **Disparos a Larga Distancia (Longshots)**.

- 🛠️ **Mantenimiento y Encasquillado:**
  - Cada disparo reduce la durabilidad del arma.
  - Al caer por debajo del umbral de mantenimiento, el arma tiene una probabilidad progresiva de **encasquillarse en combate**, requiriendo una recarga o el uso de un **Kit de Limpieza (`weapon_cleankit`)**.

- 🔌 **100% Standalone (Agnóstico):**
  - Funciona nativamente sin dependencias de frameworks externos.
  - Compatible desde el primer momento con **QBCore**, **ESX** y entornos completamente **Personalizados (Custom)** mediante su capa de abstracción (`bridge/`).

- ⚡ **API Completa para Desarrolladores (Exports):**
  - Integra fácilmente recompensas de XP en galerías de tiro, trabajos de caza o interfaces UI personalizadas.

---

## 📁 Estructura del Proyecto

```text
v-guncraft/
├── fxmanifest.lua        # Manifiesto del recurso Cfx
├── config.lua            # Balances, XP, tablas de nivel y configuraciones
├── bridge/
│   ├── client.lua        # Puente de notificaciones y animaciones de cliente
│   └── server.lua        # Registro de ítems usables y eventos de servidor
├── client/
│   └── main.lua          # Lógica física (Retroceso, Sway, Encasquillado y Daño)
└── server/
    └── main.lua          # Almacenamiento de datos, sincronización y API Exports

📊 Tabla de Equilibrio y Estadísticas por Nivel
Nivel Experiencia Requerida Multiplicador de Retroceso Multiplicador de Bamboleo Probabilidad de Encasquillado
Nivel 0 0 XP 1.8x (Muy Alto) 2.0x (Muy Alto) 8.0% Base
Nivel 1 100 XP 1.4x 1.5x 5.0% Base
Nivel 2 250 XP 1.1x 1.1x 3.0% Base
Nivel 3 500 XP 0.8x 0.7x 1.5% Base
Nivel 4 850 XP 0.5x 0.3x 0.5% Base
Nivel 5 1300 XP 0.2x (Mínimo)

🛠️ Instalación
 1.Descarga o clona el repositorio en la carpeta resources de tu servidor FXServer:
 cd resources
git clone [https://github.com/tu-usuario/v-guncraft.git](https://github.com/tu-usuario/v-guncraft.git)

2.Asegúrate de incluir el ítem en tu inventario (ejemplo para ox_inventory o qb-inventory):
['weapon_cleankit'] = { name = 'weapon_cleankit', label = 'Kit de Limpieza de Armas', weight = 500, type = 'item' }

3.Agrega la línea de inicio a tu archivo server.cfg:
ensure v-guncraft

💻 API y Exportaciones para Desarrolladores

🟢 Cliente (Client Exports)
-- Obtener nivel, experiencia y durabilidad del arma equipada
local stats = exports['v-guncraft']:GetWeaponStats(GetHashKey("WEAPON_PISTOL"))

print("Nivel:", stats.level)
print("XP:", stats.xp)
print("Durabilidad:", stats.durability)

🔵 Servidor (Server Exports)
-- Otorgar XP a un jugador (Ejemplo: Recompensa en galería de tiro)
exports['v-guncraft']:AddWeaponXP(targetSource, "WEAPON_PISTOL", 50)

-- Consultar estadísticas de un jugador desde otro script
local stats = exports['v-guncraft']:GetWeaponStats(targetSource, "WEAPON_PISTOL")

⚙️ Configuración Destacada (config.lua)
Config.XPRewards = {
    HitBody = 15,            -- XP por impacto en cuerpo
    HitHeadshot = 35,        -- Bonus por tiro a la cabeza
    LongShotDistance = 30.0, -- Distancia mínima para considerarse tiro lejano
    LongShotBonus = 10       -- XP adicional por tiro lejano
}

Config.DurabilityLossPerShot = 0.15 -- Pérdida de durabilidad por cada bala
Config.JamThreshold = 30.0          -- Umbral donde el arma empieza a encasquillarse

<div align="center">
<sub>Desarrollado con ❤️ para la comunidad de FiveM / Cfx.re</sub>
</div>