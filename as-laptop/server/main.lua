-- ========================================
-- AS Laptop - Server Script
-- OX Inventory Integration
-- ========================================

local AS = nil
if GetResourceState('as-core') == 'started' then
    AS = exports['as-core']:GetCoreObject()
end

local playerEmails = {}
local playerNotes = {}

-- ========================================
-- Utility Functions
-- ========================================

local function GetPlayer(source)
    if Config.Framework == 'as' then
        -- AS Framework
        if AS then
            return AS.Server.GetPlayer(source)
        end
    elseif Config.Framework == 'ox' then
        return exports.ox_core:GetPlayer(source)
    elseif Config.Framework == 'qb' then
        return exports['qb-core']:GetPlayer(source)
    elseif Config.Framework == 'esx' then
        return exports['es_extended']:getSharedObject().GetPlayerFromId(source)
    end
    return nil
end

local function GetPlayerMoney(source)
    local player = GetPlayer(source)
    if not player then return 0 end
    
    if Config.Framework == 'as' then
        return player.getMoney('cash') or 0
    elseif Config.Framework == 'ox' then
        return player.getAccount('money') or 0
    elseif Config.Framework == 'qb' then
        return player.PlayerData.money.cash or 0
    elseif Config.Framework == 'esx' then
        return player.getMoney() or 0
    end
    return 0
end

local function RemoveMoney(source, amount)
    local player = GetPlayer(source)
    if not player then return false end
    
    if Config.Framework == 'as' then
        return player.removeMoney('cash', amount)
    elseif Config.Framework == 'ox' then
        return player.removeAccount('money', amount)
    elseif Config.Framework == 'qb' then
        return player.Functions.RemoveMoney('cash', amount)
    elseif Config.Framework == 'esx' then
        player.removeMoney(amount)
        return true
    end
    return false
end

local function AddItem(source, item, count)
    if Config.Inventory == 'ox_inventory' then
        return exports.ox_inventory:AddItem(source, item, count)
    elseif Config.Inventory == 'as-inventory' then
        local player = GetPlayer(source)
        if player then
            return player.addItem(item, count)
        end
    elseif Config.Inventory == 'qb-inventory' then
        local player = GetPlayer(source)
        if player then
            return player.Functions.AddItem(item, count)
        end
    elseif Config.Inventory == 'qs-inventory' then
        return exports['qs-inventory']:AddItem(source, item, count)
    end
    return false
end

local function GetIdentifier(source)
    local player = GetPlayer(source)
    if not player then return nil end
    
    if Config.Framework == 'as' then
        return player.citizenid or player.identifier
    elseif Config.Framework == 'ox' then
        return player.identifier
    elseif Config.Framework == 'qb' then
        return player.PlayerData.citizenid
    elseif Config.Framework == 'esx' then
        return player.identifier
    end
    return nil
end

local function L(key, ...)
    local locale = Config.Locales[Config.Locale] or Config.Locales['en']
    local text = locale[key] or key
    if ... then
        text = string.format(text, ...)
    end
    return text
end

local function Log(action, message, source)
    if not Config.Admin.EnableLogging then return end
    
    local playerName = GetPlayerName(source) or 'Unknown'
    local identifier = GetIdentifier(source) or 'Unknown'
    
    print(string.format('[AS-Laptop] [%s] %s - Player: %s (%s)', action, message, playerName, identifier))
    
    -- Webhook logging
    if Config.Webhooks.Enabled then
        local webhook = nil
        if action == 'BLACKMARKET' and Config.Webhooks.BlackmarketPurchase ~= '' then
            webhook = Config.Webhooks.BlackmarketPurchase
        elseif action == 'EMAIL' and Config.Webhooks.EmailSent ~= '' then
            webhook = Config.Webhooks.EmailSent
        elseif action == 'LAPTOP' and Config.Webhooks.LaptopOpened ~= '' then
            webhook = Config.Webhooks.LaptopOpened
        end
        
        if webhook then
            PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({
                embeds = {{
                    title = action,
                    description = message,
                    color = 3447003,
                    fields = {
                        { name = 'Player', value = playerName, inline = true },
                        { name = 'Identifier', value = identifier, inline = true },
                    },
                    timestamp = os.date('!%Y-%m-%dT%H:%M:%S')
                }}
            }), { ['Content-Type'] = 'application/json' })
        end
    end
