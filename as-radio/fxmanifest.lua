fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'as-radio'
author 'AS Framework'
version '1.0.0'
description 'Radio system with PMA Voice integration and frequency management'

shared_scripts {
    '@ox_lib/init.lua',
    '@as-core/shared/config.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua',
    'client/radio.lua'
}

server_scripts {
    'server/main.lua',
    'server/radio.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/preview.html'
}

dependencies {
    'pma-voice',
    'as-core',
    'ox_lib'
}
