-- AS Framework Integration
local AS = nil
if Config.Framework == 'as' then
    AS = exports['as-core']:GetCoreObject()
end

local phoneOpen = false
local battery = 100
local isCharging = false
local currentCall = nil
local messages = {}
local contacts = {}
local photos = {}

-- Helper Functions
local function GetFrameworkObject()
    if Config.Framework == 'as' then
        return AS
    elseif Config.Framework == 'qb' then
        return exports['qb-core']:GetCoreObject()
    elseif Config.Framework == 'esx' then
        return exports['es_extended']:getSharedObject()
    elseif Config.Framework == 'ox' then
        return require '@ox_core/lib/init'
    end
    return nil
end

local function Notify(message, type)
    type = type or 'info'
    
    if Config.Framework == 'as' and AS then
        AS.Notify(message, type)
    elseif Config.Framework == 'qb' then
        local QBCore = GetFrameworkObject()
        QBCore.Functions.Notify(message, type)
    elseif Config.Framework == 'esx' then
        local ESX = GetFrameworkObject()
        ESX.ShowNotification(message)
    elseif Config.Framework == 'ox' then
        lib.notify({
            title = 'Phone',
            description = message,
            type = type
        })
    else
        -- Fallback notification
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostTicker(false, true)
    end
end

local function HasPhoneItem()
    if not Config.RequireItem then return true end
    
    if Config.Inventory == 'ox_inventory' then
        local count = exports.ox_inventory:Search('count', Config.PhoneItem)
        return count > 0
    elseif Config.Inventory == 'as-inventory' then
        return exports['as-inventory']:HasItem(Config.PhoneItem)
    elseif Config.Inventory == 'qb-inventory' then
        local QBCore = GetFrameworkObject()
        local Player = QBCore.Functions.GetPlayerData()
        for _, item in pairs(Player.items) do
            if item.name == Config.PhoneItem then
                return true
            end
        end
        return false
    end
    
    return true
end

local function GetPlayerData()
    if Config.Framework == 'as' and AS then
        return AS.Client.GetPlayerData()
    elseif Config.Framework == 'qb' then
        local QBCore = GetFrameworkObject()
        return QBCore.Functions.GetPlayerData()
    elseif Config.Framework == 'esx' then
        local ESX = GetFrameworkObject()
        return ESX.GetPlayerData()
    elseif Config.Framework == 'ox' then
        local player = Ox.GetPlayer()
        return player
    end
    return {}
end

-- Phone Functions
function OpenPhone()
    if phoneOpen then return end
    
    if not HasPhoneItem() then
        Notify(Config.Locales[Config.Locale]['no_phone'], 'error')
        return
    end
    
    phoneOpen = true
    
    -- Play animation
    RequestAnimDict(Config.PhoneAnimation.dict)
    while not HasAnimDictLoaded(Config.PhoneAnimation.dict) do
        Wait(10)
    end
    
    TaskPlayAnim(PlayerPedId(), Config.PhoneAnimation.dict, Config.PhoneAnimation.anim, 8.0, -8.0, -1, Config.PhoneAnimation.flag, 0, false, false, false)
    
    -- Open NUI
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        data = {
            battery = battery,
            isCharging = isCharging,
            playerData = GetPlayerData(),
            apps = Config.Apps,
            contacts = contacts,
            messages = messages,
            photos = photos
        }
    })
    
    Notify(Config.Locales[Config.Locale]['phone_opened'], 'success')
end

function ClosePhone()
    if not phoneOpen then return end
    
    phoneOpen = false
    
    -- Stop animation
    ClearPedTasks(PlayerPedId())
    
    -- Close NUI
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'close'
    })
    
    Notify(Config.Locales[Config.Locale]['phone_closed'], 'info')
end

-- NUI Callbacks
RegisterNUICallback('closePhone', function(data, cb)
    ClosePhone()
    cb('ok')
end)

RegisterNUICallback('makeCall', function(data, cb)
    TriggerServerEvent('as-phone:server:makeCall', data.number)
    cb('ok')
end)

RegisterNUICallback('endCall', function(data, cb)
    TriggerServerEvent('as-phone:server:endCall')
    currentCall = nil
    cb('ok')
end)

RegisterNUICallback('sendMessage', function(data, cb)
    TriggerServerEvent('as-phone:server:sendMessage', data.number, data.message)
    cb('ok')
end)

