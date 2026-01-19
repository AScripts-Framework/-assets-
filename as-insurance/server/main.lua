local AS = nil
local QBCore = nil
local ESX = nil
local Framework = nil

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
            print('^2[AS-Insurance]^7 Using AS-Core framework')
        else
            -- Try QB-Core
            success, core = pcall(function()
                return exports['qb-core']:GetCoreObject()
            end)
            if success and core then
                QBCore = core
                Framework = 'qb'
                print('^2[AS-Insurance]^7 Using QB-Core framework')
            else
                -- Try ESX
                success, core = pcall(function()
                    return exports['es_extended']:getSharedObject()
                end)
                if success and core then
                    ESX = core
                    Framework = 'esx'
                    print('^2[AS-Insurance]^7 Using ESX framework')
                end
            end
        end
    else
        -- Manual framework selection
        if Config.Framework == 'as-core' then
            AS = exports['as-core']:GetCoreObject()
            Framework = 'as'
        elseif Config.Framework == 'qb-core' then
            QBCore = exports['qb-core']:GetCoreObject()
            Framework = 'qb'
        elseif Config.Framework == 'esx' then
            ESX = exports['es_extended']:getSharedObject()
            Framework = 'esx'
        end
    end
    
    if not Framework then
        print('^1[AS-Insurance]^7 ERROR: No supported framework detected!')
    end
end)

-- Database Setup
CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS vehicle_insurance (
            id INT AUTO_INCREMENT PRIMARY KEY,
            citizen_id VARCHAR(50) NOT NULL,
            plate VARCHAR(10) NOT NULL,
            plan VARCHAR(20) NOT NULL,
            purchase_date BIGINT NOT NULL,
            expiry_date BIGINT NOT NULL,
            claims_made INT DEFAULT 0,
            last_claim BIGINT DEFAULT 0,
            active BOOLEAN DEFAULT TRUE,
            INDEX (citizen_id),
            INDEX (plate)
        )
    ]])
end)

-- Get Player Identifier
function GetIdentifier(source)
    if Framework == 'as' then
        local Player = AS.GetPlayer(source)
        return Player and Player.identifier or nil
    elseif Framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(source)
        return Player and Player.PlayerData.citizenid or nil
    elseif Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.identifier or nil
    end
end

-- Get Player Money
function GetPlayerMoney(source)
    if Framework == 'as' then
        local Player = AS.GetPlayer(source)
        return Player and Player.getMoney('cash') or 0
    elseif Framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(source)
        return Player and Player.PlayerData.money.cash or 0
    elseif Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.getMoney() or 0
    end
end

-- Remove Money
function RemoveMoney(source, amount)
    if Framework == 'as' then
        local Player = AS.GetPlayer(source)
        if Player then
            return Player.removeMoney('cash', amount)
        end
    elseif Framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            Player.Functions.RemoveMoney('cash', amount, 'insurance-purchase')
            return true
        end
    elseif Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            xPlayer.removeMoney(amount)
            return true
        end
    end
    return false
end

-- Add Money
function AddMoney(source, amount)
    if Framework == 'as' then
        local Player = AS.GetPlayer(source)
        if Player then
            return Player.addMoney('cash', amount)
        end
    elseif Framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            Player.Functions.AddMoney('cash', amount, 'insurance-claim')
            return true
        end
    elseif Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            xPlayer.addMoney(amount)
            return true
        end
    end
    return false
end

-- Get Player Insurances
RegisterNetEvent('as-insurance:server:getInsurances', function()
    local src = source
    local identifier = GetIdentifier(src)
    
    if not identifier then return end

    MySQL.query('SELECT * FROM vehicle_insurance WHERE citizen_id = ? AND active = 1', {identifier}, function(result)
        TriggerClientEvent('as-insurance:client:openUI', src, result or {})
    end)
end)

