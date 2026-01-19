-- AS Discord Queue System
-- Highly configurable queue with priority support

local queue = {}
local connecting = {}
local playerPriorities = {}
local graceList = {}
local rateLimit = {}
local queuePosition = {}

if Config.Enabled == false then
    print("^3[AS-Queue] ^7Queue system is disabled in config.lua. Exiting...")
    return
end

-- ====================================
-- UTILITY FUNCTIONS
-- ====================================

local function Log(level, message, ...)
    if not Config.Logging.console then return end
    if level > Config.Logging.level then return end
    
    local prefix = {
        [1] = "^1[ERROR]",
        [2] = "^3[WARN]",
        [3] = "^5[INFO]",
        [4] = "^7[DEBUG]"
    }
    
    print(string.format("%s ^7[AS-Queue] %s^7", prefix[level] or "^7[LOG]", string.format(message, ...)))
end

local function LogDiscord(title, message, color)
    if not Config.Logging.webhook or Config.Logging.webhook == "" then return end
    
    PerformHttpRequest(Config.Logging.webhook, function(err, text, headers) end, 'POST', json.encode({
        embeds = {{
            title = title,
            description = message,
            color = color or 8847615,
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }), {['Content-Type'] = 'application/json'})
end

local function GetIdentifiers(source)
    local identifiers = {}
    for i = 0, GetNumPlayerIdentifiers(source) - 1 do
        local id = GetPlayerIdentifier(source, i)
        local prefix = string.match(id, "([^:]+):")
        if prefix then
            identifiers[prefix] = id
        end
    end
    return identifiers
end

-- ====================================
-- DISCORD API FUNCTIONS
-- ====================================

local function GetDiscordId(source)
    local identifiers = GetIdentifiers(source)
    return identifiers.discord and identifiers.discord:gsub("discord:", "")
end

local function GetDiscordRoles(discordId, callback)
    if not Config.BotToken or Config.BotToken == "YOUR_BOT_TOKEN_HERE" then
        Log(2, "Discord bot token not configured!")
        callback({})
        return
    end
    
    local endpoint = string.format("https://discord.com/api/v10/guilds/%s/members/%s", Config.GuildId, discordId)
    
    PerformHttpRequest(endpoint, function(statusCode, response, headers)
        if statusCode == 200 then
            local data = json.decode(response)
            callback(data.roles or {})
        else
            Log(2, "Failed to fetch Discord roles for %s: Status %d", discordId, statusCode)
            callback({})
        end
    end, 'GET', '', {
        ['Authorization'] = 'Bot ' .. Config.BotToken,
        ['Content-Type'] = 'application/json'
    })
end

local function IsInDiscord(discordId, callback)
    if not discordId then
        callback(false)
        return
    end
    
    GetDiscordRoles(discordId, function(roles)
        callback(roles ~= nil)
    end)
end

-- ====================================
-- PRIORITY SYSTEM
-- ====================================

local function GetPlayerPriority(source, callback)
    local discordId = GetDiscordId(source)
    
    if not discordId then
        callback({
            name = "No Discord",
            power = 0,
            reservedSlots = false,
            bypassQueue = false
        })
        return
    end
    
    GetDiscordRoles(discordId, function(playerRoles)
        local highestPriority = {
            name = "Regular",
            power = 0,
            reservedSlots = false,
            bypassQueue = false
        }
        
        for _, priority in ipairs(Config.Priorities) do
            for _, roleId in ipairs(priority.roles) do
                for _, playerRole in ipairs(playerRoles) do
                    if playerRole == roleId then
                        if priority.power > highestPriority.power then
                            highestPriority = priority
                        end
                    end
                end
            end
        end
        
        callback(highestPriority)
    end)
end

-- ====================================
-- WHITELIST SYSTEM
-- ====================================

local function IsWhitelisted(source, callback)
    if not Config.EnableWhitelist then
        callback(true, nil)
        return
    end
    
    local identifiers = GetIdentifiers(source)
    
    -- Check license whitelist
    if Config.WhitelistMethods.license then
        if not identifiers.license then
            callback(false, "No license found")
            return
        end
        
        local found = false
        for _, license in ipairs(Config.WhitelistedLicenses) do
            if license == identifiers.license then
                found = true
                break
            end
        end
        
        if not found then
            callback(false, "License not whitelisted")
            return
        end
    end
    
    -- Check ace permissions
    if Config.WhitelistMethods.ace then
        if not IsPlayerAceAllowed(source, "as.whitelist") then
            callback(false, "No ace permission")
            return
        end
    end
    
    -- Check Discord whitelist
    if Config.WhitelistMethods.discord then
        local discordId = GetDiscordId(source)
        
        if not discordId then
            callback(false, "No Discord linked")
            return
        end
        
        GetDiscordRoles(discordId, function(roles)
            if not roles or #roles == 0 then
                callback(false, "Not in Discord server")
                return
            end
            
            if Config.WhitelistRole and Config.WhitelistRole ~= "WHITELIST_ROLE_ID" then
                local hasRole = false
                for _, role in ipairs(roles) do
                    if role == Config.WhitelistRole then
                        hasRole = true
                        break
                    end
                end
                
                if not hasRole then
                    callback(false, "Missing whitelist role")
                    return
                end
            end
            
            callback(true, nil)
        end)
        return
    end
    
    callback(true, nil)
end

-- ====================================
-- QUEUE MANAGEMENT
-- ====================================

local function GetPlayerCount()
    local count = 0
    local players = GetPlayers()
    
    for _, playerId in ipairs(players) do
        if GetPlayerEndpoint(playerId) then
            count = count + 1
        end
    end
    
    return count
end

local function CanJoinServer(priority)
    local playerCount = GetPlayerCount()
    local maxPlayers = GetConvarInt('sv_maxclients', 32)
    
    -- Bypass queue users can always join
    if priority.bypassQueue then
        return true
    end
    
    -- Check regular slots
    if playerCount < maxPlayers then
        return true
    end
    
    -- Check reserved slots
    if priority.reservedSlots and playerCount < (maxPlayers + Config.ReservedSlots) then
        return true
    end
    
    return false
end

local function AddToQueue(ids, deferrals, priority)
    table.insert(queue, {
        ids = ids,
        deferrals = deferrals,
        priority = priority,
        joinTime = os.time(),
        source = ids.source
    })
    
    -- Sort queue by priority
    table.sort(queue, function(a, b)
        return a.priority.power > b.priority.power
    end)
    
    Log(3, "Player added to queue: %s (Priority: %s, Power: %d)", GetPlayerName(ids.source), priority.name, priority.power)
end

local function RemoveFromQueue(ids)
    for i, player in ipairs(queue) do
        if player.ids.license == ids.license then
            table.remove(queue, i)
            Log(3, "Player removed from queue: %s", ids.license)
            return true
        end
    end
    return false
end

local function GetQueuePosition(ids)
    for i, player in ipairs(queue) do
        if player.ids.license == ids.license then
            return i
        end
    end
    return 0
end

local function UpdateQueuePositions()
    for i, player in ipairs(queue) do
        if player.deferrals then
            local position = i
            local total = #queue
            local priority = player.priority.name
            local playerCount = GetPlayerCount()
            
            local message = string.format(Config.Messages.inQueue, position, total, priority)
            message = message .. "\n" .. string.format(Config.Messages.serverFull, playerCount, GetConvarInt('sv_maxclients', 32))
            
            -- Calculate estimated wait time
            if Config.AdaptiveQueue.enabled then
                local interval = Config.AdaptiveQueue.baseInterval / 1000
                local processRate = Config.AdaptiveQueue.processPerInterval
                local estimatedMinutes = math.ceil((position / processRate) * (interval / 60))
                message = message .. "\n" .. string.format(Config.Messages.estimatedTime, estimatedMinutes)
            end
            
            player.deferrals.update(message)
        end
    end
end

-- ====================================
-- QUEUE PROCESSING
-- ====================================

local function ProcessQueue()
    if #queue == 0 then return end
    
    local processCount = Config.AdaptiveQueue.processPerInterval
    
    -- Adaptive processing
    if Config.AdaptiveQueue.adaptiveProcessing and #queue > Config.AdaptiveQueue.queueThreshold then
        processCount = processCount + Config.AdaptiveQueue.extraPlayers
    end
    
    local processed = 0
    local i = 1
    
    while i <= #queue and processed < processCount do
        local player = queue[i]
        
        if CanJoinServer(player.priority) then
            player.deferrals.update(Config.Messages.joiningServer)
            Wait(500)
            player.deferrals.done()
            
            table.remove(queue, i)
            processed = processed + 1
            
            Log(3, "Player processed from queue: %s", player.ids.license)
            
            if Config.Logging.logJoins then
                LogDiscord("Player Joined", string.format("**Priority:** %s\n**Queue Position:** %d", player.priority.name, i), 3066993)
            end
        else
            i = i + 1
        end
    end
    
    if processed > 0 then
        UpdateQueuePositions()
    end
end

-- Start queue processor
CreateThread(function()
    while true do
        local interval = Config.AdaptiveQueue.enabled and Config.AdaptiveQueue.baseInterval or 5000
        
        -- Faster processing when server is less full
        if Config.AdaptiveQueue.enabled then
            local playerCount = GetPlayerCount()
            local fillPercent = playerCount / GetConvarInt('sv_maxclients', 32)
            
            if fillPercent < 0.5 then
                interval = Config.AdaptiveQueue.minInterval
            end
        end
        
        Wait(interval)
        ProcessQueue()
    end
end)

-- Update queue positions periodically
CreateThread(function()
    while true do
        Wait(Config.UpdateInterval)
        UpdateQueuePositions()
    end
end)

-- ====================================
-- GRACE PERIOD SYSTEM
-- ====================================

local function AddToGraceList(ids)
    if not Config.AllowReconnect then return end
    
    graceList[ids.license] = {
        time = os.time(),
        priority = playerPriorities[ids.license]
    }
    
    Log(4, "Added to grace list: %s", ids.license)
end

local function IsInGracePeriod(ids)
    if not Config.AllowReconnect then return false end
    
    local grace = graceList[ids.license]
    if not grace then return false end
    
    local elapsed = os.time() - grace.time
    return elapsed <= Config.ReconnectGracePeriod
end

-- Clean up grace list
CreateThread(function()
    while true do
        Wait(Config.GraceCleanupInterval * 1000)
        
        for license, grace in pairs(graceList) do
            if os.time() - grace.time > Config.ReconnectGracePeriod then
                graceList[license] = nil
                Log(4, "Removed from grace list: %s", license)
            end
        end
    end
end)

-- ====================================
-- RATE LIMITING
-- ====================================

local function CheckRateLimit(source)
    if not Config.RateLimit.enabled then return true end
    
    local endpoint = GetPlayerEndpoint(source)
    if not endpoint then return true end
    
    local ip = endpoint:match("([^:]+)")
    local now = os.time()
    
    if not rateLimit[ip] then
        rateLimit[ip] = {attempts = 1, firstAttempt = now}
        return true
    end
    
    local data = rateLimit[ip]
    
    -- Reset if timeframe expired
    if now - data.firstAttempt > Config.RateLimit.timeframe then
        rateLimit[ip] = {attempts = 1, firstAttempt = now}
        return true
    end
    
    -- Check if exceeded
    if data.attempts >= Config.RateLimit.maxAttempts then
        if now - data.firstAttempt < Config.RateLimit.cooldown then
            return false
        else
            rateLimit[ip] = {attempts = 1, firstAttempt = now}
            return true
        end
    end
    
    data.attempts = data.attempts + 1
    return true
end

-- ====================================
-- CONNECTION HANDLER
-- ====================================

AddEventHandler('playerConnecting', function(playerName, setKickReason, deferrals)
    local source = source
    deferrals.defer()
    
    -- Rate limiting
    if not CheckRateLimit(source) then
        deferrals.done(string.format("⏰ Too many connection attempts. Please wait %d seconds.", Config.RateLimit.cooldown))
        Log(2, "Rate limited connection from: %s", GetPlayerEndpoint(source))
        return
    end
    
    Wait(100)
    deferrals.update(Config.Messages.connecting)
    
    local ids = GetIdentifiers(source)
    ids.source = source
    ids.name = GetPlayerName(source)
    
    if not ids.license then
        deferrals.done("❌ No license identifier found. Please restart FiveM.")
        return
    end
    
    -- Check whitelist
    IsWhitelisted(source, function(whitelisted, reason)
        if not whitelisted then
            local message = Config.Messages.noWhitelist
            if reason == "Not in Discord server" then
                message = Config.Messages.noDiscord
            elseif reason == "Missing whitelist role" then
                message = string.format(Config.Messages.noRole, "Whitelist Role")
            end
            
            deferrals.done(message)
            Log(2, "Whitelist failed for %s: %s", ids.name, reason or "Unknown")
            return
        end
        
        -- Check priority
        deferrals.update(Config.Messages.checkingPriority)
        
        GetPlayerPriority(source, function(priority)
            playerPriorities[ids.license] = priority
            
            -- Check grace period
            if IsInGracePeriod(ids) then
                deferrals.update(Config.Messages.reconnecting)
                Wait(1000)
                deferrals.done()
                Log(3, "Reconnecting player (grace period): %s", ids.name)
                return
            end
            
            -- Bypass queue
            if priority.bypassQueue then
                deferrals.update(Config.Messages.bypassing)
                Wait(1000)
                deferrals.done()
                
                Log(3, "Player bypassed queue: %s (Priority: %s)", ids.name, priority.name)
                
                if Config.Logging.logPriority then
                    LogDiscord("Priority Join", string.format("**Player:** %s\n**Priority:** %s\n**Power:** %d", ids.name, priority.name, priority.power), 15844367)
                end
                return
            end
            
            -- Check if can join directly
            if CanJoinServer(priority) then
                if priority.reservedSlots then
                    deferrals.update(Config.Messages.reservedSlot)
                else
                    deferrals.update(Config.Messages.joiningServer)
                end
                Wait(1000)
                deferrals.done()
                
                Log(3, "Player joined directly: %s (Priority: %s)", ids.name, priority.name)
                return
            end
            
            -- Add to queue
            if not Config.EnableQueue then
                deferrals.done("🔒 Server is full!")
                return
            end
            
            AddToQueue(ids, deferrals, priority)
        end)
    end)
end)

-- ====================================
-- PLAYER DROP HANDLER
-- ====================================

AddEventHandler('playerDropped', function(reason)
    local source = source
    local ids = GetIdentifiers(source)
    
    if ids.license then
        -- Add to grace list
        AddToGraceList(ids)
        
        -- Remove from queue if present
        RemoveFromQueue(ids)
        
        if Config.Logging.logLeaves then
            LogDiscord("Player Left", string.format("**Player:** %s\n**Reason:** %s", GetPlayerName(source), reason), 15158332)
        end
    end
end)

-- ====================================
-- EXPORTS
-- ====================================

-- Get queue information
exports('GetQueueInfo', function()
    return {
        count = #queue,
        players = GetPlayerCount(),
        max = GetConvarInt('sv_maxclients', 32),
        reserved = Config.ReservedSlots
    }
end)

-- Get player priority
exports('GetPlayerPriority', function(source)
    local ids = GetIdentifiers(source)
    return playerPriorities[ids.license]
end)

-- Add player to whitelist (if external management enabled)
exports('AddToWhitelist', function(license)
    if not Config.AllowExternalWhitelist then return false end
    
    table.insert(Config.WhitelistedLicenses, license)
    Log(3, "Added to whitelist: %s", license)
    return true
end)

-- Remove player from whitelist
exports('RemoveFromWhitelist', function(license)
    if not Config.AllowExternalWhitelist then return false end
    
    for i, wlLicense in ipairs(Config.WhitelistedLicenses) do
        if wlLicense == license then
            table.remove(Config.WhitelistedLicenses, i)
            Log(3, "Removed from whitelist: %s", license)
            return true
        end
    end
    return false
end)

-- ====================================
-- COMMANDS
-- ====================================

RegisterCommand('queue', function(source, args)
    if source == 0 then
        print(string.format("Queue: %d players | Server: %d/%d", #queue, GetPlayerCount(), GetConvarInt('sv_maxclients', 32)))
    else
        if IsPlayerAceAllowed(source, 'as.admin') then
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^5[Queue]", string.format("^7Queue: %d players | Server: %d/%d", #queue, GetPlayerCount(), GetConvarInt('sv_maxclients', 32))}
            })
        end
    end
end, true)

-- ====================================
-- STARTUP
-- ====================================

CreateThread(function()
    Log(3, "=================================")
    Log(3, "AS Discord Queue System Started")
    Log(3, "Max Players: %d + %d Reserved", GetConvarInt('sv_maxclients', 32), Config.ReservedSlots)
    Log(3, "Queue: %s | Whitelist: %s", Config.EnableQueue and "Enabled" or "Disabled", Config.EnableWhitelist and "Enabled" or "Disabled")
    Log(3, "Priority Tiers: %d", #Config.Priorities)
    Log(3, "=================================")
end)
