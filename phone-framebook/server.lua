-- In-memory registry: [serverId] = userProfile
local fbUsers = {}

-- ─── Player registers (or updates) their Framebook profile ───────────────────
RegisterNetEvent('framebook:sv:register', function(profile)
    local src = source
    profile.serverId = src
    fbUsers[src] = profile
    -- Announce this user to everyone else so they appear in search/discovery
    TriggerClientEvent('framebook:cl:userRegistered', -1, profile)
end)

-- ─── Player requests the full online user list ────────────────────────────────
RegisterNetEvent('framebook:sv:getUsers', function()
    local src = source
    local list = {}
    for sid, user in pairs(fbUsers) do
        if sid ~= src then
            table.insert(list, user)
        end
    end
    TriggerClientEvent('framebook:cl:userList', src, list)
end)

-- ─── Broadcast a new post to all online players ───────────────────────────────
RegisterNetEvent('framebook:sv:broadcastPost', function(post)
    TriggerClientEvent('framebook:cl:receivePost', -1, post)
end)

-- ─── Send friend request to a specific player ────────────────────────────────
RegisterNetEvent('framebook:sv:friendRequest', function(targetServerId, fromUser)
    local tid = tonumber(targetServerId)
    if tid and GetPlayerName(tid) then
        TriggerClientEvent('framebook:cl:receiveFriendRequest', tid, fromUser)
    end
end)

-- ─── Confirm accepted friendship to requester ────────────────────────────────
RegisterNetEvent('framebook:sv:acceptFriend', function(targetServerId, fromUser)
    local tid = tonumber(targetServerId)
    if tid and GetPlayerName(tid) then
        TriggerClientEvent('framebook:cl:friendAccepted', tid, fromUser)
    end
end)

-- ─── Send a chat message to a specific player ────────────────────────────────
RegisterNetEvent('framebook:sv:chatMessage', function(targetServerId, message, fromUser)
    local tid = tonumber(targetServerId)
    if tid and GetPlayerName(tid) then
        TriggerClientEvent('framebook:cl:receiveMessage', tid, fromUser, message)
    end
end)

-- ─── Broadcast a post update (reactions / comments) to all players ───────────
RegisterNetEvent('framebook:sv:updatePost', function(post)
    TriggerClientEvent('framebook:cl:receivePostUpdate', -1, post)
end)

-- ─── Send a targeted notification to a specific player ───────────────────────
RegisterNetEvent('framebook:sv:sendNotif', function(targetServerId, notif)
    local tid = tonumber(targetServerId)
    if tid and GetPlayerName(tid) then
        TriggerClientEvent('framebook:cl:receiveNotif', tid, notif)
    end
end)

-- ─── Broadcast a story to all players ────────────────────────────────────────
RegisterNetEvent('framebook:sv:broadcastStory', function(story)
    TriggerClientEvent('framebook:cl:receiveStory', -1, story)
end)

-- ─── Broadcast post deletion to all players ──────────────────────────────────
RegisterNetEvent('framebook:sv:deletePost', function(postId)
    TriggerClientEvent('framebook:cl:postDeleted', -1, postId)
end)

-- ─── Broadcast story deletion to all players ─────────────────────────────────
RegisterNetEvent('framebook:sv:deleteStory', function(storyId)
    TriggerClientEvent('framebook:cl:storyDeleted', -1, storyId)
end)

-- ─── Broadcast account deletion: wipe everything tied to that user ───────────
RegisterNetEvent('framebook:sv:deleteAccount', function(userId)
    local src = source
    -- Remove from the in-memory registry so they no longer appear online
    if fbUsers[src] and fbUsers[src].id == userId then
        fbUsers[src] = nil
    else
        for sid, user in pairs(fbUsers) do
            if user.id == userId then fbUsers[sid] = nil end
        end
    end
    TriggerClientEvent('framebook:cl:accountDeleted', -1, userId)
end)

-- ─── Notify a player they were removed as a friend ───────────────────────────
RegisterNetEvent('framebook:sv:unfriend', function(targetServerId, fromUser)
    local tid = tonumber(targetServerId)
    if tid and GetPlayerName(tid) then
        TriggerClientEvent('framebook:cl:friendRemoved', tid, fromUser)
    end
end)

-- ─── Verify a Framebook user by username (admin command) ─────────────────────
RegisterCommand('verifyframebook', function(source, args)
    local targetUsername = args[1]
    if not targetUsername then
        TriggerClientEvent('chat:addMessage', source, { args = { '[Framebook]', 'Usage: /verifyframebook <username>' } })
        return
    end
    for sid, user in pairs(fbUsers) do
        if user.username and user.username:lower() == targetUsername:lower() then
            user.verified = true
            fbUsers[sid] = user
            TriggerClientEvent('framebook:cl:userVerified', -1, user)
            TriggerClientEvent('chat:addMessage', source, { args = { '[Framebook]', user.name .. ' (@' .. user.username .. ') is now verified!' } })
            return
        end
    end
    TriggerClientEvent('chat:addMessage', source, { args = { '[Framebook]', 'User not found: ' .. targetUsername } })
end, true)

-- ─── Clean up when player disconnects ────────────────────────────────────────
AddEventHandler('playerDropped', function()
    fbUsers[source] = nil
end)
