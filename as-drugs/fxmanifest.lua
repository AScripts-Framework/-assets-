fx_version 'cerulean'
game 'gta5'

name 'as-drugs'
author 'AS Framework'
version '1.0.0'
description 'Complete Drug System for AS Framework'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    '@as-core/shared/config.lua',
    'shared/config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/selling.lua',
    'server/labs.lua',
    'server/crafting.lua'
}

client_scripts {
    'client/main.lua',
    'client/selling.lua',
    'client/buying.lua',
    'client/labs.lua',
    'client/crafting.lua',
    'client/effects.lua'
}

lua54 'yes'
