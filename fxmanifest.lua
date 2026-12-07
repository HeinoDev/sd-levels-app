fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'sd-levels-app'
author 'Samuel#0008, HeinoDev'
version '2.0.0'
description 'Skills and XP system with an sd-phone and sd-tablet app'

provide 'sd-levels'

shared_scripts { 'bridge/init.lua', '@ox_lib/init.lua', 'config.lua' }
client_scripts { 'client/*.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'bridge/server.lua', 'server/*.lua' }

dependencies { 'ox_lib', 'oxmysql' }

ui_page 'html/ui.html'

files {
    'levels.lua',
    'html/ui.html',
    'html/style.css',
    'html/app.js',
    'html/bg.png',
    'ui/dist/**/*'
}
