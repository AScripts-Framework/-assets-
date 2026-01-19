local AS = exports['as-core']:GetCoreObject()
local activeEffects = {}

-- Use drug (triggered when item is used)
RegisterNetEvent('as-drugs:client:useDrug', function(drugItem)
    local drugConfig = nil
    
    for _, drug in ipairs(Config.Drugs) do
        if drug.item == drugItem then
            drugConfig = drug
            break
        end
    end
    
    if not drugConfig or not drugConfig.effects then return end
    
    -- Play use animation
    local ped = PlayerPedId()
    RequestAnimDict('mp_player_int_uppersmoke')
    while not HasAnimDictLoaded('mp_player_int_uppersmoke') do
        Wait(10)
    end
    TaskPlayAnim(ped, 'mp_player_int_uppersmoke', 'mp_player_int_smoke', 8.0, -8.0, 3000, 49, 0, false, false, false)
    
    Wait(3000)
    
    -- Apply effects
    ApplyDrugEffects(drugConfig)
    
    exports['as-core']:ShowNotification({
        title = 'Drug Effects',
        description = 'You feel the effects of ' .. drugConfig.label,
        type = 'info'
    })
end)

-- Apply drug effects
function ApplyDrugEffects(drugConfig)
    local effects = drugConfig.effects
    local ped = PlayerPedId()
    
    -- Store effect end time
    activeEffects[drugConfig.item] = GetGameTimer() + effects.duration
    
    -- Apply walkstyle
    if Config.Effects.enableWalkstyle and effects.walkStyle then
        RequestAnimSet(effects.walkStyle)
        while not HasAnimSetLoaded(effects.walkStyle) do
            Wait(10)
        end
        SetPedMovementClipset(ped, effects.walkStyle, 1.0)
    end
    
    -- Apply screen effects
    if Config.Effects.enableScreenEffects and effects.screenEffect then
        StartScreenEffect(effects.screenEffect, 0, true)
    end
    
    -- Apply speed boost
    if Config.Effects.enableSpeed and effects.speedBoost then
        SetPedMoveRateOverride(ped, effects.speedBoost)
    end
    
    -- Apply armor
    if Config.Effects.enableArmor and effects.armor then
        local currentArmor = GetPedArmour(ped)
        SetPedArmour(ped, math.min(currentArmor + effects.armor, 100))
    end
    
    -- Health regeneration thread
    if Config.Effects.enableHealth and effects.healthRegen then
        CreateThread(function()
            local endTime = activeEffects[drugConfig.item]
            while GetGameTimer() < endTime do
                Wait(2000)
                local health = GetEntityHealth(ped)
                if health < 200 then
                    SetEntityHealth(ped, math.min(health + 5, 200))
                end
            end
        end)
    end
    
    -- Hallucinations
    if effects.hallucinations then
        CreateThread(function()
            local endTime = activeEffects[drugConfig.item]
            while GetGameTimer() < endTime do
                Wait(math.random(10000, 20000))
                
                -- Spawn random ped nearby
                local coords = GetEntityCoords(ped)
                local randomOffset = vector3(
                    math.random(-10, 10),
                    math.random(-10, 10),
                    0.0
                )
                
                local hallucination = CreatePed(4, GetHashKey('a_m_m_business_01'), 
                    coords.x + randomOffset.x, 
                    coords.y + randomOffset.y, 
                    coords.z, 
                    math.random(0, 360), false, true)
                
                SetEntityAlpha(hallucination, 150, false)
                
                -- Make it walk towards player
                TaskGoToEntity(hallucination, ped, -1, 2.0, 2.0, 0, 0)
                
                -- Delete after a few seconds
                SetTimeout(5000, function()
                    DeleteEntity(hallucination)
                end)
            end
        end)
    end
    
    -- Remove effects after duration
    SetTimeout(effects.duration, function()
        RemoveDrugEffects(drugConfig)
    end)
end

-- Remove drug effects
function RemoveDrugEffects(drugConfig)
    local effects = drugConfig.effects
    local ped = PlayerPedId()
    
    activeEffects[drugConfig.item] = nil
    
    -- Remove walkstyle
    if effects.walkStyle then
        ResetPedMovementClipset(ped, 0.0)
    end
    
    -- Remove screen effects
    if effects.screenEffect then
        StopScreenEffect(effects.screenEffect)
    end
    
    -- Remove speed boost
    if effects.speedBoost then
        SetPedMoveRateOverride(ped, 1.0)
    end
    
    exports['as-core']:ShowNotification({
        title = 'Drug Effects Worn Off',
        description = 'The effects of ' .. drugConfig.label .. ' have worn off',
        type = 'info'
    })
end

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        local ped = PlayerPedId()
        
        -- Remove all effects
        for drugItem, _ in pairs(activeEffects) do
            for _, drug in ipairs(Config.Drugs) do
                if drug.item == drugItem then
                    RemoveDrugEffects(drug)
                    break
                end
            end
        end
        
        ResetPedMovementClipset(ped, 0.0)
        StopAllScreenEffects()
        SetPedMoveRateOverride(ped, 1.0)
    end
end)