end

-- ========================================
-- Blackmarket
-- ========================================

RegisterNetEvent('as-laptop:getBlackmarketItems', function()
    local src = source
    
    if not Config.Blackmarket.Enabled then
        TriggerClientEvent('as-laptop:notify', src, 'Error', 'Blackmarket is disabled', 'error')
        return
    end
    
    -- Check if encrypted laptop is required
    if Config.Blackmarket.RequireEncryptedLaptop then
        if Config.Inventory == 'ox_inventory' then
            local count = exports.ox_inventory:Search(src, 'count', Config.Blackmarket.EncryptedLaptopItem)
            if count == 0 then
                TriggerClientEvent('as-laptop:notify', src, 'Access Denied', 'You need an encrypted laptop to access the dark market', 'error')
                return
            end
        end
    end
    
    TriggerClientEvent('as-laptop:receiveBlackmarketItems', src, Config.Blackmarket.Items)
end)

RegisterNetEvent('as-laptop:purchaseItem', function(itemName, price)
    local src = source
    
    if not Config.Blackmarket.Enabled then return end
    
    -- Find item in config
    local itemData = nil
    for _, item in ipairs(Config.Blackmarket.Items) do
        if item.item == itemName then
            itemData = item
            break
        end
    end
    
    if not itemData then
        TriggerClientEvent('as-laptop:purchaseResult', src, false, 'Item not found', 0)
        return
    end
    
    -- Check if player has enough money
    local playerMoney = GetPlayerMoney(src)
    if playerMoney < price then
        TriggerClientEvent('as-laptop:purchaseResult', src, false, L('insufficient_funds'), playerMoney)
        return
    end
    
    -- Remove money
    if not RemoveMoney(src, price) then
        TriggerClientEvent('as-laptop:purchaseResult', src, false, 'Failed to process payment', playerMoney)
        return
    end
    
    -- Add item
    if not AddItem(src, itemName, 1) then
        -- Refund if item couldn't be added
        if Config.Framework == 'ox' then
            local player = GetPlayer(src)
            if player then
                player.addAccount('money', price)
            end
        end
        TriggerClientEvent('as-laptop:purchaseResult', src, false, 'Failed to receive item', playerMoney)
        return
    end
    
    -- Success
    local newBalance = GetPlayerMoney(src)
    TriggerClientEvent('as-laptop:purchaseResult', src, true, L('item_received', itemData.name), newBalance)
    
    -- Log purchase
    if Config.Admin.LogBlackmarketPurchases then
        Log('BLACKMARKET', string.format('Purchased %s for $%d', itemData.name, price), src)
    end
end)

-- ========================================
-- Email System
-- ========================================

RegisterNetEvent('as-laptop:getEmails', function()
    local src = source
    
    if not Config.Email.Enabled then return end
    
    local identifier = GetIdentifier(src)
    if not identifier then return end
    
    if not playerEmails[identifier] then
        playerEmails[identifier] = {}
    end
    
    TriggerClientEvent('as-laptop:receiveEmails', src, playerEmails[identifier])
end)

RegisterNetEvent('as-laptop:sendEmail', function(to, subject, message)
    local src = source
    
    if not Config.Email.Enabled then return end
    
    local identifier = GetIdentifier(src)
    if not identifier then return end
    
    local senderName = GetPlayerName(src)
    
    -- Create email object
    local email = {
        sender = senderName,
        to = to,
        subject = subject,
        message = message,
        date = os.date('%Y-%m-%d %H:%M:%S'),
        read = false
    }
    
    -- If sending to another player
    if Config.Email.AllowPlayerToPlayer then
        -- Find target player by name or ID
        local targetId = tonumber(to)
        if targetId then
            local targetIdentifier = GetIdentifier(targetId)
            if targetIdentifier then
                if not playerEmails[targetIdentifier] then
                    playerEmails[targetIdentifier] = {}
                end
                table.insert(playerEmails[targetIdentifier], email)
                
                -- Notify target if online
                TriggerClientEvent('as-laptop:notify', targetId, 'New Email', 'You have received a new email from ' .. senderName, 'info')
            end
        end
    end
    
    -- Add to sender's sent folder
    if not playerEmails[identifier] then
        playerEmails[identifier] = {}
    end
    
    TriggerClientEvent('as-laptop:emailSent', src)
    TriggerClientEvent('as-laptop:notify', src, 'Email Sent', L('email_sent'), 'success')
    
    -- Log
    if Config.Admin.LogEmailsSent then
        Log('EMAIL', string.format('Sent email to %s: %s', to, subject), src)
    end
end)

