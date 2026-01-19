# AS Framework - Device Suite

Complete ecosystem of synchronized devices for FiveM roleplay servers.

## 📱 AS-Phone (iPhone 17 Pro Max)
**Dynamic Island Feature** - Live notifications and call status
- **Location**: `[assets]/as-phone/`
- **Demo**: `html/demo.html`
- **Command**: `/phone` or press `M`
- **Features**:
  - Dynamic Island with live notifications
  - Phone dialer with keypad
  - Messages with unread indicators
  - Contacts with favorites
  - Notes synced with laptop/tablet
  - Camera with photo capture
  - Weather, Maps, Bank, Marketplace
  - Settings with Wi-Fi, Bluetooth, Battery
  - Battery system with charging
  - iOS 17 design with status bar

## 💻 AS-Laptop (MacBook Pro)
**Immersive MacBook UI** - Desktop experience
- **Location**: `[assets]/as-laptop/`
- **Demo**: `html/demo.html`
- **Command**: `/laptop` or press `F6`
- **Features**:
  - macOS-style menu bar and dock
  - Browser with search
  - Blackmarket with purchases
  - Email system (player-to-player)
  - Notes with persistence
  - Calculator (fully functional)
  - Settings configuration
  - AS-Target integration (7 laptop models)
  - Clock with live time

## 📲 AS-Tablet (iPad Pro 13")
**Full iPad Experience** - Professional tablet interface
- **Location**: `[assets]/as-tablet/`
- **Demo**: `html/demo.html`
- **Command**: `/tablet` or press `U`
- **Features**:
  - iPad Pro design with widgets
  - Widget column (Clock, Weather, Quick Notes)
  - Mail app synced with laptop
  - Files manager
  - Notes editor with sidebar
  - Photos gallery
  - Maps with GPS
  - Safari browser
  - Calendar, Weather, Stocks, News
  - Settings panel
  - Dock with quick access

## 🔗 Integration Features

All three devices are **fully synchronized**:
- ✅ Notes sync across all devices
- ✅ Email/Messages shared between laptop and tablet
- ✅ Contacts available on phone and laptop
- ✅ Unified AS Framework integration
- ✅ OX Inventory support
- ✅ Cross-device data persistence

## 🎨 Preview Mode

Each device has a **demo.html** file for browser preview:
- **Phone**: `as-phone/html/demo.html` - Test iPhone with Dynamic Island
- **Laptop**: `as-laptop/html/demo.html` - Test MacBook interface
- **Tablet**: `as-tablet/html/demo.html` - Test iPad with widgets

Simply open any demo.html in your browser to preview the UI!

## 🚀 Installation

1. Place all three folders in `[assets]/`
2. Add to server.cfg:
```
ensure as-phone
ensure as-laptop
ensure as-tablet
```

3. Configure each `config.lua` file:
   - Set framework: 'as', 'qb', 'esx', 'ox', 'standalone'
   - Set inventory: 'ox_inventory', 'as-inventory', etc.
   - Enable/disable integration features

## 🎮 In-Game Usage

**Phone** (iPhone 17 Pro Max):
- Press `M` or use `/phone`
- Dynamic Island shows calls/messages
- Tap apps to open
- ESC to close

**Laptop** (MacBook):
- Press `F6` or use `/laptop`
- Click dock items to open apps
- All apps have demo data
- ESC to close

**Tablet** (iPad Pro):
- Press `U` or use `/tablet`
- Widgets always visible
- Tap apps in grid
- Full multitasking support

## 🛠️ Technical Details

**Framework Support**:
- AS Framework (primary)
- QBCore
- ESX
- OX Core
- Standalone

**Inventory Support**:
- ox_inventory
- as-inventory
- qb-inventory
- esx_inventoryhud

**Target Support**:
- as-target
- qb-target
- ox_target

## 📝 Features Comparison

| Feature | Phone | Laptop | Tablet |
|---------|-------|--------|--------|
| Dynamic Island | ✅ | ❌ | ❌ |
| Widgets | ❌ | ❌ | ✅ |
| Browser | ❌ | ✅ | ✅ |
| Blackmarket | ❌ | ✅ | ❌ |
| Email | ❌ | ✅ | ✅ |
| Notes | ✅ | ✅ | ✅ |
| Photos | ✅ | ❌ | ✅ |
| Calculator | ✅ | ✅ | ❌ |
| Maps | ✅ | ❌ | ✅ |
| Settings | ✅ | ✅ | ✅ |
| Battery System | ✅ | ❌ | ✅ |

## 🎨 UI Highlights

**iPhone 17 Pro Max**:
- Authentic Dynamic Island animation
- iOS 17 status bar
- Smooth app transitions
- Notification popup system
- Rounded corners and bezels

**MacBook Pro**:
- macOS menu bar with controls
- Dock with app icons
- Window management (close/minimize)
- Keyboard base design
- Screen bezel with camera

**iPad Pro**:
- Widget dashboard
- Large app grid (6 columns)
- Split-view ready
- Glass morphism effects
- Tablet dock

## 📦 File Structure

```
[assets]/
├── as-phone/
│   ├── fxmanifest.lua
│   ├── config.lua
│   ├── client/main.lua
│   ├── server/main.lua
│   └── html/
│       ├── index.html
│       ├── demo.html (✨ PREVIEW)
│       ├── css/style.css
│       └── js/app.js
├── as-laptop/
│   ├── fxmanifest.lua
│   ├── config.lua
│   ├── client/main.lua
│   ├── server/main.lua
│   └── html/
│       ├── index.html
│       ├── demo.html (✨ PREVIEW)
│       ├── css/style.css
│       └── js/app.js
└── as-tablet/
    ├── fxmanifest.lua
    ├── config.lua
    ├── client/main.lua
    ├── server/main.lua
    └── html/
        ├── index.html
        ├── demo.html (✨ PREVIEW)
        ├── css/style.css
        └── js/app.js
```

## 🎯 Next Steps

1. Open demo files in browser to preview
2. Customize config.lua for your framework
3. Add items to your inventory system
4. Configure webhooks for logging
5. Test in-game with `/phone`, `/laptop`, `/tablet`

---

**Created by**: AS Framework Team
**Version**: 1.0.0
**License**: Custom
**Support**: Your AS Framework Discord

Enjoy your complete device ecosystem! 📱💻📲
