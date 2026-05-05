fx_version 'cerulean'
game 'gta5'

author 'Noobo Tacojob'
description 'Taco shop job with crafting and delivery missions'
version '1.0.0'

lua54 'yes'

shared_scripts {
    'config.lua',
    'shared/items.lua'
}

client_scripts {
    'client/main.lua',
    'client/mission.lua'
}

server_scripts {
    'server/main.lua',
    'server/mission.lua'
}

dependencies {
    'qb-core',
    'ox_lib',
    'ox_target',
    'ox_inventory'
}