RegisterNUICallback('takePhoto', function(data, cb)
    -- Trigger screenshot
    exports['screenshot-basic']:requestScreenshotUpload(Config.Webhooks.photos, 'files[]', function(data)
        local image = json.decode(data)
        if image and image.attachments and image.attachments[1] and image.attachments[1].proxy_url then
            local photoUrl = image.attachments[1].proxy_url
            table.insert(photos, {
                url = photoUrl,
                timestamp = os.time()
            })
            
            SendNUIMessage({
                action = 'photoTaken',
                url = photoUrl
            })
            
            Notify(Config.Locales[Config.Locale]['photo_taken'], 'success')
        end
    end)
    cb('ok')
end)

RegisterNUICallback('saveNote', function(data, cb)
    TriggerServerEvent('as-phone:server:saveNote', data.title, data.content)
    cb('ok')
end)

RegisterNUICallback('deleteNote', function(data, cb)
    TriggerServerEvent('as-phone:server:deleteNote', data.id)
    cb('ok')
end)

RegisterNUICallback('addContact', function(data, cb)
    TriggerServerEvent('as-phone:server:addContact', data)
    cb('ok')
end)

RegisterNUICallback('deleteContact', function(data, cb)
    TriggerServerEvent('as-phone:server:deleteContact', data.id)
    cb('ok')
end)

-- Server Events
RegisterNetEvent('as-phone:client:incomingCall', function(callerData)
    if phoneOpen then
        SendNUIMessage({
            action = 'incomingCall',
            data = callerData
        })
    else
        -- Show dynamic island notification
        SendNUIMessage({
            action = 'dynamicIslandNotification',
            type = 'call',
            data = callerData
        })
    end
    
    Notify(string.format(Config.Locales[Config.Locale]['call_incoming'], callerData.name or callerData.number), 'info')
end)

RegisterNetEvent('as-phone:client:receiveMessage', function(messageData)
    table.insert(messages, messageData)
    
    SendNUIMessage({
        action = 'newMessage',
        data = messageData
    })
    
    if Config.DynamicIslandNotifications.messages then
        SendNUIMessage({
            action = 'dynamicIslandNotification',
            type = 'message',
            data = messageData
        })
    end
    
    Notify(string.format(Config.Locales[Config.Locale]['message_received'], messageData.sender), 'info')
end)

RegisterNetEvent('as-phone:client:updateContacts', function(contactList)
    contacts = contactList
    SendNUIMessage({
        action = 'updateContacts',
        data = contacts
    })
end)

RegisterNetEvent('as-phone:client:updateMessages', function(messageList)
    messages = messageList
    SendNUIMessage({
        action = 'updateMessages',
        data = messages
    })
end)

-- Battery System
CreateThread(function()
    if not Config.Battery.enabled then return end
    
    while true do
        Wait(60000) -- Every minute
        
        if phoneOpen and not isCharging then
            battery = math.max(0, battery - Config.Battery.drainRate)
            
            SendNUIMessage({
                action = 'updateBattery',
                battery = battery,
                isCharging = isCharging
            })
            
            if battery <= Config.Battery.lowBatteryThreshold and battery > 0 then
                Notify(string.format(Config.Locales[Config.Locale]['battery_low'], battery), 'warning')
            elseif battery == 0 then
                Notify(Config.Locales[Config.Locale]['battery_dead'], 'error')
                ClosePhone()
            end
        elseif isCharging and battery < 100 then
            battery = math.min(100, battery + Config.Battery.chargeRate)
            
            SendNUIMessage({
                action = 'updateBattery',
                battery = battery,
                isCharging = isCharging
            })
        end
    end
end)

-- Key Mapping
RegisterKeyMapping(Config.Command, 'Open Phone', 'keyboard', Config.OpenKey)

-- Commands
if Config.EnableCommand then
    RegisterCommand(Config.Command, function()
        if phoneOpen then
            ClosePhone()
        else
            OpenPhone()
        end
    end, false)
end

-- Admin Commands
RegisterCommand('givephone', function(source, args)
    if Config.Inventory == 'ox_inventory' then
        exports.ox_inventory:AddItem(source, Config.PhoneItem, 1)
    end
end, true)

RegisterCommand('setbattery', function(source, args)
    battery = tonumber(args[1]) or 100
    Notify('Battery set to ' .. battery .. '%', 'success')
end, true)

-- Exports
exports('OpenPhone', OpenPhone)
exports('ClosePhone', ClosePhone)
exports('IsPhoneOpen', function() return phoneOpen end)
exports('GetBattery', function() return battery end)
