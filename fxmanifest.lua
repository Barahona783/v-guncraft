fx_version 'cerulean'
game 'gta5'

author 'v-guncraft Team'
description 'Sistema Standalone de Maestria, Mantenimiento y Habilidad de Armas'
version '1.0.0'

lua54 'yes'

shared_scripts {
    'config.lua'
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua'
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua'
}

exports {
    'AddWeaponXP',
    'GetWeaponStats',
    'CleanWeapon'
}

server_exports {
    'AddWeaponXP',
    'GetWeaponStats'
}
