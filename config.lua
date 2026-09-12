Config = {}

-- Configuración de Experiencia y Niveles
Config.MaxLevel = 5
Config.XPPerLevel = {
    [1] = 100,  -- XP necesaria para Nivel 1
    [2] = 250,  -- XP necesaria para Nivel 2
    [3] = 500,  -- XP necesaria para Nivel 3
    [4] = 850,  -- XP necesaria para Nivel 4
    [5] = 1300  -- XP necesaria para Nivel 5 (Máximo)
}

-- Recompensas de XP por Habilidad (Evita spam al aire)
Config.XPRewards = {
    HitBody = 15,          -- Impacto exitoso en el cuerpo de un NPC/Jugador
    HitHeadshot = 35,      -- Impacto/Bono directo en la cabeza
    LongShotDistance = 30.0, -- Distancia en metros para considerar disparo lejano
    LongShotBonus = 10,    -- XP extra por tiro lejano
    CooldownBetweenHits = 500 -- Milisegundos mínimos entre otorgación de XP al mismo objetivo
}

-- Factores de Manejo según Nivel (0 = Novato, 5 = Experto)
-- RecoilMultiplier: Multiplicador de empuje de cámara (Menor es mejor)
-- SwayMultiplier: Inestabilidad al apuntar (Menor es mejor)
-- JamChance: Probabilidad de encasquillado por disparo en % cuando la durabilidad es baja
Config.LevelStats = {
    [0] = { RecoilMultiplier = 1.8, SwayMultiplier = 2.0, JamChance = 8.0 },
    [1] = { RecoilMultiplier = 1.4, SwayMultiplier = 1.5, JamChance = 5.0 },
    [2] = { RecoilMultiplier = 1.1, SwayMultiplier = 1.1, JamChance = 3.0 },
    [3] = { RecoilMultiplier = 0.8, SwayMultiplier = 0.7, JamChance = 1.5 },
    [4] = { RecoilMultiplier = 0.5, SwayMultiplier = 0.3, JamChance = 0.5 },
    [5] = { RecoilMultiplier = 0.2, SwayMultiplier = 0.0, JamChance = 0.0 }
}

-- Sistema de Mantenimiento y Encasquillado
Config.DurabilityLossPerShot = 0.15 -- Porcentaje de durabilidad perdido por disparo
Config.JamThreshold = 30.0          -- A partir de qué % de durabilidad el arma empieza a fallar

-- Ítems Consumibles / Compatibilidad de Inventario
Config.CleaningItem = 'weapon_cleankit' -- Nombre del ítem de mantenimiento
Config.CleaningAmount = 50.0             -- Durabilidad restaurada por uso del kit

-- Nombres de animación/bone para detección de disparos a la cabeza
Config.HeadBoneIndex = 31086
