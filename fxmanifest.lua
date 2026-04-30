fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name "krs_cityhall"
description "React + Mantine – ESX-Legacy conversion"
author "Krs Scripts – ESX port"
version "1.0.0"

shared_scripts {
  '@ox_lib/init.lua',
  '@es_extended/imports.lua',
  "shared/**/*.lua"
}

client_scripts {
  "client/**/*.lua"
}

server_scripts {
  "server/**/*.lua",
}

ui_page "web/build/index.html"

files {
  "web/build/index.html",
  "web/build/**/*",
  "web/images/*.png",
  "web/sounds/*.mp3"
}