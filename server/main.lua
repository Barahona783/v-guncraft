local PlayerWeaponStore = {}

-- Carga inicial al conectar el jugador
AddEventHandler('playerJoined', function()
    local src = source
    PlayerWeaponStore[src] = {}
    TriggerClientEvent('v-guncraft:client:syncData', src, PlayerWeaponStore[src])
end)

AddEventHandler('playerDropped', function()
    local src = source
    PlayerWeaponStore[src] = nil
end)

-- Procesamiento de XP Ganada por Habilidad
RegisterNetEvent('v-guncraft:server:processHit', function(weaponHash, distance, isHeadshot)
    local src = source
    if not PlayerWeaponStore[src] then PlayerWeaponStore[src] = {} end
    if not PlayerWeaponStore[src][weaponHash] then
        PlayerWeaponStore[src][weaponHash] = { xp = 0, durability = 100.0 }
    end

    local gainedXP = Config.XPRewards.HitBody
    if isHeadshot then
        gainedXP = gainedXP + Config.XPRewards.HitHeadshot
    end
    if distance >= Config.XPRewards.LongShotDistance then
        gainedXP = gainedXP + Config.XPRewards.LongShotBonus
    end

    local currentData = PlayerWeaponStore[src][weaponHash]
    local oldLevel = 0
    for level, reqXP in ipairs(Config.XPPerLevel) do
        if currentData.xp >= reqXP then oldLevel = level end
    end

    currentData.xp = currentData.xp + gainedXP

    local newLevel = 0
    for level, reqXP in ipairs(Config.XPPerLevel) do
        if currentData.xp >= reqXP then newLevel = level end
    end

    if newLevel > oldLevel then
        BridgeServer.Notify(src, "¡Tu habilidad con esta arma ha subido al Nivel " .. newLevel .. "!", "success")
    end

    TriggerClientEvent('v-guncraft:client:syncData', src, PlayerWeaponStore[src])
end)

-- Actualización de Durabilidad
RegisterNetEvent('v-guncraft:server:updateDurability', function(weaponHash, newDurability)
    local src = source
    if PlayerWeaponStore[src] and PlayerWeaponStore[src][weaponHash] then
        PlayerWeaponStore[src][weaponHash].durability = newDurability
    end
end)

-- Registro de Ítem Usable (Mantenimiento / Kit de Limpieza)
BridgeServer.RegisterUsableItem(Config.CleaningItem, function(source)
    local src = source
    TriggerClientEvent('v-guncraft:client:useCleanKit', src)
end)

RegisterNetEvent('v-guncraft:server:applyCleaning', function(weaponHash)
    local src = source
    if PlayerWeaponStore[src] and PlayerWeaponStore[src][weaponHash] then
        local currentDur = PlayerWeaponStore[src][weaponHash].durability
        PlayerWeaponStore[src][weaponHash].durability = math.min(100.0, currentDur + Config.CleaningAmount)
        TriggerClientEvent('v-guncraft:client:syncData', src, PlayerWeaponStore[src])
        BridgeServer.Notify(src, "Has limpiado tu arma con éxito.", "success")
    end
end)

-- Evento / Función de Limpieza invocable en Cliente
RegisterNetEvent('v-guncraft:client:useCleanKit', function()
    local src = source
    -- Este evento se procesa para validar la acción del lado del cliente
    TriggerClientEvent('v-guncraft:client:execCleanAnim', src)
end)

-- Server Exports
exports('AddWeaponXP', function(targetSrc, weaponHash, amount)
    local wHash = tostring(weaponHash)
    if PlayerWeaponStore[targetSrc] then
        if not PlayerWeaponStore[targetSrc][wHash] then
            PlayerWeaponStore[targetSrc][wHash] = { xp = 0, durability = 100.0 }
        end
        PlayerWeaponStore[targetSrc][wHash].xp = PlayerWeaponStore[targetSrc][wHash].xp + amount
        TriggerClientEvent('v-guncraft:client:syncData', targetSrc, PlayerWeaponStore[targetSrc])
        return true
    end
    return false
end)

exports('GetWeaponStats', function(targetSrc, weaponHash)
    local wHash = tostring(weaponHash)
    if PlayerWeaponStore[targetSrc] and PlayerWeaponStore[targetSrc][wHash] then
        return PlayerWeaponStore[targetSrc][wHash]
    end
    return { xp = 0, durability = 100.0 }
end)
