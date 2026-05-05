local QBCore = exports['qb-core']:GetCoreObject()

-- Register Job in QBCore
CreateThread(function()
    if GetResourceState('qb-core') == 'started' then
        TriggerEvent('QBCore:Server:UpdateJob', Config.Job.name, Config.Job)
    end
end)

-- Register Storage Stash
CreateThread(function()
    exports.ox_inventory:RegisterStash('tacoshop_storage', 'Taco Shop Storage', 50, 500000, true, Config.Job.name)
end)

-- Crafting Handler
RegisterNetEvent('tacoshop:server:craftItem', function(craftName)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not Player then return end

    if Player.PlayerData.job.name ~= Config.Job.name then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'You must work at the taco shop!' })
        return
    end

    local recipe = Config.Crafting[craftName]
    if not recipe then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Invalid recipe!' })
        return
    end

    -- Check ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        local hasItem = exports.ox_inventory:GetItem(src, ingredient.item, nil, false)
        if not hasItem or hasItem.count < ingredient.amount then
            TriggerClientEvent('ox_lib:notify', src, {
                type = 'error',
                description = 'You need ' .. ingredient.amount .. 'x ' .. ingredient.item
            })
            return
        end
    end

    -- Remove ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        exports.ox_inventory:RemoveItem(src, ingredient.item, ingredient.amount)
    end

    -- Start crafting on client
    TriggerClientEvent('tacoshop:client:startCrafting', src, craftName, recipe.duration)
end)

-- Finish Crafting
RegisterNetEvent('tacoshop:server:finishCrafting', function(craftName)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not Player then return end

    local recipe = Config.Crafting[craftName]
    if not recipe then return end

    -- Add crafted item
    exports.ox_inventory:AddItem(src, recipe.result.item, recipe.result.amount)
    TriggerClientEvent('ox_lib:notify', src, {
        type = 'success',
        description = 'You crafted ' .. recipe.result.amount .. 'x ' .. recipe.label
    })
end)

-- Hire Player (Owner only)
RegisterNetEvent('tacoshop:server:hirePlayer', function(targetId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local Target = QBCore.Functions.GetPlayer(targetId)

    if not Player or not Target then return end

    -- Check if player is boss
    if Player.PlayerData.job.name ~= Config.Job.name or not Player.PlayerData.job.isboss then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'You cannot hire!' })
        return
    end

    Target.Functions.SetJob(Config.Job.name, 0)
    TriggerClientEvent('ox_lib:notify', targetId, { type = 'success', description = 'You were hired at Taco Shop!' })
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Player hired!' })
end)

-- Fire player (Owner only)
RegisterNetEvent('tacoshop:server:firePlayer', function(targetId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local Target = QBCore.Functions.GetPlayer(targetId)

    if not Player or not Target then return end

    if Player.PlayerData.job.name ~= Config.Job.name or not Player.PlayerData.job.isboss then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'You cannot fire!' })
        return
    end

    Target.Functions.SetJob('unemployed', 0)
    TriggerClientEvent('ox_lib:notify', targetId, { type = 'error', description = 'You were fired from Taco Shop!' })
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Player fired!' })
end)
