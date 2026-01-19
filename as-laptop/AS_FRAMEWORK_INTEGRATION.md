# AS Framework Integration Guide

## ✅ Integrated Features

### **AS Core Integration**
The laptop now fully integrates with your AS Framework:

```lua
-- Client-side AS Core object
local AS = exports['as-core']:GetCoreObject()

-- Server-side AS Core object  
local AS = exports['as-core']:GetCoreObject()
```

### **Framework Functions Used**

#### **Client Side:**
- `AS.Client.GetPlayerData()` - Get player data including money
- `AS.Notify(message, type)` - Show notifications to player
- Player data structure: `player.money.cash`

#### **Server Side:**
- `AS.Server.GetPlayer(source)` - Get player object
- `player.getMoney('cash')` - Get player cash amount
- `player.removeMoney('cash', amount)` - Remove money from player
- `player.addItem(item, count)` - Add item to inventory (if using as-inventory)
- `player.citizenid` - Get player identifier
- `player.job` - Get player job for permissions

### **Configuration**

Set in `config.lua`:
```lua
Config.Framework = 'as' -- Use AS Framework
Config.Inventory = 'ox_inventory' -- Can use 'ox_inventory' or 'as-inventory'
```

### **Inventory Options**

1. **ox_inventory** (Recommended - Most Compatible)
   ```lua
   Config.Inventory = 'ox_inventory'
   ```
   - Uses `exports.ox_inventory:Search()`
   - Uses `exports.ox_inventory:AddItem()`
   
2. **as-inventory** (If you have custom AS inventory)
   ```lua
   Config.Inventory = 'as-inventory'
   ```
   - Uses `player.hasItem()`
   - Uses `player.addItem()`

### **Admin Permissions**

The laptop checks for AS Framework admin access:

```lua
-- Job-based permission
if player.job.name == 'admin' or player.job.name == 'owner' then
    hasPermission = true
end

-- ACE permission
if IsPlayerAceAllowed(source, 'as.admin') then
    hasPermission = true
end
```

### **Money System**

Blackmarket purchases use AS Framework money:
```lua
-- Get player cash
local cash = player.getMoney('cash')

-- Remove money for purchase
player.removeMoney('cash', amount)
```

### **Notifications**

Notifications use AS Framework native notify:
```lua
AS.Notify('Purchase successful', 'success')
AS.Notify('Insufficient funds', 'error')
AS.Notify('Email sent', 'info')
```

## 🎯 Quick Start

1. **Ensure as-core is started:**
   ```cfg
   ensure as-core
   ensure as-laptop
   ```

2. **Configure framework:**
   ```lua
   -- config.lua
   Config.Framework = 'as'
   Config.Inventory = 'ox_inventory' -- or 'as-inventory'
   ```

3. **Give laptop to players:**
   ```
   /givelaptop [player_id]
   ```

4. **Players open laptop:**
   - Press `F6` key
   - Or type `/laptop` command

## 🔄 Fallback Support

If AS Framework is not available, the laptop automatically falls back to:
- NUI-based notifications
- Generic player identification
- Standalone money handling

## 📝 Notes

- The laptop checks if `as-core` resource is started before loading AS functions
- All AS Framework calls are wrapped in safety checks
- Compatible with other frameworks (ox, qb, esx) by changing `Config.Framework`
- Works seamlessly with ox_inventory regardless of framework choice

## ✨ Features Working with AS Framework

✅ Money deduction for blackmarket purchases  
✅ Item delivery to player inventory  
✅ AS Framework notifications  
✅ Player job-based permissions  
✅ ACE permission support  
✅ Player identifier tracking  
✅ Email system with player data  
✅ Notes system with player persistence  

---

**All integration complete!** The laptop is now fully compatible with your AS Framework while maintaining support for other frameworks. 🎉
