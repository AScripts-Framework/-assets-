# 💊 AS-Drugs

A comprehensive drug system for FiveM featuring selling, crafting, NPC dealers, IPL-loaded labs, and realistic drug effects.

## Features

### 🌿 Drug Types
- **Weed** - Basic cannabis ($50-100)
- **Weed Brick** - Packaged weed (1kg, $800-1200)
- **Cocaine** - Pure white powder ($150-250)
- **Cocaine Brick** - Bulk cocaine (1kg, $2500-3500)
- **Methamphetamine** - Crystal meth ($200-300)
- **LSD** - Psychedelic tabs ($75-150)

### 🏭 Drug Labs (IPL)
Three fully-functioning drug labs with IPL interiors:
- **Weed Farm** - Grow and package weed products
- **Cocaine Lab** - Process coca leaves into cocaine
- **Meth Lab** - Cook methamphetamine

**Features:**
- Crafting stations with as-target integration
- Lab storage stashes (ox_inventory)
- Minigame integration (skillcheck/thermite)
- Police alert system (30% chance)
- Recipe-based crafting system

### 👤 NPC Dealers
Buy raw materials from strategically placed dealers:
- **Street Dealer** - Sells weed seeds & LSD paper
- **Chemical Supplier** - Sells coca leaves, pseudoephedrine, and chemicals

**Features:**
- Spawned NPCs with blips (configurable)
- as-target interaction menus
- Context menu purchasing
- Police alert system

### 💰 Street Selling
Sell drugs to NPCs on the street:
- Approach any NPC to make a sale
- 5-second cooldown between sales
- Animations and progress bars
- Zone-based price multipliers
- Random success/failure
- Police alert system

**Selling Zones:**
- **Grove Street** - 1.0x price, 15% police alert
- **Mirror Park** - 1.2x price, 20% police alert
- **Vespucci Beach** - 0.9x price, 10% police alert
- **Sandy Shores** - 0.8x price, 5% police alert

### 👮 Police System
- Automatic alerts on drug activity
- Map blips showing approximate location
- 300m radius alert zone
- 60-second blip duration
- Configurable alert chances per drug
- Notifications for police/sheriff jobs

### 🎭 Drug Effects
Realistic visual and gameplay effects when consuming drugs:
- **Walk Styles** - Drunk, stumbling animations
- **Screen Effects** - DrugsMichael, ChopVision, etc.
- **Speed Boost** - Cocaine increases run speed
- **Health Regen** - Meth regenerates health over time
- **Armor Boost** - Temporary armor increase
- **Hallucinations** - LSD spawns random peds
- **Timed Effects** - 60-120 second duration

### 📊 Discord Logging
- Drug sales logged to webhook
- Crafting activity tracked
- Police alerts logged
- Dealer purchases recorded

## Installation

### 1. Download & Extract
```bash
cd resources
git clone <repository-url> as-drugs
```

### 2. Database Setup
Run the SQL file to create optional tracking tables:
```bash
mysql -u username -p database_name < as-drugs/database.sql
```

### 3. ox_inventory Items
Add the items from `database.sql` to your `ox_inventory/data/items.lua` file.

### 4. Server Config
Add to your `server.cfg`:
```cfg
ensure as-core
ensure as-target
ensure ox_lib
ensure ox_inventory
ensure as-drugs
```

### 5. Configuration
Edit `shared/config.lua` to customize:
- Drug prices and effects
- Lab locations and recipes
- Dealer locations and inventory
- Selling zones and multipliers
- Police alert chances
- Minigame settings
- Discord webhook URLs

## Usage

### Commands
- `/selldrugs` - Start selling drugs to NPCs (or press F7)

### Selling Drugs
1. Use `/selldrugs` command
2. Walk up to any NPC
3. Press **E** to make a sale
4. Press **X** to stop selling

### Buying Materials
1. Find a dealer NPC (check config for locations)
2. Target the NPC with as-target
3. Select "Talk to Dealer"
4. Purchase materials from the menu

### Crafting Drugs
1. Go to a drug lab (marked on map if enabled)
2. Target the crafting station
3. Select "Craft Drugs"
4. Choose a recipe
5. Complete the minigame (if enabled)

### Lab Storage
- Target storage areas in labs
- Access stashes with ox_inventory
- Store materials and finished products

## Configuration

### Drug Configuration
```lua
Config.Drugs = {
    weed = {
        price = {min = 50, max = 100},
        sellChance = 85,
        policeAlertChance = 10,
        effects = {
            walkStyle = 'move_m@drunk@slightlydrunk',
            screenEffect = 'DrugsMichaelAliensFight',
            duration = 60,
        }
    }
}
```