-- Purchase Insurance
RegisterNetEvent('as-insurance:server:purchaseInsurance', function(planType, plate)
    local src = source
    local identifier = GetIdentifier(src)
    
    if not identifier or not plate then return end

    local plan = Config.InsurancePlans[planType]
    if not plan then
        TriggerClientEvent('as-insurance:client:notify', src, 'Invalid insurance plan', 'error')
        return
    end

    -- Check if vehicle already has active insurance
    MySQL.query('SELECT * FROM vehicle_insurance WHERE citizen_id = ? AND plate = ? AND active = 1', {identifier, plate}, function(result)
        if result and #result > 0 then
            TriggerClientEvent('as-insurance:client:notify', src, 'This vehicle already has active insurance', 'error')
            return
        end

        -- Check player money
        local playerMoney = GetPlayerMoney(src)
        if playerMoney < plan.price then
            TriggerClientEvent('as-insurance:client:notify', src, 'Insufficient funds', 'error')
            return
        end

        -- Remove money and create insurance
        if RemoveMoney(src, plan.price) then
            local currentTime = os.time()
            local expiryTime = currentTime + (Config.InsuranceDuration * 24 * 60 * 60)

            MySQL.insert('INSERT INTO vehicle_insurance (citizen_id, plate, plan, purchase_date, expiry_date) VALUES (?, ?, ?, ?, ?)',
                {identifier, plate, planType, currentTime, expiryTime}, function(id)
                    if id then
                        TriggerClientEvent('as-insurance:client:notify', src, 'Insurance purchased successfully for $' .. plan.price, 'success')
                        -- Refresh UI
                        TriggerEvent('as-insurance:server:getInsurances')
                    end
                end
            )
        end
    end)
end)

-- File Claim
RegisterNetEvent('as-insurance:server:fileClaim', function(insuranceId)
    local src = source
    local identifier = GetIdentifier(src)
    
    if not identifier then return end

    MySQL.query('SELECT * FROM vehicle_insurance WHERE id = ? AND citizen_id = ? AND active = 1', {insuranceId, identifier}, function(result)
        if not result or #result == 0 then
            TriggerClientEvent('as-insurance:client:notify', src, 'Insurance not found', 'error')
            return
        end

        local insurance = result[1]
        local currentTime = os.time()

        -- Check expiry
        if currentTime > insurance.expiry_date then
            TriggerClientEvent('as-insurance:client:notify', src, 'Insurance has expired', 'error')
            MySQL.update('UPDATE vehicle_insurance SET active = 0 WHERE id = ?', {insuranceId})
            return
        end

        -- Check cooldown
        if currentTime - insurance.last_claim < Config.ClaimCooldown then
            local timeLeft = Config.ClaimCooldown - (currentTime - insurance.last_claim)
            TriggerClientEvent('as-insurance:client:notify', src, 'Claim cooldown active. Wait ' .. math.ceil(timeLeft / 60) .. ' minutes', 'error')
            return
        end

        -- Check daily limit
        local todayStart = currentTime - (currentTime % 86400)
        if insurance.last_claim > todayStart and insurance.claims_made >= Config.MaxClaimsPerDay then
            TriggerClientEvent('as-insurance:client:notify', src, 'Maximum claims per day reached', 'error')
            return
        end

        -- Calculate payout
        local plan = Config.InsurancePlans[insurance.plan]
        local baseValue = Config.VehicleClassValues[6] or 50000 -- Default to sports class
        local payout = math.floor((baseValue * plan.coverage / 100) - plan.deductible)

        -- Process claim
        AddMoney(src, payout)
        
        -- Update insurance
        local newClaimsCount = (insurance.last_claim > todayStart) and insurance.claims_made + 1 or 1
        MySQL.update('UPDATE vehicle_insurance SET claims_made = ?, last_claim = ? WHERE id = ?',
            {newClaimsCount, currentTime, insuranceId}
        )

        TriggerClientEvent('as-insurance:client:claimProcessed', src, payout)
        
        -- Log claim
        if Config.Debug then
            print(string.format('[AS-Insurance] Claim filed by %s for $%d', identifier, payout))
        end
    end)
end)

-- Cancel Insurance
RegisterNetEvent('as-insurance:server:cancelInsurance', function(insuranceId)
    local src = source
    local identifier = GetIdentifier(src)
    
    if not identifier then return end

    MySQL.update('UPDATE vehicle_insurance SET active = 0 WHERE id = ? AND citizen_id = ?', {insuranceId, identifier}, function(affectedRows)
        if affectedRows > 0 then
            TriggerClientEvent('as-insurance:client:notify', src, 'Insurance cancelled', 'success')
            TriggerEvent('as-insurance:server:getInsurances')
        else
            TriggerClientEvent('as-insurance:client:notify', src, 'Failed to cancel insurance', 'error')
        end
    end)
end)

-- Auto-expire old insurances
CreateThread(function()
    while true do
        Wait(3600000) -- Check every hour
        local currentTime = os.time()
        MySQL.update('UPDATE vehicle_insurance SET active = 0 WHERE expiry_date < ? AND active = 1', {currentTime})
    end
end)
