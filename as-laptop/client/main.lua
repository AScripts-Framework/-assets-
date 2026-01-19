-- ========================================
-- AS Laptop - Client Script
-- OX Inventory Integration
-- ========================================

local AS = nil
if GetResourceState('as-core') == 'started' then
    AS = exports['as-core']:GetCoreObject()
end

local laptopOpen = false
local laptopProp = nil
local laptopDict = "amb@world_human_seat_wall_tablet@female@base"
local laptopAnim = "base"

-- ========================================
-- Utility Functions
-- ========================================

local function GetPlayerMoney()
    local money = 0
    if Config.Framework == 'as' then
        -- AS Framework
        if AS then
            local player = AS.Client.GetPlayerData()
            if player and player.money then
                money = player.money.cash or 0
            end
        end
    elseif Config.Framework == 'ox' then
        -- OX Core
        local player = exports.ox_core:GetPlayer()
        if player then
            money = player.getAccount('money') or 0
        end
    elseif Config.Framework == 'qb' then
        -- QBCore
        local PlayerData = exports['qb-core']:GetPlayerData()
        if PlayerData and PlayerData.money then
            money = PlayerData.money.cash or 0
        end
    elseif Config.Framework == 'esx' then
        -- ESX
        local PlayerData = exports['es_extended']:getSharedObject().GetPlayerData()
        if PlayerData and PlayerData.money then
            money = PlayerData.money or 0
        end
    end
    return money
end

local function HasLaptopItem()
    if not Config.RequireItem then return true end
    
    if Config.Inventory == 'ox_inventory' then
        local count = exports.ox_inventory:Search('count', Config.LaptopItem)
        return count > 0
    elseif Config.Inventory == 'as-inventory' then
        if AS then
            local player = AS.Client.GetPlayerData()
            if player and player.hasItem then
                return player.hasItem(Config.LaptopItem)
            end
        end
    elseif Config.Inventory == 'qb-inventory' then
        local hasItem = exports['qb-inventory']:HasItem(Config.LaptopItem, 1)
        return hasItem
    elseif Config.Inventory == 'qs-inventory' then
        local hasItem = exports['qs-inventory']:HasItem(Config.LaptopItem, 1)
        return hasItem
    end
    
    return true
end

local function Notify(title, message, type)
    -- Try AS Framework first
    if Config.Framework == 'as' and AS then
        AS.Notify(message, type or 'info')\n        return
    end
    
    -- Fallback to NUI notification
    SendNUIMessage({
        action = "notification",
        title = title,
        message = message,
        type = type or 'info'
    })
end

local function L(key, ...)
    local locale = Config.Locales[Config.Locale] or Config.Locales['en']
    local text = locale[key] or key
    if ... then
        text = string.format(text, ...)
    end
    return text
end

-- ========================================
-- Main Functions
-- ========================================

function OpenLaptop()
    if laptopOpen then return end
    
    -- Check if player has laptop item
    if not HasLaptopItem() then
        Notify('Error', L('no_laptop'), 'error')
        return
    end
    
    laptopOpen = true
    
    if Config.EnableAnimations then
        -- Load animation
        RequestAnimDict(laptopDict)
        while not HasAnimDictLoaded(laptopDict) do
            Wait(100)
        end
        
        -- Play animation
        TaskPlayAnim(PlayerPedId(), laptopDict, laptopAnim, 8.0, 8.0, -1, 49, 0, false, false, false)
        
        -- Spawn prop
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        RequestModel(`prop_cs_tablet`)
        while not HasModelLoaded(`prop_cs_tablet`) do
            Wait(100)
        end
        
        laptopProp = CreateObject(`prop_cs_tablet`, coords.x, coords.y, coords.z, true, true, true)
        AttachEntityToEntity(laptopProp, ped, GetPedBoneIndex(ped, 28422), 0.0, 0.0, 0.03, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    end
    
    -- Open NUI
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open"
    })
    
    -- Send player money
    local money = GetPlayerMoney()
    SendNUIMessage({
        action = "updateMoney",
        money = money
    })
    
    -- Send config to NUI
    SendNUIMessage({
        action = "loadConfig",
        config = {
            enabledApps = Config.UI.EnabledApps,
            browser = Config.Browser,
            blackmarket = Config.Blackmarket,
        }
    })
    
    if Config.Admin.Debug then
        print('[AS-Laptop] Laptop opened')
    end
