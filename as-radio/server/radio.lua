local radioChannels = {} -- {[frequency] = {players}}

-- Player connects to frequency
RegisterNetEvent('as-radio:server:connectFrequency', function(frequency)
    local src = source
    local Player = exports['as-core']:GetPlayer(src)
    
    if not Player then return end
    
    -- Check if frequency is valid
    if frequency < Config.PublicFrequencyRange.min or frequency > 999.9 then
        TriggerClientEvent('as-core:Notify', src, 'Invalid frequency range', 'error')
        return
    end
    
    -- Check if frequency is restricted
    local allowed = true
    local playerJob = Player.job.name
    
    for _, restricted in ipairs(Config.RestrictedFrequencies) do
        if frequency >= restricted.min and frequency <= restricted.max then
            -- Check if player has required job
            allowed = false
            for _, job in ipairs(restricted.jobs) do
                if playerJob == job then
                    allowed = true
                    break
                end
            end
            
            if not allowed then
                break
            end
        end
    end
    
    if not allowed then
        TriggerClientEvent('as-core:Notify', src, 'This frequency is restricted', 'error')
        TriggerClientEvent('as-radio:client:connectFrequency', src, frequency, false)
        return
    end
    
    -- Remove player from old channel
    for freq, players in pairs(radioChannels) do
        for i, playerId in ipairs(players) do
            if playerId == src then
                table.remove(radioChannels[freq], i)
                
                -- Update other players in old channel
                if #radioChannels[freq] > 0 then
                    local users = GetChannelUsers(freq)
                    for _, pid in ipairs(radioChannels[freq]) do
                        TriggerClientEvent('as-radio:client:updateActiveUsers', pid, users)
                    end
                else
                    radioChannels[freq] = nil
                end
                break
            end
        end
    end
    
    -- Add player to new channel
    if not radioChannels[frequency] then
        radioChannels[frequency] = {}
    end
    
    table.insert(radioChannels[frequency], src)
    
    -- Get active users on this frequency
    local activeUsers = GetChannelUsers(frequency)
    
    -- Notify player
    TriggerClientEvent('as-radio:client:connectFrequency', src, frequency, true, activeUsers)
    
    -- Update all players on this frequency
    for _, playerId in ipairs(radioChannels[frequency]) do
        if playerId ~= src then
            TriggerClientEvent('as-radio:client:updateActiveUsers', playerId, activeUsers)
        end
    end
    
    -- Log
    if Config.Logging.enabled and Config.Logging.logChannelJoins then
        SendLog('Player ' .. Player.name .. ' joined frequency ' .. frequency)
    end
end)

-- Player leaves frequency
RegisterNetEvent('as-radio:server:leaveFrequency', function(frequency)
    local src = source
    
    if not radioChannels[frequency] then return end
    
    -- Remove player
    for i, playerId in ipairs(radioChannels[frequency]) do
        if playerId == src then
            table.remove(radioChannels[frequency], i)
            break
        end
    end
    
    -- Update remaining players
    if #radioChannels[frequency] > 0 then
        local users = GetChannelUsers(frequency)
        for _, playerId in ipairs(radioChannels[frequency]) do
            TriggerClientEvent('as-radio:client:updateActiveUsers', playerId, users)
        end
    else
        radioChannels[frequency] = nil
    end
end)

-- Get users on a frequency
function GetChannelUsers(frequency)
    if not radioChannels[frequency] then return {} end
    
    local users = {}
    
    for _, playerId in ipairs(radioChannels[frequency]) do
        local Player = exports['as-core']:GetPlayer(playerId)
        if Player then
            table.insert(users, {
                id = playerId,
                name = Player.name,
                job = Player.job.label or Player.job.name
            })
        end
    end
    
    return users
end

-- Player disconnect cleanup
AddEventHandler('playerDropped', function()
    local src = source
    
    -- Remove from all channels
    for freq, players in pairs(radioChannels) do
        for i, playerId in ipairs(players) do
            if playerId == src then
                table.remove(radioChannels[freq], i)
                
                -- Update remaining players
                if #radioChannels[freq] > 0 then
                    local users = GetChannelUsers(freq)
                    for _, pid in ipairs(radioChannels[freq]) do
                        TriggerClientEvent('as-radio:client:updateActiveUsers', pid, users)
                    end
                else
                    radioChannels[freq] = nil
                end
                break
            end
        end
    end
end)

-- Discord logging
function SendLog(message)
    if not Config.Logging.enabled or Config.Logging.webhook == '' then return end
    
    PerformHttpRequest(Config.Logging.webhook, function(err, text, headers) end, 'POST', json.encode({
        username = 'AS Radio',
        content = message
    }), {['Content-Type'] = 'application/json'})
end

-- Export
exports('GetFrequencyUsers', GetChannelUsers)
