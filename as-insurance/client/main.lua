local AS = nil
local QBCore = nil
local ESX = nil
local Framework = nil
local PlayerData = {}
local insuranceNPC = nil
local currentVehicle = nil
local insuranceUI = false

-- Auto-detect and initialize framework
CreateThread(function()
    if Config.Framework == 'auto' then
        -- Try AS-Core first
        local success, core = pcall(function()
            return exports['as-core']:GetCoreObject()
        end)
        if success and core then
            AS = core
            Framework = 'as'
            PlayerData = AS.Player
            print('^2[AS-Insurance]^7 Detected AS-Core framework')
        else
            -- Try QB-Core
            success, core = pcall(function()
                return exports['qb-core']:GetCoreObject()
            end)
            if success and core then
                QBCore = core
                Framework = 'qb'
                PlayerData = QBCore.Functions.GetPlayerData()
                print('^2[AS-Insurance]^7 Detected QB-Core framework')
            else
                -- Try ESX
                success, core = pcall(function()
                    return exports['es_extended']:getSharedObject()
                end)
                if success and core then
                    ESX = core
                    Framework = 'esx'
                    PlayerData = ESX.GetPlayerData()
                    print('^2[AS-Insurance]^7 Detected ESX framework')
                end
            end
        end
    else
        -- Manual framework selection
        if Config.Framework == 'as-core' then
            AS = exports['as-core']:GetCoreObject()
            Framework = 'as'
            PlayerData = AS.Player
        elseif Config.Framework == 'qb-core' then
            QBCore = exports['qb-core']:GetCoreObject()
            Framework = 'qb'
            PlayerData = QBCore.Functions.GetPlayerData()
        elseif Config.Framework == 'esx' then
            ESX = exports['es_extended']:getSharedObject()
            Framework = 'esx'
            PlayerData = ESX.GetPlayerData()
        end
    end
    
    if not Framework then
        print('^1[AS-Insurance]^7 ERROR: No supported framework detected!')
    end
end)

-- Framework Event Handlers
RegisterNetEvent('as-core:playerLoaded', function(player)
    if Framework == 'as' then
        PlayerData = player
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    if Framework == 'qb' then
        PlayerData = QBCore.Functions.GetPlayerData()
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    if Framework == 'qb' then
        PlayerData = {}
    end
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(data)
    if Framework == 'qb' then
        PlayerData = data
    end
end)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    if Framework == 'esx' then
        PlayerData = xPlayer
    end
end)

RegisterNetEvent('esx:setJob', function(job)
    if Framework == 'esx' then
        PlayerData.job = job
    end
end)

-- Create Insurance NPC
CreateThread(function()
    if Config.InsuranceNPC.blip.enabled then
        local blip = AddBlipForCoord(Config.InsuranceNPC.coords.x, Config.InsuranceNPC.coords.y, Config.InsuranceNPC.coords.z)
        SetBlipSprite(blip, Config.InsuranceNPC.blip.sprite)
        SetBlipColour(blip, Config.InsuranceNPC.blip.color)
        SetBlipScale(blip, Config.InsuranceNPC.blip.scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.InsuranceNPC.blip.label)
        EndTextCommandSetBlipName(blip)
    end

    RequestModel(Config.InsuranceNPC.model)
    while not HasModelLoaded(Config.InsuranceNPC.model) do
        Wait(1)
    end

    insuranceNPC = CreatePed(4, Config.InsuranceNPC.model, Config.InsuranceNPC.coords.x, Config.InsuranceNPC.coords.y, Config.InsuranceNPC.coords.z - 1.0, Config.InsuranceNPC.coords.w, false, true)
    SetEntityAsMissionEntity(insuranceNPC, true, true)
    SetPedFleeAttributes(insuranceNPC, 0, 0)
    SetPedDiesWhenInjured(insuranceNPC, false)
    SetPedKeepTask(insuranceNPC, true)
    SetBlockingOfNonTemporaryEvents(insuranceNPC, true)
    FreezeEntityPosition(insuranceNPC, true)
    SetEntityInvincible(insuranceNPC, true)
end)

-- NPC Interaction
CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - vector3(Config.InsuranceNPC.coords.x, Config.InsuranceNPC.coords.y, Config.InsuranceNPC.coords.z))

        if distance < 3.0 then
            sleep = 0
            DrawText3D(Config.InsuranceNPC.coords.x, Config.InsuranceNPC.coords.y, Config.InsuranceNPC.coords.z + 1.0, '[E] Vehicle Insurance')
            
            if IsControlJustReleased(0, 38) then -- E key
                OpenInsuranceMenu()
            end
        end

        Wait(sleep)
    end
end)

-- Open Insurance Menu
function OpenInsuranceMenu()
    if IsPedInAnyVehicle(PlayerPedId(), false) then
        Notify('Please exit your vehicle first', 'error')
        return
    end

    TriggerServerEvent('as-insurance:server:getInsurances')
end

-- Open Insurance UI
RegisterNetEvent('as-insurance:client:openUI', function(insurances)
    SetNuiFocus(true, true)
    insuranceUI = true
    SendNUIMessage({
        action = 'openInsurance',
        insurances = insurances,
        plans = Config.InsurancePlans
    })
end)

-- Close UI
RegisterNUICallback('closeUI', function(data, cb)
    SetNuiFocus(false, false)
    insuranceUI = false
    cb('ok')
end)

-- Purchase Insurance
RegisterNUICallback('purchaseInsurance', function(data, cb)
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), true)
    
    if vehicle == 0 then
        cb({success = false, message = 'No recent vehicle found'})
        return
    end

    local plate = GetVehicleNumberPlateText(vehicle)
    TriggerServerEvent('as-insurance:server:purchaseInsurance', data.plan, plate)
    cb('ok')
end)

-- File Claim
RegisterNUICallback('fileClaim', function(data, cb)
    TriggerServerEvent('as-insurance:server:fileClaim', data.insuranceId)
    cb('ok')
end)

-- Cancel Insurance
RegisterNUICallback('cancelInsurance', function(data, cb)
    TriggerServerEvent('as-insurance:server:cancelInsurance', data.insuranceId)
    cb('ok')
end)

-- Notifications from Server
RegisterNetEvent('as-insurance:client:notify', function(message, type)
    Notify(message, type)
end)

-- Update UI
RegisterNetEvent('as-insurance:client:updateUI', function(insurances)
    SendNUIMessage({
        action = 'updateInsurances',
        insurances = insurances
    })
end)

-- Notification Function
function Notify(message, type)
    if Config.UseOXLib then
        lib.notify({
            title = 'Insurance',
            description = message,
            type = type or 'info'
        })
    else
        if Framework == 'as' then
            TriggerEvent('as-core:notify', message, type or 'info')
        elseif Framework == 'qb' then
            QBCore.Functions.Notify(message, type or 'primary')
        elseif Framework == 'esx' then
            ESX.ShowNotification(message)
        end
    end
end

-- Draw 3D Text
function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    local factor = (string.len(text)) / 370
    DrawRect(0.0, 0.0 + 0.0125, 0.017 + factor, 0.03, 0, 0, 0, 75)
    ClearDrawOrigin()
end

-- Claim Processing
RegisterNetEvent('as-insurance:client:claimProcessed', function(payout)
    Notify('Insurance claim approved! You received $' .. payout, 'success')
    SetNuiFocus(false, false)
    insuranceUI = false
end)