end

function CloseLaptop()
    if not laptopOpen then return end
    
    laptopOpen = false
    
    if Config.EnableAnimations then
        -- Stop animation
        ClearPedTasks(PlayerPedId())
        
        -- Delete prop
        if laptopProp then
            DeleteObject(laptopProp)
            laptopProp = nil
        end
    end
    
    -- Close NUI
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "close"
    })
    
    if Config.Admin.Debug then
        print('[AS-Laptop] Laptop closed')
    end
end

-- ========================================
-- NUI Callbacks
-- ========================================

-- Close laptop
RegisterNUICallback('closeLaptop', function(data, cb)
    CloseLaptop()
    cb('ok')
end)

-- Browser callbacks
RegisterNUICallback('browser:navigate', function(data, cb)
    if Config.Admin.Debug then
        print('[Laptop] Navigating to: ' .. data.url)
    end
    cb('ok')
end)

RegisterNUICallback('browser:search', function(data, cb)
    if Config.Admin.Debug then
        print('[Laptop] Searching for: ' .. data.query)
    end
    cb('ok')
end)

-- Blackmarket callbacks
RegisterNUICallback('blackmarket:getItems', function(data, cb)
    TriggerServerEvent('as-laptop:getBlackmarketItems')
    cb('ok')
end)

RegisterNUICallback('blackmarket:purchase', function(data, cb)
    TriggerServerEvent('as-laptop:purchaseItem', data.item, data.price)
    cb('ok')
end)

-- Email callbacks
RegisterNUICallback('email:getInbox', function(data, cb)
    TriggerServerEvent('as-laptop:getEmails')
    cb('ok')
end)

RegisterNUICallback('email:send', function(data, cb)
    TriggerServerEvent('as-laptop:sendEmail', data.to, data.subject, data.message)
    cb('ok')
end)

-- Notes callbacks
RegisterNUICallback('notes:get', function(data, cb)
    TriggerServerEvent('as-laptop:getNotes')
    cb('ok')
end)

RegisterNUICallback('notes:save', function(data, cb)
    TriggerServerEvent('as-laptop:saveNote', data.title, data.content)
    cb('ok')
end)

-- ========================================
-- Server Events
-- ========================================

RegisterNetEvent('as-laptop:receiveBlackmarketItems', function(items)
    SendNUIMessage({
        action = "loadBlackmarketItems",
        items = items
    })
end)

RegisterNetEvent('as-laptop:receiveEmails', function(emails)
    SendNUIMessage({
        action = "loadEmails",
        emails = emails
    })
end)

RegisterNetEvent('as-laptop:receiveNotes', function(notes)
    SendNUIMessage({
        action = "loadNotes",
        notes = notes
    })
end)

RegisterNetEvent('as-laptop:purchaseResult', function(success, message, newBalance)
    if success then
        SendNUIMessage({
            action = "purchaseSuccess",
            message = message,
            newBalance = newBalance
        })
        
        -- Update money display
        local money = GetPlayerMoney()
        SendNUIMessage({
            action = "updateMoney",
            money = money
        })
    else
        SendNUIMessage({
            action = "purchaseFailed",
            message = message
        })
    end
end)

RegisterNetEvent('as-laptop:emailSent', function()
    SendNUIMessage({
        action = "emailSent"
    })
end)

RegisterNetEvent('as-laptop:noteSaved', function()
    SendNUIMessage({
        action = "noteSaved"
    })
end)

RegisterNetEvent('as-laptop:notify', function(title, message, type)
    Notify(title, message, type)
end)

-- ========================================
-- Commands & Keybinds
-- ========================================

-- Keybind
if Config.OpenKey then
    RegisterCommand('+openlaptop', function()
        if not laptopOpen then
            OpenLaptop()
        else
            CloseLaptop()
        end
    end, false)
    
    RegisterCommand('-openlaptop', function() end, false)
    
    RegisterKeyMapping('+openlaptop', 'Open/Close Laptop', 'keyboard', Config.OpenKey)
end

