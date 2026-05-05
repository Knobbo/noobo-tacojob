Config = {}

-- Job Settings
Config.Job = {
    name = 'tacoshop',
    label = 'Taco Shop',
    defaultDuty = false,
    grades = {
        ['0'] = { name = 'employee', payment = 50 },
        ['1'] = { name = 'manager', payment = 75 },
        ['2'] = { name = 'owner', payment = 100, isboss = true }
    }
}

-- Locations
Config.Locations = {
    shop = vector3(-1193.52, -896.65, 13.32), -- Taco shop location
    crafting = vector3(-1193.52, -896.65, 13.32),
    storage = vector3(-1191.52, -898.65, 13.32),
    missionPed = vector3(-1189.52, -900.65, 13.32), -- Mexican ped outside
    missionPedHeading = 180.0,
    deliveryZones = {
        vector3(-1030.52, -2730.65, 13.32),
        vector3(-540.52, -220.65, 38.32),
        vector3(285.52, -1300.65, 29.32),
        vector3(800.52, -3000.65, 6.32)
    }
}

-- Crafting Recipes
Config.Crafting = {
    taco = {
        label = 'Taco',
        duration = 5000,
        ingredients = {
            { item = 'meat', amount = 1 },
            { item = 'taco_shell', amount = 1 },
            { item = 'lettuce', amount = 1 },
            { item = 'cheese', amount = 1 }
        },
        result = { item = 'taco', amount = 1 }
    },
    burrito = {
        label = 'Burrito',
        duration = 6000,
        ingredients = {
            { item = 'meat', amount = 2 },
            { item = 'tortilla', amount = 1 },
            { item = 'rice', amount = 1 },
            { item = 'beans', amount = 1 },
            { item = 'cheese', amount = 1 }
        },
        result = { item = 'burrito', amount = 1 }
    },
    soft_drink = {
        label = 'Soft Drink',
        duration = 3000,
        ingredients = {
            { item = 'cup', amount = 1 },
            { item = 'soda_syrup', amount = 1 }
        },
        result = { item = 'soft_drink', amount = 1 }
    },
    horchata = {
        label = 'Horchata',
        duration = 4000,
        ingredients = {
            { item = 'cup', amount = 1 },
            { item = 'rice_milk', amount = 1 },
            { item = 'cinnamon', amount = 1 }
        },
        result = { item = 'horchata', amount = 1 }
    },
    taco_box = {
        label = 'Taco Box (5 Tacos)',
        duration = 8000,
        ingredients = {
            { item = 'taco', amount = 5 },
            { item = 'cardboard_box', amount = 1 }
        },
        result = { item = 'taco_box', amount = 1 }
    }
}

-- Mission Settings
Config.Mission = {
    pedModel = 'cs_mMexican',
    cleanReward = {
        min = 500,
        max = 1000
    },
    dirtyReward = {
        cleanMoneyMin = 300,
        cleanMoneyMax = 600,
        dirtyMoneyMin = 200,
        dirtyMoneyMax = 500,
        cleanMoneyPerDrug = 150, -- Additional clean money per drug unit consumed
        specialItemChance = 25, -- 25% chance
        specialItems = {
            { item = 'weapon_heavypistol', chance = 60, amount = 1 },
            { item = 'weapon_part', chance = 40, amount = math.random(1, 3) }
        }
    },
    drugConsumption = { 8, 16, 24, 32 },
    drugItems = { 'weed_bag', 'cocaine', 'meth', 'heroin' },
    deliveryTimeout = 300000, -- 5 minutes
    blipSprite = 280,
    blipColor = 5
}

-- Target Settings
Config.Target = {
    craftingDistance = 2.0,
    missionPedDistance = 3.0
}
