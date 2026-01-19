-- AS Tablet Client
local AS = Config.Framework == 'as' and exports['as-core']:GetCoreObject() or nil
local tabletOpen = false
local battery = 100

local function Notify(msg, type)
    if AS then AS.Notify(msg, type)
    else print(msg) end
end

local function HasTablet()
    if not Config.RequireItem then return true end
    if Config.Inventory == 'ox_inventory' then
        return exports.ox_inventory:Search('count', Config.TabletItem) > 0
    end
    return true
end

function OpenTablet()
    if tabletOpen or not HasTablet() then return end
    tabletOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'open', battery = battery})
    Notify(Config.Locales[Config.Locale]['tablet_opened'], 'success')
end

function CloseTablet()
    if not tabletOpen then return end
    tabletOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({action = 'close'})
end

RegisterNUICallback('closeTablet', function(_, cb)
    CloseTablet()
    cb('ok')
end)

RegisterCommand(Config.Command, function()
    if tabletOpen then CloseTablet() else OpenTablet() end
end)

exports('OpenTablet', OpenTablet)
exports('CloseTablet', CloseTablet)
