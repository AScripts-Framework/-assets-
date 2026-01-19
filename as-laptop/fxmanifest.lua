fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'AS Framework'
description 'Immersive Laptop UI with Browser, Blackmarket, and App System'
version '1.0.0'

shared_script 'config.lua'

ui_page 'html/index.html'

client_scripts {
    'client/*.lua'
}

server_scripts {
    'server/*.lua'
}

files {
    'html/index.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/assets/**/*'
}

dependencies {
    'ox_inventory'
}
