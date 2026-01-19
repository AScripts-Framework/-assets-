fx_version 'cerulean'
game 'gta5'

author 'AS Scripts'
description 'Vehicle Insurance System - Compatible with AS-Core, QB-Core, and ESX'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/images/*.png'
}

lua54 'yes'
