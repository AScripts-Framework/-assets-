# 🖥️ AS Laptop

**Version:** 1.0.0  
**Framework:** AS Framework (Compatible with OX Core, QBCore & ESX)  
**Inventory:** ox_inventory (Compatible with as-inventory, qb-inventory & qs-inventory)

A highly immersive and configurable MacBook-style laptop system for FiveM featuring a stunning UI, functional apps, and complete framework integration.

---

## ✨ Features

### 🌐 **Web Browser**
- Full search functionality
- URL navigation
- Quick links to popular sites
- Realistic macOS-style interface

### 🕵️ **Dark Market**
- Underground marketplace for illegal items
- Category filtering (Tools, Electronics, Ammunition, Protection)
- Real-time balance display
- Secure transactions via ox_inventory
- Configurable items, prices, and stock

### 📧 **Email System**
- Send emails to other players by ID
- Inbox with unread indicators
- Compose new emails
- Email history and sent folder
- NPC/System email support

### 📝 **Notes App**
- Create and save personal notes
- Auto-save functionality
- Character limit protection
- Note history with timestamps
- Share notes with other players (configurable)

### 🧮 **Calculator**
- Fully functional calculator
- Basic arithmetic operations
- macOS-inspired design
- Smooth animations

### ⚙️ **Settings**
- Toggle animations
- Notification preferences
- Privacy settings
- Customizable UI options

### 🎯 **AS-Target Integration**
- Interact with laptop props in the world
- Supports 7+ common laptop models
- Automatic detection and targeting
- Optional fixed laptop locations with blips
- Compatible with both as-target and standalone interaction

---

## 🎨 Design

- **MacBook Frame:** Realistic laptop bezel with camera
- **macOS UI:** Menu bar, dock with hover effects, window controls
- **Glass Effects:** Backdrop blur and modern transparency
- **Smooth Animations:** Laptop opening, app transitions, notifications
- **Responsive:** Scales beautifully on all screen sizes
- **Future-Ready:** Component architecture compatible with as-phone and as-tablet

---

## 📦 Installation

### 1. **Download & Extract**
```bash
# Place as-laptop in your resources folder
[assets]/as-laptop/
```

### 2. **Install Dependencies**
Ensure you have `ox_inventory` installed and running:
```lua
ensure ox_inventory
```

### 3. **Add Laptop Item**
Add the following to `ox_inventory/data/items.lua`:

```lua
['laptop'] = {
    label = 'Laptop',
    weight = 2000,
    stack = false,
    close = true,
    description = 'A portable computer for browsing and communication',
    client = {
        image = 'laptop.png'
    }
}
```

### 4. **Configure Framework**
Edit `as-laptop/config.lua`:

```lua
Config.Framework = 'ox' -- Options: 'ox', 'qb', 'esx', 'standalone'
Config.Inventory = 'ox_inventory' -- Your inventory system
Config.LaptopItem = 'laptop' -- Item name in inventory
```

### 5. **Start Resource**
Add to your `server.cfg`:
```cfg
ensure as-laptop
```

### 6. **Restart Server**
```bash
restart as-laptop
# or
ensure as-laptop
```

---

## ⚙️ Configuration

### **General Settings**
```lua
Config.Framework = 'as' -- Framework: 'as', 'ox', 'qb', 'esx', 'standalone'
Config.Inventory = 'ox_inventory' -- Inventory: 'ox_inventory', 'as-inventory', 'qb-inventory', 'qs-inventory'
Config.LaptopItem = 'laptop' -- Item name
Config.OpenKey = 'F6' -- Keybind to open (or false to disable)
Config.OpenCommand = 'laptop' -- Command to open (or false to disable)
Config.RequireItem = true -- Require laptop item to open
Config.CloseOnDeath = true -- Auto-close on death
Config.CloseInVehicle = false -- Auto-close in vehicle
Config.EnableAnimations = true -- Tablet animation
Config.UseTarget = true -- Use as-target for prop interaction
```

### **AS-Target Integration**
```lua
-- Automatically works with these laptop models:
Config.TargetModels = {
    'prop_laptop_01a',
    'prop_laptop_02_closed',
    'prop_laptop_lester',
    'prop_laptop_lester2',
    'v_res_laptop',
    'hei_prop_hst_laptop',
    'prop_cs_laptop_01',
}
```

Players can walk up to any laptop prop in the world and interact with it using as-target.

### **Fixed Laptop Locations (Optional)**
```lua
Config.LaptopLocations = {
    Enabled = true, -- Enable fixed locations
    Locations = {
        {
            coords = vector3(-548.17, -203.87, 38.22),
            heading = 210.0,
            blip = { enabled = true, sprite = 521, color = 3 }
        },
    }
}
```

