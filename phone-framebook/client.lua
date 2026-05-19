local PHONE_RESOURCE = 'qs-smartphone'
local ui = 'https://cfx-nui-' .. GetCurrentResourceName() .. '/html/'
local APP_ID = Config.App.id

-- Local cache of Framebook users — updated by server events
local cachedFbUsers = {}

-- ─── Pending inbox (declared first so ALL handlers can reference it) ──────────
local pendingEvents = {}

local function pushEvent(t, data)
    table.insert(pendingEvents, { type = t, data = data, ts = GetGameTimer() })
    while #pendingEvents > 50 do table.remove(pendingEvents, 1) end
end

-- ─── Helper: update cache entry ──────────────────────────────────────────────
local function updateCache(user)
    local found = false
    for i, u in ipairs(cachedFbUsers) do
        if u.id == user.id then
            cachedFbUsers[i] = user
            found = true
            break
        end
    end
    if not found then
        table.insert(cachedFbUsers, user)
    end
end

-- ─── Net Events: server pushes data → we cache it ────────────────────────────

-- Full user list (response to sv:getUsers)
RegisterNetEvent('framebook:cl:userList', function(users)
    cachedFbUsers = users or {}
end)

-- A new user registered or updated their profile
RegisterNetEvent('framebook:cl:userRegistered', function(user)
    updateCache(user)
    pushEvent('userRegistered', user)   -- propagate to JS so knownUsers stays fresh
end)

-- A post was deleted — relay to JS
RegisterNetEvent('framebook:cl:postDeleted', function(postId)
    pushEvent('postDeleted', postId)
end)

-- A story was deleted — relay to JS
RegisterNetEvent('framebook:cl:storyDeleted', function(storyId)
    pushEvent('storyDeleted', storyId)
end)

-- An account was deleted — purge from local cache and relay to JS
RegisterNetEvent('framebook:cl:accountDeleted', function(userId)
    for i = #cachedFbUsers, 1, -1 do
        if cachedFbUsers[i].id == userId then
            table.remove(cachedFbUsers, i)
        end
    end
    pushEvent('accountDeleted', userId)
end)

RegisterNetEvent('framebook:cl:receiveFriendRequest', function(fromUser)
    updateCache(fromUser)
    pushEvent('friendRequest', fromUser)
end)

RegisterNetEvent('framebook:cl:friendAccepted', function(fromUser)
    updateCache(fromUser)
    pushEvent('friendAccepted', fromUser)
end)

RegisterNetEvent('framebook:cl:receiveMessage', function(fromUser, message)
    updateCache(fromUser)
    pushEvent('message', { from = fromUser, message = message })
end)

RegisterNetEvent('framebook:cl:receivePost', function(post)
    pushEvent('post', post)
end)

RegisterNetEvent('framebook:cl:receivePostUpdate', function(post)
    pushEvent('postUpdate', post)
end)

RegisterNetEvent('framebook:cl:receiveNotif', function(notif)
    pushEvent('notification', notif)
end)

RegisterNetEvent('framebook:cl:receiveStory', function(story)
    pushEvent('story', story)
end)

RegisterNetEvent('framebook:cl:friendRemoved', function(fromUser)
    pushEvent('friendRemoved', fromUser)
end)

RegisterNetEvent('framebook:cl:userVerified', function(user)
    updateCache(user)
    pushEvent('userVerified', user)
end)

-- ─── NUI Callbacks ───────────────────────────────────────────────────────────

RegisterNUICallback('framebook:getPlayerInfo', function(_, cb)
    cb({
        ok   = true,
        name = GetPlayerName(PlayerId()),
        id   = GetPlayerServerId(PlayerId()),
    })
end)

RegisterNUICallback('framebook:getLocale', function(_, cb)
    cb({
        ok = true,
        locale = Config.Locale,
        config = {
            storyDurationHours = Config.StoryDurationHours or 24,
        },
    })
end)

