-- AS Framework Integration
local AS = nil
if Config.Framework == 'as' then
    AS = exports['as-core']:GetCoreObject()
end

local players = {}
local messages = {}
local contacts = {}
local notes = {}

-- Helper Functions
local function GetPlayer(source)
    if Config.Framework == 'as' and AS then
        return AS.GetPlayer(source)
    elseif Config.Framework == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()
        return QBCore.Functions.GetPlayer(source)
    elseif Config.Framework == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        return ESX.GetPlayerFromId(source)
    elseif Config.Framework == 'ox' then
        return Ox.GetPlayer(source)
    end
    return nil
end

local function GetPhoneNumber(source)
    local player = GetPlayer(source)
    if not player then return nil end
    
    if Config.Framework == 'as' and AS then
        return player.getPhoneNumber and player.getPhoneNumber() or tostring(player.source)
    elseif Config.Framework == 'qb' then
        return player.PlayerData.charinfo.phone
    elseif Config.Framework == 'esx' then
        return player.get('phoneNumber') or tostring(source)
    end
    
    return tostring(source)
end

-- Call System
RegisterNetEvent('as-phone:server:makeCall', function(targetNumber)
    local source = source
    local callerNumber = GetPhoneNumber(source)
    local callerPlayer = GetPlayer(source)
    
    if not callerPlayer then return end
    
    -- Find target player
    for _, playerId in ipairs(GetPlayers()) do
        local targetPhoneNumber = GetPhoneNumber(tonumber(playerId))
        
        if targetPhoneNumber == targetNumber then
            TriggerClientEvent('as-phone:client:incomingCall', tonumber(playerId), {
                number = callerNumber,
                name = GetPlayerName(source),
                source = source
            })
            
            TriggerClientEvent('as-phone:client:callConnecting', source, {
                number = targetNumber,
                name = GetPlayerName(tonumber(playerId))
            })
            
            break
        end
    end
end)

RegisterNetEvent('as-phone:server:endCall', function()
    local source = source
    -- Handle call end logic
end)

-- Message System
RegisterNetEvent('as-phone:server:sendMessage', function(targetNumber, message)
    local source = source
    local senderNumber = GetPhoneNumber(source)
    local senderName = GetPlayerName(source)
    
    -- Find target player
    for _, playerId in ipairs(GetPlayers()) do
        local targetPhoneNumber = GetPhoneNumber(tonumber(playerId))
        
        if targetPhoneNumber == targetNumber then
            local messageData = {
                sender = senderName,
                senderNumber = senderNumber,
                message = message,
                timestamp = os.time()
            }
            
            TriggerClientEvent('as-phone:client:receiveMessage', tonumber(playerId), messageData)
            
            -- Save message to database (implement your database logic here)
            -- MySQL.Async.execute('INSERT INTO phone_messages (sender, receiver, message, timestamp) VALUES (@sender, @receiver, @message, @timestamp)', {
            --     ['@sender'] = senderNumber,
            --     ['@receiver'] = targetNumber,
            --     ['@message'] = message,
            --     ['@timestamp'] = os.time()
            -- })
            
            -- Send confirmation to sender
            TriggerClientEvent('as-phone:client:messageSent', source, messageData)
            
            break
        end
    end
end)

-- Contacts System
RegisterNetEvent('as-phone:server:addContact', function(contactData)
    local source = source
    local phoneNumber = GetPhoneNumber(source)
    
    -- Save to database
    -- MySQL.Async.execute('INSERT INTO phone_contacts (phone_number, contact_name, contact_number, favorite) VALUES (@phone, @name, @number, @favorite)', {
    --     ['@phone'] = phoneNumber,
    --     ['@name'] = contactData.name,
    --     ['@number'] = contactData.number,
    --     ['@favorite'] = contactData.favorite or false
    -- })
    
    TriggerClientEvent('as-phone:client:contactAdded', source, contactData)
end)

RegisterNetEvent('as-phone:server:deleteContact', function(contactId)
    local source = source
    
    -- Delete from database
    -- MySQL.Async.execute('DELETE FROM phone_contacts WHERE id = @id', {
    --     ['@id'] = contactId
    -- })
    
    TriggerClientEvent('as-phone:client:contactDeleted', source, contactId)
end)

-- Notes System
RegisterNetEvent('as-phone:server:saveNote', function(title, content)
    local source = source
    local phoneNumber = GetPhoneNumber(source)
    
    local noteData = {
        title = title,
        content = content,
        timestamp = os.time()
    }
    
    -- Sync with laptop and tablet if integration enabled
    if Config.Integration.Laptop and Config.Integration.SyncNotes then
        TriggerEvent('as-laptop:server:syncNote', source, noteData)
    end
    
    if Config.Integration.Tablet and Config.Integration.SyncNotes then
        TriggerEvent('as-tablet:server:syncNote', source, noteData)
    end
    
    TriggerClientEvent('as-phone:client:noteSaved', source, noteData)
end)

RegisterNetEvent('as-phone:server:deleteNote', function(noteId)
    local source = source
    
    TriggerClientEvent('as-phone:client:noteDeleted', source, noteId)
end)

-- Admin Commands
RegisterCommand('phoneadmin', function(source, args, rawCommand)
    local player = GetPlayer(source)
    if not player then return end
    
    -- Check admin permissions
    -- Add your admin check here
    
    if args[1] == 'give' then
        local targetId = tonumber(args[2])
        if targetId then
            -- Give phone to player
        end
    elseif args[1] == 'setbattery' then
        local battery = tonumber(args[2]) or 100
        TriggerClientEvent('as-phone:client:setBattery', source, battery)
    end
end, true)

-- Integration Events
RegisterNetEvent('as-laptop:server:syncToPhone', function(source, data)
    if Config.Integration.Laptop then
        TriggerClientEvent('as-phone:client:syncFromLaptop', source, data)
    end
end)

RegisterNetEvent('as-tablet:server:syncToPhone', function(source, data)
    if Config.Integration.Tablet then
        TriggerClientEvent('as-phone:client:syncFromTablet', source, data)
    end
end)

-- Exports
exports('GetPhoneNumber', GetPhoneNumber)
