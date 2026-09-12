BridgeClient = {}

-- Notificación Agnóstica (StandAlone)
function BridgeClient.Notify(msg, type)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg)
    DrawNotification(false, false)
end

-- Animación al limpiar arma
function BridgeClient.PlayCleanAnimation(cb)
    local ped = PlayerPedId()
    local animDict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@"
    local animName = "machinic_loop_mechanic"

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(10)
    end

    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, 3000, 49, 0, false, false, false)
    Wait(3000)
    ClearPedTasks(ped)
    if cb then cb() end
end
