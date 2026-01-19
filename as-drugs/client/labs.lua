local AS = exports['as-core']:GetCoreObject()

-- Load lab IPLs
CreateThread(function()
    for _, lab in ipairs(Config.Labs) do
        if lab.ipl then
            RequestIpl(lab.ipl)
        end
        
        -- Create blip
        if lab.blip and lab.blip.enabled then
            local blip = AddBlipForCoord(lab.entrance.x, lab.entrance.y, lab.entrance.z)
            SetBlipSprite(blip, lab.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.8)
            SetBlipColour(blip, lab.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(lab.blip.label)
            EndTextCommandSetBlipName(blip)
        end
    end
end)

-- Setup lab interactions
CreateThread(function()
    Wait(1000) -- Wait for as-target to load
    
    for i, lab in ipairs(Config.Labs) do
        -- Crafting station
        exports['as-target']:AddBoxZone('drug_lab_craft_' .. i, lab.coords, 2.0, 2.0, {
            name = 'drug_lab_craft_' .. i,
            heading = lab.heading,
            debugPoly = false,
            minZ = lab.coords.z - 1.0,
            maxZ = lab.coords.z + 2.0,
        }, {
            options = {
                {
                    name = 'lab_craft',
                    icon = 'fas fa-flask',
                    label = 'Craft Drugs',
                    onSelect = function()
                        OpenCraftingMenu(i)
                    end,
                }
            },
            distance = 3.0
        })
        
        -- Lab storage
        local storageCoords = vector3(lab.coords.x + 2.0, lab.coords.y, lab.coords.z)
        exports['as-target']:AddBoxZone('drug_lab_storage_' .. i, storageCoords, 1.5, 1.5, {
            name = 'drug_lab_storage_' .. i,
            heading = lab.heading,
            debugPoly = false,
            minZ = storageCoords.z - 1.0,
            maxZ = storageCoords.z + 1.0,
        }, {
            options = {
                {
                    name = 'lab_storage',
                    icon = 'fas fa-box',
                    label = 'Lab Storage',
                    onSelect = function()
                        exports.ox_inventory:openInventory('stash', 'drug_lab_' .. i)
                    end,
                }
            },
            distance = 2.0
        })
    end
end)

-- Open crafting menu
function OpenCraftingMenu(labIndex)
    local lab = Config.Labs[labIndex]
    local options = {}
    
    for recipeIndex, recipe in ipairs(lab.crafting) do
        -- Build input string
        local inputStr = ''
        for i, input in ipairs(recipe.input) do
            inputStr = inputStr .. input.count .. 'x ' .. input.item
            if i < #recipe.input then
                inputStr = inputStr .. ', '
            end
        end
        
        -- Build output string
        local outputStr = recipe.output.count .. 'x ' .. recipe.output.item
        
        table.insert(options, {
            title = outputStr,
            description = 'Requires: ' .. inputStr,
            icon = 'flask',
            onSelect = function()
                StartCrafting(labIndex, recipeIndex)
            end
        })
    end
    
    exports['as-core']:ShowContext({
        id = 'drug_lab_crafting',
        title = lab.name .. ' - Crafting',
        options = options
    })
end

-- Start crafting
function StartCrafting(labIndex, recipeIndex)
    local lab = Config.Labs[labIndex]
    local recipe = lab.crafting[recipeIndex]
    
    -- Show progress with minigame
    local success = false
    
    if Config.UseMinigames and recipe.minigame then
        if recipe.minigame == 'skillcheck' then
            success = lib.skillCheck(Config.Minigames.skillcheck.difficulty, {'w', 'a', 's', 'd'})
        elseif recipe.minigame == 'thermite' then
            success = exports['ps-ui']:Thermite(function(result)
                return result
            end, Config.Minigames.thermite.time, Config.Minigames.thermite.gridsize, Config.Minigames.thermite.incorrectBlocks)
        else
            success = true
        end
    else
        success = exports['as-core']:ShowProgressCircle({
            duration = recipe.duration,
            position = 'bottom',
            label = 'Crafting...',
            useWhileDead = false,
            canCancel = true,
            disable = {
                move = true,
                car = true,
                combat = true,
            },
            anim = {
                dict = 'anim@amb@business@coc@coc_unpack_cut@',
                clip = 'fullcut_cycle_v6_cokecutter',
            },
        })
    end
    
    if success then
        TriggerServerEvent('as-drugs:server:craftDrug', labIndex, recipeIndex)
    else
        exports['as-core']:ShowNotification({
            title = 'Failed',
            description = 'You failed to craft the drug',
            type = 'error'
        })
    end
end