-- Chat command
if Config.OpenCommand then
    RegisterCommand(Config.OpenCommand, function()
        if not laptopOpen then
            OpenLaptop()
        else
            CloseLaptop()
        end
    end, false)
end

-- ========================================
-- Death/Vehicle Checks
-- ========================================

CreateThread(function()
    while true do
        Wait(1000)
        
        if laptopOpen then
            local ped = PlayerPedId()
            
            -- Check if dead
            if Config.CloseOnDeath and IsEntityDead(ped) then
                CloseLaptop()
            end
            
            -- Check if in vehicle
            if Config.CloseInVehicle and IsPedInAnyVehicle(ped, false) then
                CloseLaptop()
            end
        end
    end
end)

-- ========================================
-- Exports
-- ========================================

exports('OpenLaptop', OpenLaptop)
exports('CloseLaptop', CloseLaptop)
exports('IsLaptopOpen', function() return laptopOpen end)

-- ========================================
-- AS-Target Integration
-- ========================================

if Config.UseTarget and GetResourceState('as-target') == 'started' then
    CreateThread(function()
        -- Wait for as-target to be ready
        Wait(1000)
        
        -- Add target options for laptop props
        exports['as-target']:AddTargetModel(Config.TargetModels, {
            options = {
                {
                    type = 'client',
                    event = 'as-laptop:client:useLaptop',
                    icon = 'fas fa-laptop',
                    label = 'Use Laptop',
                    canInteract = function(entity, distance, coords, name, bone)
                        return not laptopOpen
                    end
                }
            },
            distance = 2.5
        })
        
        if Config.Admin.Debug then
            print('[AS-Laptop] AS-Target integration loaded for ' .. #Config.TargetModels .. ' laptop models')
        end
    end)
end

-- Target event to open laptop
RegisterNetEvent('as-laptop:client:useLaptop', function()
    OpenLaptop()
end)

-- ========================================
-- Laptop Prop Locations (Optional)
-- ========================================

if Config.LaptopLocations and Config.LaptopLocations.Enabled then
    CreateThread(function()
        for i, location in ipairs(Config.LaptopLocations.Locations) do
            -- Create blip if enabled
            if location.blip then
                local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
                SetBlipSprite(blip, location.blip.sprite or 521)
                SetBlipDisplay(blip, 4)
                SetBlipScale(blip, location.blip.scale or 0.7)
                SetBlipColour(blip, location.blip.color or 3)
                SetBlipAsShortRange(blip, true)
                BeginTextCommandSetBlipName('STRING')
                AddTextComponentString(location.blip.label or 'Laptop')
                EndTextCommandSetBlipName(blip)
            end
            
            -- Add target zone if using target
            if Config.UseTarget and GetResourceState('as-target') == 'started' then
                exports['as-target']:AddBoxZone('laptop_location_' .. i, {
                    coords = location.coords,
                    size = vec3(1.0, 1.0, 1.0),
                    rotation = location.heading or 0.0,
                }, {
                    {
                        name = 'use_laptop_' .. i,
                        icon = 'fas fa-laptop',
                        label = 'Use Laptop',
                        onSelect = function()
                            OpenLaptop()
                        end
                    }
                })
            else
                -- Use draw text/marker for non-target
                CreateThread(function()
                    while true do
                        local sleep = 1000
                        local ped = PlayerPedId()
                        local coords = GetEntityCoords(ped)
                        local dist = #(coords - vector3(location.coords.x, location.coords.y, location.coords.z))
                        
                        if dist < 10.0 then
                            sleep = 0
                            DrawMarker(2, location.coords.x, location.coords.y, location.coords.z + 1.0, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.3, 0.3, 0.3, 102, 126, 234, 200, false, true, 2, false, nil, nil, false)
                            
                            if dist < 2.0 then
                                if AS then
                                    AS.ShowTextUI('[E] Use Laptop')
                                end
                                
                                if IsControlJustReleased(0, 38) then -- E key
                                    OpenLaptop()
                                    if AS then
                                        AS.HideTextUI()
                                    end
                                end
                            else
                                if AS then
                                    AS.HideTextUI()
                                end
                            end
                        end
                        
                        Wait(sleep)
                    end
                end)
            end
        end
    end)
end
