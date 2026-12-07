fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'sd-levels-app'
author 'HeinoDev'
version '1.0.0'
description 'sd-levels skills as an sd-phone and sd-tablet app'

shared_scripts { '@ox_lib/init.lua', 'config.lua' }
client_script 'client.lua'
server_script 'server.lua'

dependencies { 'ox_lib', 'sd-levels' }

files {
    'ui/dist/**/*'
}

ui_page 'ui/dist/index.html'
