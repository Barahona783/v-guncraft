BridgeServer = {}

-- Registrador de Ítems Agnóstico
function BridgeServer.RegisterUsableItem(itemName, cb)
    -- Detección básica para QBCore o ESX si están presentes, o implementación nativa/custom
    if GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.CreateUseableItem(itemName, function(source, item)
            cb(source)
        end)
    elseif GetResourceState('es_extended') == 'started' then
        local ESX = exports['es_extended']:getSharedObject()
        ESX.RegisterUsableItem(itemName, function(source)
            cb(source)
        end)
    else
        -- Comando de respaldo para entornos completamente Standalone
        RegisterCommand('cleanweapon', function(source)
            cb(source)
        end, false)
    end
end

function BridgeServer.Notify(source, msg, type)
    TriggerClientEvent('v-guncraft:client:notify', source, msg, type)
end
