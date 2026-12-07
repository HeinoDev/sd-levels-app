local playerXP = {}

local levelConfig = require('levels')

CreateThread(function()
    local createTableQuery = [[
        CREATE TABLE IF NOT EXISTS `players_xp` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(255) NOT NULL UNIQUE,
            `xp_data` LONGTEXT NOT NULL,
            PRIMARY KEY (`id`)
        );
    ]]

    MySQL.Async.execute(createTableQuery, {}, function(rowsChanged)
        print("^2[LEVELS]^7 Database table 'players_xp' checked/created successfully")
    end)
end)

local GetPlayerXP = function(playerId, levelName)
    return playerXP[playerId] and playerXP[playerId][levelName] or 0
end

exports("GetPlayerXP", GetPlayerXP)

local CalculateProgress = function(xp, totalXP, xpRequired)
    local xpIntoLevel = xp - (totalXP - xpRequired)
    return (xpIntoLevel / xpRequired) * 100
end

local GetPlayerLevelAndProgress = function(playerId, levelName)
    local level = levelConfig[levelName]
    if not level or not level.xpPerLevel then
        return { level = 1, progress = 0 }
    end

    local xp = GetPlayerXP(playerId, levelName)
    local totalXP = 0

    for lvl, xpRequired in ipairs(level.xpPerLevel) do
        totalXP = totalXP + xpRequired
        if xp < totalXP then
            local progress = CalculateProgress(xp, totalXP, xpRequired)
            return { level = lvl, progress = progress }
        end
    end

    return { level = #level.xpPerLevel, progress = 100 }
end

exports("GetPlayerLevelAndProgress", GetPlayerLevelAndProgress)

local BuildLevelsData = function(playerId)
    local levelsData = {}

    for levelName, levelConfig in pairs(levelConfig) do
        local xpAmount = GetPlayerXP(playerId, levelName)
        local levelData = GetPlayerLevelAndProgress(playerId, levelName)

        levelsData[levelName] = {
            name = levelName,
            xp = xpAmount,
            level = levelData.level,
            progress = levelData.progress,
            description = levelConfig.description or nil,
            maxLevel = levelConfig.xpPerLevel and #levelConfig.xpPerLevel + 1 or 10,
        }
    end

    return levelsData
end

local SendLevelsDataToClient = function(playerId)
    TriggerClientEvent('sd-levels:client:updateLevels', playerId, BuildLevelsData(playerId))
end

lib.callback.register('sd-levels-app:getLevels', BuildLevelsData)

local SavePlayerXPToDatabase = function(playerId)
    local identifier = GetIdentifier(playerId)
    local serializedXPData = json.encode(playerXP[playerId])

    MySQL.Async.execute("UPDATE players_xp SET xp_data = @xp_data WHERE identifier = @identifier", {
        ['@identifier'] = identifier,
        ['@xp_data'] = serializedXPData
    })
end

local LoadPlayerXPFromDatabase = function(playerId, callback)
    local identifier = GetIdentifier(playerId)
    MySQL.Async.fetchAll("SELECT xp_data FROM players_xp WHERE identifier = @identifier", {
        ['@identifier'] = identifier
    }, function(result)
        if result[1] then
            playerXP[playerId] = json.decode(result[1].xp_data) or {}
        else
            playerXP[playerId] = {}
            MySQL.Async.execute("INSERT INTO players_xp (identifier, xp_data) VALUES (@identifier, @xp_data)", {
                ['@identifier'] = identifier,
                ['@xp_data'] = json.encode({})
            })
        end
        if callback then
            callback()
        end
    end)
end

local InitializePlayerXP = function(playerId)
    if playerXP[playerId] then
        SendLevelsDataToClient(playerId)
    else
        LoadPlayerXPFromDatabase(playerId, function()
            SendLevelsDataToClient(playerId)
        end)
    end
end

local SetPlayerXP = function(playerId, levelName, xpAmount)
    InitializePlayerXP(playerId)
    playerXP[playerId][levelName] = xpAmount
    SavePlayerXPToDatabase(playerId)
    SendLevelsDataToClient(playerId)
end

exports("SetPlayerXP", SetPlayerXP)

local ModifyPlayerXP = function(playerId, levelName, amount)
    if amount == 0 then return end

    local level = levelConfig[levelName]
    if not level or not level.xpPerLevel then return end

    local currentXP = GetPlayerXP(playerId, levelName) or 0

    if not level.maxTotalXP then
        local totalXP = 0
        for _, xpRequired in ipairs(level.xpPerLevel) do
            totalXP = totalXP + xpRequired
        end
        level.maxTotalXP = totalXP
    end

    local newXP = currentXP + amount
    newXP = math.max(0, math.min(newXP, level.maxTotalXP))

    SetPlayerXP(playerId, levelName, newXP)
end

local IncreasePlayerXP = function(playerId, levelName, amount)
    ModifyPlayerXP(playerId, levelName, amount)
end

exports("IncreasePlayerXP", IncreasePlayerXP)

local DecreasePlayerXP = function(playerId, levelName, amount)
    ModifyPlayerXP(playerId, levelName, -amount)
end

exports("DecreasePlayerXP", DecreasePlayerXP)

RegisterNetEvent('sd-levels:server:syncData', function()
    local playerId = source

    if playerXP[playerId] then
        return
    end

    InitializePlayerXP(playerId)
end)

AddEventHandler('playerDropped', function()
    local playerId = source
    playerXP[playerId] = nil
end)
