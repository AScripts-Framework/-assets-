local AS = exports['as-core']:GetCoreObject()

-- Load IPLs for labs
CreateThread(function()
    for _, lab in ipairs(Config.Labs) do
        if lab.ipl then
            RequestIpl(lab.ipl)
        end
    end
end)

-- Register lab stashes
if GetResourceState('ox_inventory') == 'started' then
    for i, lab in ipairs(Config.Labs) do
        exports.ox_inventory:RegisterStash('drug_lab_' .. i, lab.name .. ' Storage', 100, 500000, true)
    end
end

-- Craft drug
RegisterNetEvent('as-drugs:server:craftDrug', function(labIndex, recipeIndex)
    local src = source
    local player = AS.Server.GetPlayer(src)
    
    if not player then return end
    
    local lab = Config.Labs[labIndex]
    local recipe = lab.crafting[recipeIndex]
    
    if not lab or not recipe then return end
    
    -- Check if player has all required items
    for _, input in ipairs(recipe.input) do
        local item = exports.ox_inventory:GetItem(src, input.item, nil, true)
        if not item or item < input.count then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Missing Items',
                description = 'You need ' .. input.count .. 'x ' .. input.item,
                type = 'error'
            })
            return
        end
    end
    
    -- Remove input items
    for _, input in ipairs(recipe.input) do
        exports.ox_inventory:RemoveItem(src, input.item, input.count)
    end
    
    -- Give output item
    exports.ox_inventory:AddItem(src, recipe.output.item, recipe.output.count)
    
    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Crafted',
        description = 'You crafted ' .. recipe.output.count .. 'x ' .. recipe.output.item,
        type = 'success'
    })
    
    -- Log crafting
    if Config.EnableLogging and Config.WebhookURL ~= '' then
        local AS = exports['as-core']:GetCoreObject()
        SendLog(Config.WebhookURL, {
            title = 'Drug Crafting',
            color = 3066993, -- Green
            fields = {
                {name = 'Player', value = player.getName(), inline = true},
                {name = 'Lab', value = lab.name, inline = true},
                {name = 'Output', value = recipe.output.count .. 'x ' .. recipe.output.item, inline = true},
            },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%S')
        })
    end
    
    -- Police alert chance
    if Config.Police.notifyOnCraft and math.random(100) <= 30 then
        TriggerEvent('as-police:server:sendAlert', 'drugActivity', lab.coords, 'Drug manufacturing detected', {
            location = lab.name,
            activity = 'Drug production'
        })
    end
end)

-- Buy item from dealer
RegisterNetEvent('as-drugs:server:buyFromDealer', function(dealerIndex, itemIndex)
    local src = source
    local player = AS.Server.GetPlayer(src)
    
    if not player then return end
    
    local dealer = Config.Dealers[dealerIndex]
    local dealerItem = dealer.items[itemIndex]
    
    if not dealer or not dealerItem then return end
    
    -- Check if player has money
    if player.getMoney('cash') < dealerItem.price then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Not Enough Money',
            description = 'You need $' .. dealerItem.price,
            type = 'error'
        })
        return
    end
    
    -- Check stock (optional - can be removed for infinite stock)
    -- For now, infinite stock
    
    -- Remove money
    player.removeMoney('cash', dealerItem.price)
    
    -- Give item
    exports.ox_inventory:AddItem(src, dealerItem.item, 1)
    
    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Purchased',
        description = 'Bought ' .. dealerItem.item .. ' for $' .. dealerItem.price,
        type = 'success'
    })
end)

-- Notify police function
function NotifyPolice(coords, message)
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
