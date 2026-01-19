local AS = exports['as-core']:GetCoreObject()

-- Sell drug to player
RegisterNetEvent('as-drugs:server:sellDrug', function(drugItem, buyerId)
    local src = source
    local seller = AS.Server.GetPlayer(src)
    local buyer = AS.Server.GetPlayer(buyerId)
    
    if not seller or not buyer then return end
    
    -- Get drug config
    local drugConfig = nil
    for _, drug in ipairs(Config.Drugs) do
        if drug.item == drugItem then
            drugConfig = drug
            break
        end
    end
    
    if not drugConfig then return end
    
    -- Check if seller has the drug
    local item = exports.ox_inventory:GetItem(src, drugItem, nil, true)
    if not item or item < 1 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'No Drugs',
            description = 'You don\'t have any ' .. drugConfig.label,
            type = 'error'
        })
        return
    end
    
    -- Calculate price
    local price = math.random(drugConfig.price.min, drugConfig.price.max)
    
    -- Check if buyer has money
    if buyer.getMoney('cash') < price then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'No Money',
            description = 'The buyer doesn\'t have enough money',
            type = 'error'
        })
        return
    end
    
    -- Remove drug from seller
    if exports.ox_inventory:RemoveItem(src, drugItem, 1) then
        -- Remove money from buyer
        buyer.removeMoney('cash', price)
        
        -- Give money to seller
        seller.addMoney('cash', price)
        
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Drug Sold',
            description = 'Sold ' .. drugConfig.label .. ' for $' .. price,
            type = 'success'
        })
        
        -- Log transaction
        if Config.EnableLogging and Config.WebhookURL ~= '' then
            SendLog(Config.WebhookURL, {
                title = 'Drug Sale',
                color = 15105570, -- Orange
                fields = {
                    {name = 'Seller', value = seller.getName(), inline = true},
                    {name = 'Buyer', value = buyer.getName(), inline = true},
                    {name = 'Drug', value = drugConfig.label, inline = true},
                    {name = 'Price', value = '$' .. price, inline = true},
                },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%S')
            })
        end
        
        -- Police alert chance
        if math.random(100) <= drugConfig.policeAlert then
            local coords = GetEntityCoords(GetPlayerPed(src))
            TriggerEvent('as-police:server:sendAlert', 'drugActivity', coords, 'Drug sale in progress', {
                drug = drugConfig.label,
                amount = '$' .. price
            })
        end
    end
end)

-- Sell drug to NPC
RegisterNetEvent('as-drugs:server:sellToNPC', function(drugItem, coords)
    local src = source
    local seller = AS.Server.GetPlayer(src)
    
    if not seller then return end
    
    -- Get drug config
    local drugConfig = nil
    for _, drug in ipairs(Config.Drugs) do
        if drug.item == drugItem then
            drugConfig = drug
            break
        end
    end
    
    if not drugConfig then return end
    
    -- Check if seller has the drug
    local item = exports.ox_inventory:GetItem(src, drugItem, nil, true)
    if not item or item < 1 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'No Drugs',
            description = 'You don\'t have any ' .. drugConfig.label,
            type = 'error'
        })
        return
    end
    
    -- Random sell chance
    if math.random(100) > drugConfig.sellChance then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Rejected',
            description = 'The person isn\'t interested',
            type = 'error'
        })
        
        -- Chance they call police
        if math.random(100) <= 20 then
            TriggerEvent('as-police:server:sendAlert', 'drugActivity', coords, 'Citizen reported suspicious drug activity', {
                reporter = 'Civilian'
            })
        end
        return
    end
    
    -- Calculate price
    local price = math.random(drugConfig.price.min, drugConfig.price.max)
    
    -- Find zone multiplier
    local zoneMultiplier = 1.0
    for _, zone in ipairs(Config.SellingZones) do
        if #(coords - zone.coords) <= zone.radius then
            zoneMultiplier = zone.priceMultiplier
            break
        end
    end
    
    price = math.floor(price * zoneMultiplier)
    
    -- Remove drug from seller
    if exports.ox_inventory:RemoveItem(src, drugItem, 1) then
        -- Give money to seller
        seller.addMoney('cash', price)
        
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Drug Sold',
            description = 'Sold ' .. drugConfig.label .. ' for $' .. price,
            type = 'success'
        })
        
        -- Success callback to client
        TriggerClientEvent('as-drugs:client:sellSuccess', src)
        
        -- Log transaction
        if Config.EnableLogging and Config.WebhookURL ~= '' then
            SendLog(Config.WebhookURL, {
                title = 'Drug Sale to NPC',
                color = 15105570,
                fields = {
                    {name = 'Seller', value = seller.getName(), inline = true},
                    {name = 'Drug', value = drugConfig.label, inline = true},
                    {name = 'Price', value = '$' .. price, inline = true},
                    {name = 'Location', value = string.format('X: %.2f, Y: %.2f, Z: %.2f', coords.x, coords.y, coords.z), inline = false},
                },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%S')
            })
        end
        
        -- Police alert chance
        if math.random(100) <= drugConfig.policeAlert then
            TriggerEvent('as-police:server:sendAlert', 'drugActivity', coords, 'Drug sale to NPC detected', {
                drug = drugConfig.label,
                price = '$' .. price
            })
        end
    end
end)

-- Notify police
function NotifyPolice(coords, message)
    if not Config.Police.notifyOnSell then return end
    
    local police = {}
    for _, job in ipairs(Config.PoliceJobs) do
        local players = AS.Server.GetPlayersWithJob(job)
        for _, playerId in ipairs(players) do
            table.insert(police, playerId)
        end
    end
    
    if #police == 0 then return end
    
    for _, cop in ipairs(police) do
        TriggerClientEvent('ox_lib:notify', cop, {
            title = 'Drug Activity',
            description = message,
            type = 'inform',
            duration = 8000
        })
        
        TriggerClientEvent('as-drugs:client:policeAlert', cop, coords)
    end
end

-- Discord logging
function SendLog(webhook, data)
    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({
        username = 'AS Drugs',
        embeds = {{
            title = data.title,
            color = data.color,
            fields = data.fields,
            timestamp = data.timestamp,
            footer = {text = 'AS Framework'}
        }}
    }), {['Content-Type'] = 'application/json'})
end
