local QBCore = exports['qb-core']:GetCoreObject()
local missionPed = nil
local onMission = false
local deliveryBlip = nil
local deliveryZone = nil

-- Spawn Mission Ped
CreateThread(function()
    local model = joaat(Config.Mission.pedModel)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(100)
    end

    missionPed = CreatePed(0, model, Config.Locations.missionPed, Config.Locations.missionPedHeading, false, true)
    FreezeEntityPosition(missionPed, true)
    SetEntityInvincible(missionPed, true)
    SetBlockingOfNonTemporaryEvents(missionPed, true)
    TaskSetBlockingOfNonTemporaryEvents(missionPed, true)

    SetModelAsNoLongerNeeded(model)

    -- Add target option to mission ped
    exports.ox_target:addLocalEntity(missionPed, {
        {
            name = 'tacoshop_mission_start',
            label = 'Start Taco Delivery',
            icon = 'fa-solid fa-motorcycle',
            distance = Config.Target.missionPedDistance,
            onSelect = function(data)
                startDeliveryMission()
            end
        }
    })
end)

-- Start Delivery Mission
function startDeliveryMission()
    if onMission then
        lib.notify({ type = 'error', description = 'You are already on a delivery!' })
        return
    end

    local hasTacoBox = exports.ox_inventory:Search('count', 'taco_box')
    if not hasTacoBox or hasTacoBox < 1 then
        lib.notify({ type = 'error', description = 'You need a Taco Box to start a delivery!' })
        return
    end

    -- Check for drugs on client side (for UI purposes)
    local hasDrugs = false
    local drugCount = 0
    for _, drugItem in ipairs(Config.Mission.drugItems) do
        local count = exports.ox_inventory:Search('count', drugItem)
        if count and count > 0 then
            hasDrugs = true
            drugCount = drugCount + count
        end
    end

    onMission = true

    -- Select random delivery location
    local randomIndex = math.random(1, #Config.Locations.deliveryZones)
    local deliveryCoords = Config.Locations.deliveryZones[randomIndex]

    -- Create blip
    deliveryBlip = AddBlipForCoord(deliveryCoords)
    SetBlipSprite(deliveryBlip, Config.Mission.blipSprite)
    SetBlipColour(deliveryBlip, Config.Mission.blipColor)
    SetBlipScale(deliveryBlip, 0.8)
    SetBlipRoute(deliveryBlip, true)
    SetBlipRouteColour(deliveryBlip, Config.Mission.blipColor)

    lib.notify({ type = 'info', description = 'Deliver the Taco Box to the marked location!' })

    -- Create delivery zone
    deliveryZone = lib.zones.sphere({
        coords = deliveryCoords,
        radius = 3.0,
        debug = false,
        onEnter = function()
            if onMission then
                completeDelivery(hasDrugs)
            end
        end
    })

    -- Timeout handler
    SetTimeout(Config.Mission.deliveryTimeout, function()
        if onMission then
            cancelMission()
            lib.notify({ type = 'error', description = 'Delivery timed out!' })
        end
    end)
end

-- Complete Delivery
function completeDelivery(hasDrugs)
    if not onMission then return end

    lib.progressBar({
        duration = 3000,
        label = 'Delivering tacos...',
        useWhileDead = false,
        canCancel = false,
        disable = {
            car = true,
            move = true,
            combat = true
        },
        anim = {
            dict = 'missheistdockssetup1ig_17@mission_josh_int',
            clip = 'job1_board_plier_hammer_cut_cable_end',
            flag = 1
        }
    })

    -- Trigger server to process rewards and consume items
    TriggerServerEvent('tacoshop:server:completeDelivery', hasDrugs)

    -- Cleanup
    cleanupMission()
end

-- Cancel Mission
function cancelMission()
    cleanupMission()
end

-- Cleanup Mission
function cleanupMission()
    onMission = false

    if deliveryBlip then
        RemoveBlip(deliveryBlip)
        deliveryBlip = nil
    end

    if deliveryZone then
        deliveryZone:remove()
        deliveryZone = nil
    end
end

-- Handle Mission Complete from Server
RegisterNetEvent('tacoshop:client:missionComplete', function(cleanMoney, dirtyMoney, specialItem)
    lib.notify({ type = 'success', description = 'Delivery complete!' })

    if cleanMoney and cleanMoney > 0 then
        lib.notify({ type = 'success', description = 'You received $' .. cleanMoney .. ' clean money' })
    end

    if dirtyMoney and dirtyMoney > 0 then
        lib.notify({ type = 'warning', description = 'You received $' .. dirtyMoney .. ' marked money' })
    end

    if specialItem then
        lib.notify({ type = 'success', description = 'You received a special item: ' .. specialItem.label })
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    if deliveryBlip then
        RemoveBlip(deliveryBlip)
    end

    if missionPed then
        DeleteEntity(missionPed)
    end

    if deliveryZone then
        deliveryZone:remove()
    end
end)