### Lab Configuration
```lua
Config.DrugLabs = {
    weed_farm = {
        name = 'Weed Farm',
        coords = vector3(1066.0, -3183.3, -39.2),
        ipl = 'bkr_biker_interior_placement_interior_0_biker_dlc_int_01_milo',
        blip = {enabled = true, sprite = 496, color = 2},
        recipes = {
            {input = 'weed_seed', inputAmount = 10, output = 'weed', outputAmount = 5, time = 10}
        }
    }
}
```

### Dealer Configuration
```lua
Config.Dealers = {
    street_dealer = {
        name = 'Street Dealer',
        coords = vector4(1.35, -1080.43, 29.2, 70.0),
        model = 'g_m_m_chicold_01',
        items = {
            {name = 'weed_seed', price = 25, label = 'Weed Seeds'},
            {name = 'lsd_paper', price = 50, label = 'Blotter Paper'}
        }
    }
}
```

### Selling Zones
```lua
Config.SellingZones = {
    grove_street = {
        name = 'Grove Street',
        coords = vector3(111.55, -1961.51, 21.33),
        radius = 150.0,
        priceMultiplier = 1.0,
        policeAlertChance = 15
    }
}
```

## Dependencies

### Required
- [as-core](https://github.com/yourusername/as-core) - Core framework
- [as-target](https://github.com/yourusername/as-target) - Targeting system
- [ox_lib](https://github.com/overextended/ox_lib) - UI library
- [ox_inventory](https://github.com/overextended/ox_inventory) - Inventory system
- [oxmysql](https://github.com/overextended/oxmysql) - Database connector

### Optional
- [ps-ui](https://github.com/Project-Sloth/ps-ui) - For thermite minigame

## Exports

### Client Exports

#### Start Selling
```lua
exports['as-drugs']:StartSelling()
```

#### Stop Selling
```lua
exports['as-drugs']:StopSelling()
```

#### Apply Drug Effects
```lua
exports['as-drugs']:ApplyDrugEffects(drugName)
```

#### Remove Drug Effects
```lua
exports['as-drugs']:RemoveDrugEffects()
```

### Server Exports

#### Sell Drug to Player
```lua
exports['as-drugs']:SellDrug(sellerId, buyerId, drugType, amount)
```

#### Craft Drug
```lua
exports['as-drugs']:CraftDrug(playerId, recipe)
```

#### Notify Police
```lua
exports['as-drugs']:NotifyPolice(coords, drugType)
```

## Events

### Client Events

#### Start Drug Effect
```lua
TriggerEvent('as-drugs:client:useDrug', drugName)
```

#### Police Alert
```lua
TriggerEvent('as-drugs:client:policeAlert', coords, drugType)
```

### Server Events

#### Sell to NPC
```lua
TriggerServerEvent('as-drugs:server:sellToNPC', drugType, amount, price)
```

#### Buy from Dealer
```lua
TriggerServerEvent('as-drugs:server:buyFromDealer', dealerId, itemName, amount)
```

#### Craft Drug
```lua
TriggerServerEvent('as-drugs:server:craftDrug', labId, recipeIndex)
```

## IPL Information

The resource uses the following IPLs for drug labs:
- `bkr_biker_interior_placement_interior_0_biker_dlc_int_01_milo` - Weed Farm
- `bkr_biker_interior_placement_interior_1_biker_dlc_int_01_milo` - Cocaine Lab
- `bkr_biker_interior_placement_interior_2_biker_dlc_int_01_milo` - Meth Lab

These are automatically loaded when the resource starts.

## Troubleshooting

### NPCs not spawning
- Ensure as-target is started before as-drugs
- Check console for errors
- Verify NPC models exist in your game files

### Items not working
- Ensure ox_inventory items are added to `items.lua`
- Restart ox_inventory after adding items
- Check item names match exactly

### Effects not applying
- Ensure walkstyle and screen effect names are valid
- Check console for errors
- Verify drug name matches config

### Police not getting alerts
- Check job names in config match your framework
- Ensure players have police/sheriff job
- Verify police alert chance is not 0

### Crafting not working
- Ensure players have required items
- Check console for errors
- Verify recipe configuration is correct
- Test with minigames disabled first

## Preview

Check `html/preview.html` for a visual preview of the system.

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

## Credits

**Author:** Your Name  
**Version:** 1.0.0  
**License:** MIT

---

Made with 💊 for the AS Framework