-- Register own profile: announce to server, also refresh cache
RegisterNUICallback('framebook:registerProfile', function(data, cb)
    TriggerServerEvent('framebook:sv:register', data.profile)
    TriggerServerEvent('framebook:sv:getUsers')     -- Trigger cache refresh (async)
    cb({ ok = true })
end)

-- UI polls for users: return the LOCAL cache immediately (fast, no wait)
RegisterNUICallback('framebook:getUsers', function(_, cb)
    cb({ ok = true, users = cachedFbUsers })
    -- Also fire a server refresh so next poll gets updated data
    TriggerServerEvent('framebook:sv:getUsers')
end)

-- UI polls for pending events (friend requests, messages, posts)
RegisterNUICallback('framebook:pollEvents', function(data, cb)
    local since = data and data.since or 0
    local events = {}
    for _, ev in ipairs(pendingEvents) do
        if ev.ts > since then
            table.insert(events, ev)
        end
    end
    cb({ ok = true, events = events, now = GetGameTimer() })
end)

RegisterNUICallback('framebook:publishPost', function(data, cb)
    TriggerServerEvent('framebook:sv:broadcastPost', data.post)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:sendFriendRequest', function(data, cb)
    TriggerServerEvent('framebook:sv:friendRequest', data.targetId, data.fromUser)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:acceptFriendRequest', function(data, cb)
    TriggerServerEvent('framebook:sv:acceptFriend', data.targetId, data.fromUser)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:sendMessage', function(data, cb)
    TriggerServerEvent('framebook:sv:chatMessage', data.targetId, data.message, data.fromUser)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:updatePost', function(data, cb)
    TriggerServerEvent('framebook:sv:updatePost', data.post)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:sendNotif', function(data, cb)
    TriggerServerEvent('framebook:sv:sendNotif', data.targetId, data.notif)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:publishStory', function(data, cb)
    TriggerServerEvent('framebook:sv:broadcastStory', data.story)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:unfriend', function(data, cb)
    TriggerServerEvent('framebook:sv:unfriend', data.targetId, data.fromUser)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:deletePost', function(data, cb)
    TriggerServerEvent('framebook:sv:deletePost', data.postId)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:deleteStory', function(data, cb)
    TriggerServerEvent('framebook:sv:deleteStory', data.storyId)
    cb({ ok = true })
end)

RegisterNUICallback('framebook:deleteAccount', function(data, cb)
    TriggerServerEvent('framebook:sv:deleteAccount', data.userId)
    cb({ ok = true })
end)

-- ─── App Registration ─────────────────────────────────────────────────────────

local function registerApp()
    local added, reason = exports[PHONE_RESOURCE]:addCustomApp({
        id               = APP_ID,
        label            = Config.App.label,
        icon             = ui .. 'icon.webp',
        category         = Config.App.category,
        creator          = Config.App.creator,
        description      = Config.App.description,
        age              = Config.App.age,
        appStoreOnly     = Config.App.appStoreOnly,
        sizeMb           = Config.App.sizeMb,
        extraDescription = Config.App.extraDescription,
        iframe = { url = ui .. 'index.html' },
        custom = {
            bridge = {
                allowedOrigins = { 'https://cfx-nui-' .. GetCurrentResourceName() },
            },
        },
    })
    if not added then
        print(('[phone-framebook] addCustomApp failed: %s'):format(reason or 'unknown'))
        return
    end
    -- Prime the user cache on startup
    Wait(3000)
    TriggerServerEvent('framebook:sv:getUsers')
    print('[phone-framebook] Framebook registered successfully')
end

CreateThread(function()
    while GetResourceState(PHONE_RESOURCE) ~= 'started' do
        Wait(500)
    end
    registerApp()
    TriggerEvent('chat:addSuggestion', '/verifyframebook', 'Verify a Framebook user (admin only)', {
        { name = 'username', help = 'The Framebook @username to verify' }
    })
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == PHONE_RESOURCE then
        registerApp()
    end
end)