-- ========================================
-- Notes System
-- ========================================

RegisterNetEvent('as-laptop:getNotes', function()
    local src = source
    
    if not Config.Notes.Enabled then return end
    
    local identifier = GetIdentifier(src)
    if not identifier then return end
    
    if not playerNotes[identifier] then
        playerNotes[identifier] = {}
    end
    
    TriggerClientEvent('as-laptop:receiveNotes', src, playerNotes[identifier])
end)

RegisterNetEvent('as-laptop:saveNote', function(title, content)
    local src = source
    
    if not Config.Notes.Enabled then return end
    
    local identifier = GetIdentifier(src)
    if not identifier then return end
    
    -- Check max notes
    if not playerNotes[identifier] then
        playerNotes[identifier] = {}
    end
    
    if #playerNotes[identifier] >= Config.Notes.MaxNotesPerPlayer then
        TriggerClientEvent('as-laptop:notify', src, 'Error', 'Maximum notes limit reached', 'error')
        return
    end
    
    -- Check note length
    if #content > Config.Notes.MaxNoteLength then
        TriggerClientEvent('as-laptop:notify', src, 'Error', 'Note content too long', 'error')
        return
    end
    
    -- Create note
    local note = {
        title = title,
        content = content,
        date = os.date('%Y-%m-%d %H:%M:%S')
    }
    
    table.insert(playerNotes[identifier], note)
    
    TriggerClientEvent('as-laptop:noteSaved', src)
    TriggerClientEvent('as-laptop:notify', src, 'Note Saved', L('note_saved'), 'success')
end)

-- ========================================
-- Admin Commands
-- ========================================

RegisterCommand(Config.Admin.GiveLaptopCommand, function(source, args)
    if source == 0 then
        -- Console
        if args[1] then
            local targetId = tonumber(args[1])
            if targetId then
                AddItem(targetId, Config.LaptopItem, 1)
                print('[AS-Laptop] Gave laptop to player ' .. targetId)
            end
        end
        return
    end
    
    -- Check permission (framework-specific)
    local hasPermission = false
    if Config.Framework == 'as' then
        -- AS Framework - Check for admin job or ace permission
        if AS then
            local player = GetPlayer(source)
            if player then
                local job = player.job
                if job and (job.name == 'admin' or job.name == 'owner') then
                    hasPermission = true
                end
            end
        end
        -- Also check ACE permissions
        if IsPlayerAceAllowed(source, 'as.admin') or IsPlayerAceAllowed(source, 'command.givelaptop') then
            hasPermission = true
        end
    elseif Config.Framework == 'ox' then
        local player = GetPlayer(source)
        if player and player.getGroup() == Config.Admin.GiveLaptopPermission then
            hasPermission = true
        end
    elseif Config.Framework == 'qb' then
        local player = GetPlayer(source)
        if player and player.PlayerData.job.name == 'admin' then
            hasPermission = true
        end
    elseif Config.Framework == 'esx' then
        local player = GetPlayer(source)
        if player and player.getGroup() == Config.Admin.GiveLaptopPermission then
            hasPermission = true
        end
    end
    
    if not hasPermission then
        TriggerClientEvent('as-laptop:notify', source, 'Error', 'No permission', 'error')
        return
    end
    
    local targetId = tonumber(args[1]) or source
    AddItem(targetId, Config.LaptopItem, 1)
    TriggerClientEvent('as-laptop:notify', source, 'Success', 'Laptop given to player ' .. targetId, 'success')
end, false)

-- ========================================
-- Server Started
-- ========================================

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    print('^2[AS-Laptop]^7 Resource started successfully')
    print('^2[AS-Laptop]^7 Framework: ' .. Config.Framework)
    print('^2[AS-Laptop]^7 Inventory: ' .. Config.Inventory)
    
    -- Load AS Framework if available
    if Config.Framework == 'as' and GetResourceState('as-core') == 'started' then
        print('^2[AS-Laptop]^7 AS Framework detected and loaded')
    end
end)
