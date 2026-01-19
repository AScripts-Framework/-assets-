local AS = exports['as-core']:GetCoreObject()
local isSelling = false
local lastSellTime = 0
local sellCooldown = 5000 -- 5 seconds between sells

-- Start selling drugs
function StartSelling()
    if isSelling then
        exports['as-core']:ShowNotification({
            title = 'Already Selling',
            description = 'You are already trying to sell drugs',
            type = 'error'
        })
        return
    end
    
    -- Check if player has any drugs
    local hasDrugs = false
    local drugToSell = nil
    
    for _, drug in ipairs(Config.Drugs) do
        local item = exports.ox_inventory:Search('count', drug.item)
        if item and item > 0 then
            hasDrugs = true
            drugToSell = drug.item
            break
        end
    end
    
    if not hasDrugs then
        exports['as-core']:ShowNotification({
            title = 'No Drugs',
            description = 'You don\'t have any drugs to sell',
            type = 'error'
        })
        return
    end
    
    isSelling = true
    
    exports['as-core']:ShowNotification({
        title = 'Selling Drugs',
        description = 'Approach people to sell drugs. Press X to stop',
        type = 'inform',
        duration = 10000
    })
    
    CreateThread(function()
        while isSelling do
            Wait(0)
            
            -- Press X to stop
            if IsControlJustPressed(0, 73) then -- X key
                StopSelling()
                break
            end
            
            -- Check for nearby peds
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local targetPed = GetNearestPed(coords)
            
            if targetPed and not IsPedDeadOrDying(targetPed, true) and not IsPedAPlayer(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                local distance = #(coords - targetCoords)
                
                if distance < 2.0 then
                    -- Show text UI
                    exports['as-core']:ShowTextUI('[E] Sell Drugs', {
                        position = 'right-center',
                        icon = 'cannabis'
                    })
                    
                    if IsControlJustPressed(0, 38) then -- E key
                        exports['as-core']:HideTextUI()
                        
                        -- Check cooldown
                        if GetGameTimer() - lastSellTime < sellCooldown then
                            exports['as-core']:ShowNotification({
                                title = 'Slow Down',
                                description = 'Wait a moment before selling again',
                                type = 'error'
                            })
                        else
                            SellToNPC(targetPed, drugToSell)
                        end
                    end
                else
                    exports['as-core']:HideTextUI()
                end
            else
                exports['as-core']:HideTextUI()
            end
        end
        
        exports['as-core']:HideTextUI()
    end)
end

-- Stop selling
function StopSelling()
    isSelling = false
    exports['as-core']:ShowNotification({
        title = 'Stopped Selling',
        description = 'You stopped selling drugs',
        type = 'info'
    })
end

-- Sell to NPC
function SellToNPC(targetPed, drugItem)
    local ped = PlayerPedId()
    
    -- Face the target
    TaskTurnPedToFaceEntity(ped, targetPed, 1000)
    Wait(1000)
    
    -- Play animation
    if exports['as-core']:ShowProgressCircle({
        duration = 3000,
        position = 'bottom',
        label = 'Selling drugs...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true,
        },
        anim = {
            dict = 'mp_common',
            clip = 'givetake1_a',
        },
    }) then
        lastSellTime = GetGameTimer()
        TriggerServerEvent('as-drugs:server:sellToNPC', drugItem, GetEntityCoords(ped))
    end
end

-- Get nearest ped
function GetNearestPed(coords)
    local peds = GetGamePool('CPed')
    local closestPed = nil
    local closestDistance = 999999.0
    
    for _, pedHandle in ipairs(peds) do
        if pedHandle ~= PlayerPedId() and not IsPedAPlayer(pedHandle) then
            local pedCoords = GetEntityCoords(pedHandle)
            local distance = #(coords - pedCoords)
            
            if distance < closestDistance then
                closestDistance = distance
                closestPed = pedHandle
            end
        end
    end
    
    return closestPed
end

-- Success callback
RegisterNetEvent('as-drugs:client:sellSuccess', function()
    -- Could add success effects here
end)

-- Register command to start selling
RegisterCommand('selldrugs', function()
    StartSelling()
end, false)

-- Exports
exports('StartSelling', StartSelling)
exports('StopSelling', StopSelling)
