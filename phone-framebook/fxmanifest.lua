fx_version 'cerulean'

games { 'gta5' }

lua54 'yes'

shared_scripts {
    'config.lua',
}

client_script 'client.lua'

server_script 'server.lua'

files({
    'html/**',
})

dependencies {
    'qs-smartphone',
}

escrow_ignore {
    'config.lua',
    'client.lua',
    'server.lua',
}
