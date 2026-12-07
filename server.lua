local skills = assert(load(LoadResourceFile('sd-levels', 'levels.lua'), '@sd-levels/levels.lua'))()

lib.callback.register('sd-levels-app:getLevels', function(source)
    local levels = {}
    for name, skill in pairs(skills) do
        local current = exports['sd-levels']:GetPlayerLevelAndProgress(source, name)
        levels[name] = {
            name = name,
            description = skill.description,
            xp = exports['sd-levels']:GetPlayerXP(source, name),
            level = current.level,
            progress = current.progress,
        }
    end
    return levels
end)
