local function register()
    local resource = GetCurrentResourceName()
    local ok, err = exports['sd-phone']:addCustomApp({
        identifier  = Config.Identifier,
        name        = Config.Name,
        description = Config.Description,
        developer   = Config.Developer,
        defaultApp  = Config.DefaultApp,
        ui          = resource .. '/ui/dist/index.html',
        icon        = ('https://cfx-nui-%s/ui/dist/icon.svg'):format(resource),
    })
    if not ok then
        print(('[%s] registration failed: %s'):format(resource, err or 'unknown error'))
    end
end

CreateThread(function()
    while GetResourceState('sd-phone') ~= 'started' do
        Wait(500)
    end
    Wait(1000)
    register()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= 'sd-phone' then return end
    Wait(1000)
    register()
end)

local function syncData()
    TriggerServerEvent('sd-levels:server:syncData')
end

local function syncAfterLoad()
    Wait(500)
    syncData()
end

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then syncData() end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', syncAfterLoad)
RegisterNetEvent('esx:playerLoaded', syncAfterLoad)

RegisterNUICallback('getLevels', function(_, cb)
    syncData()
    cb(lib.callback.await('sd-levels-app:getLevels', false) or {})
end)

RegisterNetEvent('sd-levels:client:updateLevels', function(levels)
    if GetResourceState('sd-phone') ~= 'started' then return end
    exports['sd-phone']:sendCustomAppMessage(Config.Identifier, { action = 'levels', data = levels })
end)
