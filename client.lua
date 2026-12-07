local function register()
    local resource = GetCurrentResourceName()
    local uiPage = GetResourceMetadata(resource, 'ui_page', 0)
    local ok, err = exports['sd-phone']:addCustomApp({
        identifier  = Config.Identifier,
        name        = Config.Name,
        description = Config.Description,
        developer   = Config.Developer,
        defaultApp  = Config.DefaultApp,
        ui          = uiPage:find('^https?://') and uiPage or (resource .. '/' .. uiPage),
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

RegisterNUICallback('getLevels', function(_, cb)
    TriggerServerEvent('sd-levels:server:syncData')
    cb(lib.callback.await('sd-levels-app:getLevels', false) or {})
end)

RegisterNetEvent('sd-levels:client:updateLevels', function(levels)
    exports['sd-phone']:sendCustomAppMessage(Config.Identifier, { action = 'levels', data = levels })
end)
