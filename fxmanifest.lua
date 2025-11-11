fx_version 'cerulean'
game 'gta5'

author 'ice'
description 'Location de véhicules'
version '1.0.0'

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/style.css',
  'html/script.js'
}

client_scripts {
  'client.lua'
}

server_scripts {
  '@es_extended/locale.lua',
  'server.lua'
}