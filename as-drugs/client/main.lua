local AS = exports['as-core']:GetCoreObject()
local currentLab = nil
local inLab = false

-- Key mapping for drug menu
RegisterCommand('drug_menu', function()
    -- Can add a drug menu here if needed
end, false)

RegisterKeyMapping('drug_menu', 'Open Drug Menu', 'keyboard', Config.MenuKey)
