local radioChannel = 0
local radioEnabled = false
local radioVolume = Config.Radio.defaultVolume

CreateThread(function()
    Wait(1000)
end)

-- Register key mapping
RegisterCommand('radio', function()
    ToggleRadio()
end, false)

RegisterKeyMapping('radio', 'Open Radio', 'keyboard', Config.RadioKey)

-- Toggle radio UI
function ToggleRadio()
    -- Check if player has radio item
    local hasRadio = exports.ox_inventory:Search('count', Config.RadioItem)
    
    if not hasRadio or hasRadio < 1 then
        exports['as-core']:ShowNotification('You don\'t have a radio', 'error')
        return
    end
    
    -- Toggle UI
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openRadio',
        channel = radioChannel,
        volume = radioVolume,
        enabled = radioEnabled
    })
end

-- Close radio UI
RegisterNUICallback('closeRadio', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

-- Connect to frequency
RegisterNUICallback('connectFrequency', function(data, cb)
    local frequency = tonumber(data.frequency)
    
    if not frequency then
        cb({success = false, message = 'Invalid frequency'})
        return
    end
    
    -- Check if frequency is restricted
    TriggerServerEvent('as-radio:server:connectFrequency', frequency)
    cb({success = true})
end)

-- Disconnect from radio
RegisterNUICallback('disconnectRadio', function(data, cb)
    LeaveRadioChannel()
    cb({success = true})
end)

-- Set volume
RegisterNUICallback('setVolume', function(data, cb)
    local volume = tonumber(data.volume)
    
    if volume and volume >= 0 and volume <= 100 then
        radioVolume = volume
        if radioEnabled then
            exports['pma-voice']:setRadioVolume(volume / 100)
        end
    end
    
    cb({success = true})
end)

-- Connect to frequency (server response)
RegisterNetEvent('as-radio:client:connectFrequency', function(frequency, allowed, activeUsers)
    if not allowed then
        exports['as-core']:ShowNotification('This frequency is restricted', 'error')
        SendNUIMessage({
            action = 'connectionFailed',
            message = 'Restricted frequency'
        })
        return
    end
    
    -- Leave current channel
    if radioEnabled then
        exports['pma-voice']:removePlayerFromRadio()
    end
    
    -- Join new channel
    radioChannel = frequency
    radioEnabled = true
    
    exports['pma-voice']:setVoiceProperty('radioEnabled', true)
    exports['pma-voice']:setRadioChannel(frequency)
    exports['pma-voice']:setRadioVolume(radioVolume / 100)
    
    -- Play click sound
    if Config.Radio.enableClicks then
        PlaySound(-1, Config.Sounds.click, 'HUD_FRONTEND_DEFAULT_SOUNDSET', false, 0, true)
    end
    
    -- Notify UI
    SendNUIMessage({
        action = 'connected',
        frequency = frequency,
        activeUsers = activeUsers or {}
    })
    
    exports['as-core']:ShowNotification('Connected to frequency ' .. frequency, 'success')
end)

-- Leave radio channel
function LeaveRadioChannel()
    if not radioEnabled then return end
    
    radioEnabled = false
    radioChannel = 0
    
    exports['pma-voice']:setVoiceProperty('radioEnabled', false)
    exports['pma-voice']:removePlayerFromRadio()
    
    -- Play click sound
    if Config.Radio.enableClicks then
        PlaySound(-1, Config.Sounds.click, 'HUD_FRONTEND_DEFAULT_SOUNDSET', false, 0, true)
    end
    
    -- Notify UI
    SendNUIMessage({
        action = 'disconnected'
    })
    
    TriggerServerEvent('as-radio:server:leaveFrequency', radioChannel)
    
    exports['as-core']:ShowNotification('Disconnected from radio', 'info')
end

-- Update active users
RegisterNetEvent('as-radio:client:updateActiveUsers', function(users)
    SendNUIMessage({
        action = 'updateUsers',
        users = users
    })
end)

-- Radio talk animation
CreateThread(function()
    while true do
        Wait(0)
        
        if radioEnabled and Config.Radio.enableAnimation then
            if NetworkIsPlayerTalking(PlayerId()) then
                local ped = PlayerPedId()
                
                if not IsEntityPlayingAnim(ped, Config.Animation.dict, Config.Animation.clip, 3) then
                    RequestAnimDict(Config.Animation.dict)
                    while not HasAnimDictLoaded(Config.Animation.dict) do
                        Wait(10)
                    end
                    
                    TaskPlayAnim(ped, Config.Animation.dict, Config.Animation.clip, 8.0, -8.0, -1, Config.Animation.flag, 0, false, false, false)
                end
            else
                StopAnimTask(PlayerPedId(), Config.Animation.dict, Config.Animation.clip, 1.0)
            end
        end
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if radioEnabled then
            exports['pma-voice']:removePlayerFromRadio()
        end
    end
end)

-- Export functions
exports('IsRadioOn', function()
    return radioEnabled
end)

exports('GetRadioChannel', function()
    return radioChannel
end)

exports('LeaveRadio', LeaveRadioChannel)
