-- AS Tablet Server
local AS = Config.Framework == 'as' and exports['as-core']:GetCoreObject() or nil

RegisterNetEvent('as-tablet:server:sendMail', function(to, subject, content)
    local src = source
    TriggerClientEvent('as-tablet:client:receiveMail', to, {
        from = GetPlayerName(src),
        subject = subject,
        content = content,
        timestamp = os.time()
    })
end)

RegisterNetEvent('as-tablet:server:saveFile', function(filename, content)
    local src = source
    -- Save file logic
end)

RegisterNetEvent('as-tablet:server:syncNote', function(noteData)
    local src = source
    if Config.Integration.Laptop then
        TriggerEvent('as-laptop:server:syncNote', src, noteData)
    end
    if Config.Integration.Phone then
        TriggerEvent('as-phone:server:syncNote', src, noteData)
    end
end)
