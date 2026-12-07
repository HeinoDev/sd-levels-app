local levelsVisible = false

local levels = {}

local UpdateLevelsUI = function(levelsData)
    SendNUIMessage({
        action = "updateLevels",
        levels = levelsData
    })
end

local ToggleLevelsUI = function(show)
    levelsVisible = show
    if show then
        TriggerServerEvent('sd-levels:server:syncData')
        SetNuiFocus(true, true)
    else
        SetNuiFocus(false, false)
    end
    SendNUIMessage({
        action = "toggleUI",
        show = levelsVisible
    })
end

local ShowLoadingState = function(show)
    SendNUIMessage({
        action = "setLoading",
        loading = show
    })
end

RegisterNUICallback('closeUI', function(data, cb)
    levelsVisible = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "toggleUI",
        show = false
    })
    cb('ok')
end)

RegisterNetEvent('sd-levels:client:updateLevels', function(serverLevels)
    if serverLevels then
        levels = serverLevels
        UpdateLevelsUI(levels)
    end
end)

RegisterCommand("levels", function()
    ShowLoadingState(true)
    TriggerServerEvent('sd-levels:server:syncData')
    Wait(100)
    ShowLoadingState(false)
    ToggleLevelsUI(true)
end, false)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        TriggerServerEvent('sd-levels:server:syncData')
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Wait(500)
    TriggerServerEvent('sd-levels:server:syncData')
end)

RegisterNetEvent('esx:playerLoaded', function()
    Wait(500)
    TriggerServerEvent('sd-levels:server:syncData')
end)

RegisterNetEvent('sd-levels:radialOpen', function()
    ShowLoadingState(true)
    TriggerServerEvent('sd-levels:server:syncData')
    Wait(100)
    ShowLoadingState(false)
    ToggleLevelsUI(true)
end)
