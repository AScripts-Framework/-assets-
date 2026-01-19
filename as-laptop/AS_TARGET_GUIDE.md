# AS-Target Integration Guide

## 🎯 Overview

The AS Laptop now fully integrates with **as-target**, allowing players to interact with laptop props placed anywhere in the world.

## ✅ Features

### **Automatic Prop Detection**
The laptop automatically detects and adds target options to these laptop models:
- `prop_laptop_01a`
- `prop_laptop_02_closed`
- `prop_laptop_lester`
- `prop_laptop_lester2`
- `v_res_laptop`
- `hei_prop_hst_laptop`
- `prop_cs_laptop_01`

### **How It Works**

1. **Enable as-target** in config:
   ```lua
   Config.UseTarget = true
   ```

2. **Players approach any laptop prop** in the world

3. **Target option appears**: "Use Laptop" with laptop icon

4. **Click to open** the laptop interface

## 📍 Fixed Laptop Locations

You can create permanent laptop locations around the map:

```lua
Config.LaptopLocations = {
    Enabled = true,
    Locations = {
        -- Library
        {
            coords = vector3(-548.17, -203.87, 38.22),
            heading = 210.0,
            blip = {
                enabled = true,
                sprite = 521,
                color = 3,
                scale = 0.7,
                label = 'Public Laptop'
            }
        },
        -- Internet Cafe
        {
            coords = vector3(265.08, -1261.25, 29.29),
            heading = 180.0,
            blip = {
                enabled = true,
                sprite = 521,
                color = 3,
                scale = 0.7,
                label = 'Internet Cafe'
            }
        },
    }
}
```

## 🔧 Configuration

### **Enable/Disable**
```lua
Config.UseTarget = true -- Enable as-target integration
```

### **Custom Models**
Add or remove laptop models:
```lua
Config.TargetModels = {
    'prop_laptop_01a',
    'your_custom_laptop_model',
}
```

### **Interaction Distance**
The default interaction distance is 2.5 units, configured in the client code.

## 🎮 Usage Examples

### **Public Laptops**
Place laptops in:
- Libraries
- Internet cafes
- Hotels
- Offices
- Police stations
- Hospitals

### **Private Laptops**
- Home computers
- Business workstations
- Underground hideouts
- Gang safehouses

### **Special Access**
You can combine with as-target conditions:
```lua
canInteract = function(entity, distance, coords, name, bone)
    -- Only allow if player has laptop item
    local hasItem = exports.ox_inventory:Search('count', 'laptop') > 0
    return hasItem and not laptopOpen
end
```

## 🔄 Fallback Mode

If as-target is not installed or `Config.UseTarget = false`, the system falls back to:
- Marker-based interaction (3D markers)
- Text UI prompts
- Manual key press (E key)

## 🚀 Installation

1. **Ensure as-target is installed and started**
   ```cfg
   ensure as-target
   ensure as-laptop
   ```

2. **Configure in config.lua**
   ```lua
   Config.UseTarget = true
   ```

3. **Place laptop props** using your map editor or resource

4. **Players can interact** automatically with any laptop prop

## 📝 Events

### **Client Event**
```lua
-- Triggered when player uses target on laptop
RegisterNetEvent('as-laptop:client:useLaptop', function()
    OpenLaptop()
end)
```

## 🎯 Target Options

The target system adds these options:
- **Icon**: `fas fa-laptop`
- **Label**: "Use Laptop"
- **Type**: Client event
- **Event**: `as-laptop:client:useLaptop`
- **Distance**: 2.5 units

## 💡 Tips

1. **Don't require item**: Set `Config.RequireItem = false` for public laptops
2. **Add blips**: Enable blips in `Config.LaptopLocations` for easy finding
3. **Multiple locations**: Add as many laptop locations as needed
4. **Custom restrictions**: Modify `canInteract` function for job/gang restrictions

## 🐛 Troubleshooting

**Target not showing:**
- Ensure as-target is started before as-laptop
- Check console for errors
- Enable debug: `Config.Admin.Debug = true`

**Can't interact:**
- Check if `Config.UseTarget = true`
- Verify as-target resource is running
- Make sure laptop model is in `Config.TargetModels`

**No laptop item check:**
- Target will still work without item if `Config.RequireItem = false`
- For public laptops, disable item requirement

---

**AS-Target integration complete!** Players can now interact with laptop props anywhere in the world. 🎉