### **UI Settings**
```lua
Config.UI = {
    EnabledApps = {
        browser = true,
        blackmarket = true,
        email = true,
        notes = true,
        calculator = true,
        settings = true,
    },
    NotificationDuration = 3000,
    NotificationPosition = 'top-right',
    DockPosition = 'bottom',
    EnableGlassEffect = true,
    EnableAnimations = true,
}
```

### **Blackmarket Configuration**
```lua
Config.Blackmarket = {
    Enabled = true,
    RequireEncryptedLaptop = false, -- Require special laptop
    EncryptedLaptopItem = 'encrypted_laptop',
    
    Items = {
        {
            item = 'lockpick',
            name = 'Lockpick',
            description = 'Professional lockpicking tool',
            price = 150,
            icon = 'fas fa-key',
            category = 'tools',
        },
        -- Add more items here...
    },
}
```

### **Email Settings**
```lua
Config.Email = {
    Enabled = true,
    MaxEmailsPerPlayer = 100,
    DeleteAfterDays = 30,
    AllowPlayerToPlayer = true,
    AllowNPCEmails = true,
}
```

### **Notes Settings**
```lua
Config.Notes = {
    Enabled = true,
    MaxNotesPerPlayer = 50,
    MaxNoteLength = 5000,
    AutoSave = true,
    AutoSaveDelay = 2000,
    ShareNotes = true,
}
```

### **Permissions**
```lua
Config.Permissions = {
    Blackmarket = {
        enabled = true,
        jobs = {}, -- Restrict to specific jobs
        gangs = {},
        minLevel = 0,
    },
}
```

### **Webhook Logging**
```lua
Config.Webhooks = {
    Enabled = false,
    BlackmarketPurchase = 'YOUR_DISCORD_WEBHOOK_URL',
    EmailSent = 'YOUR_DISCORD_WEBHOOK_URL',
    LaptopOpened = 'YOUR_DISCORD_WEBHOOK_URL',
}
```

### **Localization**
```lua
Config.Locale = 'en'

Config.Locales = {
    en = {
        laptop_opened = 'Laptop opened',
        no_laptop = 'You don\'t have a laptop',
        purchase_success = 'Purchase successful',
        insufficient_funds = 'Insufficient funds',
        -- Add more translations...
    }
}
```

---

## 🎮 Usage

### **Commands**
```bash
/laptop - Open/close laptop
/givelaptop [id] - Give laptop to player (Admin only)
```

### **Keybinds**
- **F6** - Open/close laptop (configurable in config.lua)
- **ESC** - Close laptop

### **Exports**
```lua
-- Open laptop programmatically
exports['as-laptop']:OpenLaptop()

-- Close laptop
exports['as-laptop']:CloseLaptop()

-- Check if laptop is open
local isOpen = exports['as-laptop']:IsLaptopOpen()
```

---

## 🛠️ Customization

### **Adding Blackmarket Items**
Edit `config.lua` and add items to `Config.Blackmarket.Items`:

```lua
{
    item = 'item_spawn_name',
    name = 'Display Name',
    description = 'Item description',
    price = 1000,
    icon = 'fas fa-icon-name', -- Font Awesome icon
    category = 'tools', -- tools, electronics, ammunition, protection
}
```

### **Custom Categories**
Add categories to `Config.Blackmarket.Categories`:

```lua
{ id = 'weapons', name = 'Weapons' },
{ id = 'drugs', name = 'Drugs' },
```

### **Disable Apps**
Set to `false` in `Config.UI.EnabledApps`:

```lua
EnabledApps = {
    browser = true,
    blackmarket = false, -- Disabled
    email = true,
}
```

---

## 📱 Future Compatibility

This laptop system is built with a component-based architecture designed to be compatible with future `as-phone` and `as-tablet` resources. The UI components, styling, and functionality can be easily shared across devices.

---

## 🐛 Troubleshooting

### **Laptop won't open**
- Ensure you have the laptop item in your inventory
- Check `Config.RequireItem` is set correctly
- Verify ox_inventory is running: `ensure ox_inventory`

### **Items not appearing in blackmarket**
- Check `Config.Blackmarket.Items` in config.lua
- Ensure items exist in ox_inventory

### **Money not deducting**
- Verify `Config.Framework` matches your server
- Check ox_inventory integration
- Enable debug mode: `Config.Admin.Debug = true`

### **NUI won't display**
- Clear FiveM cache: `%localappdata%/FiveM/FiveM Application Data/cache`
- Check browser console (F8) for errors
- Ensure all files are in correct folders

---

## 📝 Support & Updates

**Debug Mode:** Enable in config.lua
```lua
Config.Admin.Debug = true
```

**Console Logging:** All actions are logged when enabled
```lua
Config.Admin.EnableLogging = true
```

---

## 📄 License

This resource is part of the AS Framework ecosystem.

---

## 🙏 Credits

- **UI Design:** Inspired by macOS Big Sur
- **Framework:** Built for OX Core
- **Icons:** Font Awesome

---

**Enjoy your new laptop system! 🎉**
