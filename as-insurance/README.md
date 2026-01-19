# AS Insurance - Vehicle Insurance System

## Features
- ✅ **Multi-Framework Support**: AS-Core, QB-Core & ESX
- ✅ **Auto-Detection**: Automatically detects your framework
- ✅ 3 Insurance Plans (Basic, Standard, Premium)
- ✅ Automated Claims System
- ✅ 30-Day Coverage Period
- ✅ Daily Claim Limits
- ✅ Auto-Expiry System
- ✅ Modern UI Interface
- ✅ NPC Insurance Agent
- ✅ Browser Demo Mode

## Installation

1. **Add to resources folder**
   ```
   resources/[assets]/as-insurance/
   ```

2. **Configure Framework** in `config.lua`:
   ```lua
   Config.Framework = 'auto' -- Auto-detect (recommended)
   -- OR force a specific framework:
   -- Config.Framework = 'as-core'
   -- Config.Framework = 'qb-core'
   -- Config.Framework = 'esx'
   ```

3. **Add to server.cfg**:
   ```
   ensure as-insurance
   ```

4. **Database**: Automatic table creation on first start

## Framework Support

### AS-Core
- Uses `exports['as-core']:GetCoreObject()`
- Player functions: `AS.GetPlayer(source)`
- Notifications: `as-core:notify` event

### QB-Core
- Uses `exports['qb-core']:GetCoreObject()`
- Player functions: `QBCore.Functions.GetPlayer(source)`
- Notifications: `QBCore.Functions.Notify()`

### ESX
- Uses `exports['es_extended']:getSharedObject()`
- Player functions: `ESX.GetPlayerFromId(source)`
- Notifications: `ESX.ShowNotification()`

## Demo Mode

Open `html/demo.html` in your browser to test the UI:
- Interactive insurance purchasing
- Mock claim filing system
- Persistent demo data (localStorage)
- Full UI functionality preview

## Configuration

### Insurance NPC Location
Default: Legion Square Insurance Office
```lua
Config.InsuranceNPC.coords = vector4(-1082.09, -247.54, 37.76, 206.93)
```

### Insurance Plans
- **Basic**: $5,000 - 50% coverage, $1,000 deductible
- **Standard**: $10,000 - 75% coverage, $500 deductible  
- **Premium**: $20,000 - 100% coverage, no deductible

### Claim Settings
- Cooldown: 1 hour between claims
- Max Claims: 3 per day
- Processing Time: 5 minutes

## Usage

1. **Go to Insurance NPC** (marked on map with blip)
2. **Press E** to open insurance menu
3. **Purchase** a plan for your vehicle
4. **File Claims** when vehicle is damaged/destroyed
5. **Receive Payout** based on coverage level

## Commands

None required - all interactions via NPC

## Dependencies

- QB-Core or ESX
- oxmysql

## Support

Compatible with:
- QB-Core (latest)
- ESX Legacy
- oxmysql

## License

All rights reserved - AS Scripts 2026
