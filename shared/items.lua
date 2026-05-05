-- Items for QBCore
-- Add these to your qb-core/shared/items.lua or use this file as a bridge

local Items = {
    -- Produce Items
    ['meat'] = {
        name = 'meat',
        label = 'Meat',
        weight = 100,
        type = 'item',
        image = 'meat.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Fresh meat for cooking'
    },
    ['taco_shell'] = {
        name = 'taco_shell',
        label = 'Taco Shell',
        weight = 50,
        type = 'item',
        image = 'taco_shell.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Crispy taco shell'
    },
    ['tortilla'] = {
        name = 'tortilla',
        label = 'Tortilla',
        weight = 30,
        type = 'item',
        image = 'tortilla.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Soft flour tortilla'
    },
    ['lettuce'] = {
        name = 'lettuce',
        label = 'Lettuce',
        weight = 20,
        type = 'item',
        image = 'lettuce.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Fresh lettuce'
    },
    ['cheese'] = {
        name = 'cheese',
        label = 'Cheese',
        weight = 40,
        type = 'item',
        image = 'cheese.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Shredded cheese'
    },
    ['rice'] = {
        name = 'rice',
        label = 'Rice',
        weight = 50,
        type = 'item',
        image = 'rice.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'White rice'
    },
    ['beans'] = {
        name = 'beans',
        label = 'Beans',
        weight = 50,
        type = 'item',
        image = 'beans.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Refried beans'
    },
    ['cup'] = {
        name = 'cup',
        label = 'Cup',
        weight = 10,
        type = 'item',
        image = 'cup.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Empty cup'
    },
    ['soda_syrup'] = {
        name = 'soda_syrup',
        label = 'Soda Syrup',
        weight = 30,
        type = 'item',
        image = 'soda_syrup.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Concentrated soda syrup'
    },
    ['rice_milk'] = {
        name = 'rice_milk',
        label = 'Rice Milk',
        weight = 30,
        type = 'item',
        image = 'rice_milk.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Homemade rice milk base'
    },
    ['cinnamon'] = {
        name = 'cinnamon',
        label = 'Cinnamon',
        weight = 10,
        type = 'item',
        image = 'cinnamon.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Ground cinnamon'
    },
    ['cardboard_box'] = {
        name = 'cardboard_box',
        label = 'Cardboard Box',
        weight = 100,
        type = 'item',
        image = 'cardboard_box.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Empty cardboard box'
    },

    -- Crafted Food Items
    ['taco'] = {
        name = 'taco',
        label = 'Taco',
        weight = 150,
        type = 'item',
        image = 'taco.png',
        unique = false,
        useable = true,
        shouldClose = true,
        combinable = nil,
        consumable = {
            hunger = 25,
            thirst = 5
        },
        description = 'Delicious taco'
    },
    ['burrito'] = {
        name = 'burrito',
        label = 'Burrito',
        weight = 250,
        type = 'item',
        image = 'burrito.png',
        unique = false,
        useable = true,
        shouldClose = true,
        combinable = nil,
        consumable = {
            hunger = 40,
            thirst = 5
        },
        description = 'Stuffed burrito'
    },
    ['soft_drink'] = {
        name = 'soft_drink',
        label = 'Soft Drink',
        weight = 100,
        type = 'item',
        image = 'soft_drink.png',
        unique = false,
        useable = true,
        shouldClose = true,
        combinable = nil,
        consumable = {
            thirst = 30
        },
        description = 'Refreshing soft drink'
    },
    ['horchata'] = {
        name = 'horchata',
        label = 'Horchata',
        weight = 120,
        type = 'item',
        image = 'horchata.png',
        unique = false,
        useable = true,
        shouldClose = true,
        combinable = nil,
        consumable = {
            thirst = 35,
            hunger = 5
        },
        description = 'Traditional Mexican rice drink'
    },
    ['taco_box'] = {
        name = 'taco_box',
        label = 'Taco Box',
        weight = 750,
        type = 'item',
        image = 'taco_box.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Box containing 5 tacos for delivery'
    },
    ['weapon_part'] = {
        name = 'weapon_part',
        label = 'Weapon Part',
        weight = 200,
        type = 'item',
        image = 'weapon_part.png',
        unique = false,
        useable = false,
        shouldClose = true,
        combinable = nil,
        description = 'Spare weapon part'
    }
}

-- Export items to QBCore if available
if GetResourceState('qb-core') == 'started' then
    local QBCore = exports['qb-core']:GetCoreObject()
    if QBCore.Shared then
        for itemName, itemData in pairs(Items) do
            QBCore.Shared.Items[itemName] = itemData
        end
    end
end

-- Export items for use in other files
TacoShopItems = Items
