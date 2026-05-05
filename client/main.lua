local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = {}
local isCrafting = false

-- Initialize
AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

AddEventHandler('QBCore:Client:OnPlayerUnload', function()
    PlayerData = {}
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    PlayerData.job = job
end)

-- Crafting Menu
local function openCraftingMenu()
    if isCrafting then
        lib.notify({ type = 'error', description = 'You are already crafting!' })
        return
    end

    local job = QBCore.Functions.GetPlayerData().job
    if job.name ~= Config.Job.name then
        lib.notify({ type = 'error', description = 'You must work at the taco shop to craft!' })
        return
    end

    local options = {}
    for craftName, recipe in pairs(Config.Crafting) do
        options[#options + 1] = {
            title = recipe.label,
            description = 'Craft ' .. recipe.result.amount .. 'x ' .. recipe.label,
            icon = 'utensils',
            onSelect = function()
                TriggerServerEvent('tacoshop:server:craftItem', craftName)
            end,
            metadata = {
                { label = 'Duration', value = (recipe.duration / 1000) .. 's' }
            }
        }
    end

    lib.registerContext({
        id = 'tacoshop_crafting',
        title = 'Taco Shop Crafting',
        options = options
    })

    lib.showContext('tacoshop_crafting')
end

-- Target Setup for Crafting
CreateThread(function()
    exports.ox_target:addBoxZone({
        coords = Config.Locations.crafting,
        size = vec3(2, 2, 2),
        rotation = 0,
        debug = false,
        options = {
            {
                name = 'tacoshop_crafting',
                label = 'Open Crafting',
                icon = 'fa-solid fa-utensils',
                distance = Config.Target.craftingDistance,
                groups = Config.Job.name,
                onSelect = function()
                    openCraftingMenu()
                end
            }
        }
    })
end)

-- Crafting Animation
local function playCraftingAnimation(duration)
    local ped = PlayerPedId()
    local animDict = 'anim@heists@ornate_bank@grab_cash'
    local animName = 'grab'

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(100)
    end

    TaskPlayAnim(ped, animDict, animName, 3.0, 1.0, duration, 1, 1, false, false, false)

    if lib.progressBar({
        duration = duration,
        label = 'Crafting...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true,
            mouse = false
        },
        anim = {
            dict = animDict,
            clip = animName,
            flag = 1
        }
    }) then
        ClearPedTasks(ped)
        return true
    else
        ClearPedTasks(ped)
        return false
    end
end

-- Handle Crafting Progress
RegisterNetEvent('tacoshop:client:startCrafting', function(craftName, duration)
    if isCrafting then return end
    isCrafting = true

    local success = playCraftingAnimation(duration)

    if success then
        TriggerServerEvent('tacoshop:server:finishCrafting', craftName)
    else
        lib.notify({ type = 'error', description = 'Crafting cancelled!' })
    end

    isCrafting = false
end)

-- Shop Storage (Job Only)
CreateThread(function()
    exports.ox_target:addBoxZone({
        coords = Config.Locations.storage,
        size = vec3(1.5, 1.5, 1.5),
        rotation = 0,
        debug = false,
        options = {
            {
                name = 'tacoshop_storage',
                label = 'Open Storage',
                icon = 'fa-solid fa-box',
                distance = 2.0,
                groups = Config.Job.name,
                onSelect = function()
                    exports.ox_inventory:openInventory('stash', 'tacoshop_storage')
                end
            }
        }
    })
end)
