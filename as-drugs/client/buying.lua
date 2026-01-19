local AS = exports['as-core']:GetCoreObject()
local dealerPeds = {}

-- Spawn dealer NPCs
CreateThread(function()
    for i, dealer in ipairs(Config.Dealers) do
        -- Load model
        local hash = GetHashKey(dealer.model)
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Wait(10)
        end
        
        -- Create ped
        local ped = CreatePed(4, hash, dealer.coords.x, dealer.coords.y, dealer.coords.z - 1.0, dealer.coords.w, false, true)
        SetEntityHeading(ped, dealer.coords.w)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        
        dealerPeds[i] = ped
        
        -- Create blip if enabled
        if dealer.blip and dealer.blip.enabled then
            local blip = AddBlipForCoord(dealer.coords.x, dealer.coords.y, dealer.coords.z)
            SetBlipSprite(blip, dealer.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.8)
            SetBlipColour(blip, dealer.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(dealer.blip.label)
            EndTextCommandSetBlipName(blip)
        end
        
        -- Add target interaction
        exports['as-target']:AddTargetEntity(ped, {
            options = {
                {
                    name = 'drug_dealer_' .. i,
                    icon = 'fas fa-cannabis',
                    label = 'Talk to ' .. dealer.name,
                    onSelect = function()
                        OpenDealerMenu(i)
                    end,
                }
            },
            distance = 2.0
        })
    end
end)

-- Open dealer menu
function OpenDealerMenu(dealerIndex)
    local dealer = Config.Dealers[dealerIndex]
    local options = {}
    
    for itemIndex, item in ipairs(dealer.items) do
        table.insert(options, {
            title = item.item,
            description = 'Price: $' .. item.price .. (item.stock and ' | Stock: ' .. item.stock or ''),
            icon = 'cannabis',
            onSelect = function()
                -- Confirm purchase
                local confirm = exports['as-core']:ShowAlert({
                    header = 'Buy ' .. item.item,
                    content = 'Are you sure you want to buy this for $' .. item.price .. '?',
                    centered = true,
                    cancel = true
                })
                
                if confirm == 'confirm' then
                    TriggerServerEvent('as-drugs:server:buyFromDealer', dealerIndex, itemIndex)
                end
            end
        })
    end
    
    exports['as-core']:ShowContext({
        id = 'drug_dealer_menu',
        title = dealer.name,
        options = options
    })
end

-- Police alerts now handled by as-police dispatch system
-- Legacy event kept for backwards compatibility
RegisterNetEvent('as-drugs:client:policeAlert', function(coords)
    -- No longer needed - as-police handles dispatch
end)
