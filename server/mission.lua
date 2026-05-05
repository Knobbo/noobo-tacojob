local QBCore = exports['qb-core']:GetCoreObject()

-- Complete Delivery Handler
RegisterNetEvent('tacoshop:server:completeDelivery', function(hasDrugs)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not Player then return end

    -- Verify player has taco box
    local tacoBoxCount = exports.ox_inventory:GetItem(src, 'taco_box', nil, false)
    if not tacoBoxCount or tacoBoxCount.count < 1 then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'No taco box found!' })
        return
    end

    -- Remove taco box
    exports.ox_inventory:RemoveItem(src, 'taco_box', 1)

    -- Calculate rewards based on whether player has drugs
    local cleanMoney = 0
    local dirtyMoney = 0
    local specialItem = nil

    if hasDrugs then
        -- Check for drugs and calculate rewards
        local totalDrugs = 0
        local drugItemFound = nil
        local drugAmount = 0

        for _, drugItem in ipairs(Config.Mission.drugItems) do
            local item = exports.ox_inventory:GetItem(src, drugItem, nil, false)
            if item and item.count > 0 then
                totalDrugs = totalDrugs + item.count
                if not drugItemFound then
                    drugItemFound = drugItem
                    drugAmount = item.count
                end
            end
        end

        if totalDrugs > 0 then
            -- Determine drug consumption amount (8, 16, 24, or 32)
            local drugConsumptionOptions = Config.Mission.drugConsumption
            local drugToConsume = drugConsumptionOptions[math.random(1, #drugConsumptionOptions)]

            -- Consume drugs (clamp to available amount)
            drugToConsume = math.min(drugToConsume, totalDrugs)

            -- Calculate clean and dirty money
            cleanMoney = math.random(Config.Mission.dirtyReward.cleanMoneyMin, Config.Mission.dirtyReward.cleanMoneyMax)
            dirtyMoney = math.random(Config.Mission.dirtyReward.dirtyMoneyMin, Config.Mission.dirtyReward.dirtyMoneyMax)

            -- Add bonus clean money per drug unit consumed
            local drugBonus = drugToConsume * Config.Mission.dirtyReward.cleanMoneyPerDrug
            cleanMoney = cleanMoney + drugBonus

            -- Remove drugs from various drug items if needed
            local remainingToConsume = drugToConsume
            for _, drugItem in ipairs(Config.Mission.drugItems) do
                if remainingToConsume <= 0 then break end
                local item = exports.ox_inventory:GetItem(src, drugItem, nil, false)
                if item and item.count > 0 then
                    local canRemove = math.min(item.count, remainingToConsume)
                    exports.ox_inventory:RemoveItem(src, drugItem, canRemove)
                    remainingToConsume = remainingToConsume - canRemove
                end
            end

            -- Chance for special item
            if math.random(1, 100) <= Config.Mission.dirtyReward.specialItemChance then
                -- Select special item
                local roll = math.random(1, 100)
                local cumulative = 0
                for _, specialItemData in ipairs(Config.Mission.dirtyReward.specialItems) do
                    cumulative = cumulative + specialItemData.chance
                    if roll <= cumulative then
                        specialItem = {
                            item = specialItemData.item,
                            amount = specialItemData.amount or 1,
                            label = TacoShopItems[specialItemData.item] and TacoShopItems[specialItemData.item].label or specialItemData.item
                        }
                        exports.ox_inventory:AddItem(src, specialItem.item, specialItem.amount)
                        break
                    end
                end
            end

            -- Add clean money to bank
            Player.Functions.AddMoney('bank', cleanMoney, 'tacoshop-delivery-clean')

            -- Add dirty money as marked bills (if your server has this system)
            -- For QBCore, we'll use 'markedbills' item if it exists, otherwise cash
            if exports.ox_inventory:GetItem(src, 'markedbills', nil, false) or GetResourceState('qb-inventory') == 'started' then
                exports.ox_inventory:AddItem(src, 'markedbills', dirtyMoney)
            else
                -- Fallback: add as black_money if using a dirty money system
                Player.Functions.AddMoney('black_money', dirtyMoney, 'tacoshop-delivery-dirty')
            end
        else
            -- No drugs found after check, give clean reward
            cleanMoney = math.random(Config.Mission.cleanReward.min, Config.Mission.cleanReward.max)
            Player.Functions.AddMoney('bank', cleanMoney, 'tacoshop-delivery')
        end
    else
        -- Clean delivery - standard reward
        cleanMoney = math.random(Config.Mission.cleanReward.min, Config.Mission.cleanReward.max)
        Player.Functions.AddMoney('bank', cleanMoney, 'tacoshop-delivery')
    end

    -- Notify client of rewards
    TriggerClientEvent('tacoshop:client:missionComplete', src, cleanMoney, dirtyMoney, specialItem)
end)

-- Utility: Check if player has drugs (server-side validation)
function HasDrugs(source)
    for _, drugItem in ipairs(Config.Mission.drugItems) do
        local item = exports.ox_inventory:GetItem(source, drugItem, nil, false)
        if item and item.count > 0 then
            return true
        end
    end
    return false
end

-- Export for external use
exports('HasDrugs', HasDrugs)
