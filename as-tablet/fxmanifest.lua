fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'as-tablet'
author 'AS Framework'
version '1.0.0'
description 'iPad Pro - Integrated with AS Laptop & Phone'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/*.lua'
}

server_scripts {
    'server/*.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/demo.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/images/*.png',
    'html/images/*.jpg',
    'html/images/*.svg'
}
