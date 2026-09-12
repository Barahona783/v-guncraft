local WeaponData = {}
local LastHitTime = 0

-- Inicialización y Sincronización de Datos del Cliente
RegisterNetEvent('v-guncraft:client:syncData', function(data)
    WeaponData = data or {}
end)

RegisterNetEvent('v-guncraft:client:notify', function(msg, type)
    BridgeClient.Notify(msg, type)
end)

-- Obtener nivel actual según la XP
local function GetLevelFromXP(xp)
    local currentLevel = 0
    for level, reqXP in ipairs(Config.XPPerLevel) do
        if xp >= reqXP then
            currentLevel = level
        else
            break
        end
    end
    return currentLevel
end

-- Bucle Principal de Manejo Físico de Armas (Recoil, Sway, Encasquillado)
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()

        if IsPedArmed(ped, 4) then
            sleep = 0
            local _, currentWeapon = GetCurrentPedWeapon(ped, true)

            if currentWeapon ~= `WEAPON_UNARMED` then
                local wName = tostring(currentWeapon)
                local stats = WeaponData[wName] or { xp = 0, durability = 100.0 }
                local level = GetLevelFromXP(stats.xp)
                local levelConfig = Config.LevelStats[level] or Config.LevelStats[0]

                -- Aplicar Bamboleo (Sway) al apuntar
                if IsPlayerFreeAiming(PlayerId()) then
                    SetAimCooldown(0)
                    if levelConfig.SwayMultiplier > 0.0 then
                        local time = GetGameTimer() * 0.005
                        local offX = math.sin(time) * (0.05 * levelConfig.SwayMultiplier)
                        local offY = math.cos(time) * (0.05 * levelConfig.SwayMultiplier)
                        SetGameplayCamRelativePitch(GetGameplayCamRelativePitch() + offY, 0.1)
                        SetGameplayCamRelativeHeading(GetGameplayCamRelativeHeading() + offX, 0.1)
                    end
                end

                -- Detección de Disparo para Retroceso (Recoil), Desgaste y Encasquillado
                if IsPedShooting(ped) then
                    -- 1. Reducir Durabilidad
                    stats.durability = math.max(0.0, stats.durability - Config.DurabilityLossPerShot)
                    TriggerServerEvent('v-guncraft:server:updateDurability', wName, stats.durability)

                    -- 2. Sistema de Encasquillado por Mantenimiento
                    if stats.durability <= Config.JamThreshold then
                        local jamChance = levelConfig.JamChance + ((Config.JamThreshold - stats.durability) * 0.5)
                        if math.random(1, 100) <= jamChance then
                            MakePendingReload(ped)
                            BridgeClient.Notify("¡El arma se ha encasquillado! Limpiala o recarga.", "error")
                        end
                    end

                    -- 3. Retroceso Dinámico (Recoil)
                    local pitch = GetGameplayCamRelativePitch()
                    local recoilStrength = (math.random(10, 20) / 10.0) * levelConfig.RecoilMultiplier
                    SetGameplayCamRelativePitch(pitch + recoilStrength, 1.2)
                end
            end
        end

        Wait(sleep)
    end
end)

-- Detección de Habilidad en Disparos (Hit & Headshots)
AddEventHandler('gameEventTriggered', function(name, args)
    if name == "CEventNetworkEntityDamage" then
        local victim = args[1]
        local attacker = args[2]
        local isFatal = args[6]
        local weaponHash = args[7]
        local localPed = PlayerPedId()

        if attacker == localPed and victim ~= localPed and ExistsInEntity(victim) then
            local now = GetGameTimer()
            if now - LastHitTime >= Config.XPRewards.CooldownBetweenHits then
                LastHitTime = now
                
                local isPed = IsEntityAPed(victim)
                if isPed then
                    local pPos = GetEntityCoords(localPed)
                    local vPos = GetEntityCoords(victim)
                    local dist = #(pPos - vPos)

                    local _, lastBone = GetPedLastDamageBone(victim)
                    local isHeadshot = (lastBone == Config.HeadBoneIndex)

                    TriggerServerEvent('v-guncraft:server:processHit', tostring(weaponHash), dist, isHeadshot)
                end
            end
        end
    end
end)

function ExistsInEntity(entity)
    return DoesEntityExist(entity) and (IsEntityAPed(entity) or IsEntityAVehicle(entity))
end

-- Exportación Local Cliente
exports('GetWeaponStats', function(weaponHash)
    local wName = tostring(weaponHash)
    local stats = WeaponData[wName] or { xp = 0, durability = 100.0 }
    return {
        xp = stats.xp,
        level = GetLevelFromXP(stats.xp),
        durability = stats.durability
    }
end)
-- Receptor de limpieza mediante Kit
RegisterNetEvent('v-guncraft:client:execCleanAnim', function()
    local ped = PlayerPedId()
    local _, currentWeapon = GetCurrentPedWeapon(ped, true)
    
    if currentWeapon ~= `WEAPON_UNARMED` then
        BridgeClient.PlayCleanAnimation(function()
            TriggerServerEvent('v-guncraft:server:applyCleaning', tostring(currentWeapon))
        end)
    else
        BridgeClient.Notify("Debes tener un arma en la mano para limpiarla.", "error")
    end
end)
