# Quick Start Guide

## How to View Your Devices

### Phone (iPhone 17 Pro Max)
```
Open: [assets]/as-phone/html/demo.html
```
**First Launch**: Create a PIN (4-6 digits)
**Features**: 
- Dynamic Island
- 12 apps (Phone, Messages, Camera, Photos, Settings, Notes, Safari, Maps, Music, Mail, Weather, Clock)
- Email authentication
- PIN security

### Tablet (iPad Pro 13")
```
Open: [assets]/as-tablet/html/demo.html
```
**First Launch**: Create a PIN (4-6 digits)
**Features**:
- Widget column (Clock, Weather, Quick Notes)
- 13 apps including Casino and Mail
- Casino games: Slots, Blackjack, Roulette, Poker
- Email authentication
- PIN security

### Laptop (MacBook Pro)
```
Open: [assets]/as-laptop/html/demo.html
```
**First Launch**: Create a PIN (4-6 digits)
**Features**:
- macOS-style interface with dock
- 8 apps including Casino and Mail
- Casino games: Slots, Blackjack, Roulette, Poker
- Email with inbox sidebar
- PIN security

## Quick Actions

### Reset PIN (if forgotten)
1. Open browser DevTools (F12)
2. Go to Console tab
3. Run one of these commands:
   ```javascript
   localStorage.removeItem('phone_pin');    // Phone
   localStorage.removeItem('tablet_pin');   // Tablet
   localStorage.removeItem('laptop_pin');   // Laptop
   ```
4. Refresh the page

### Access Email
1. Unlock device with PIN
2. Click Mail app
3. Choose "Sign In" or "Create Account"
4. Use any credentials (demo mode, no validation)
5. View inbox with 3 sample emails

### Play Casino Games (Tablet & Laptop only)
1. Unlock device
2. Click Casino app
3. Choose game:
   - **Slots**: Click "Spin" to play
   - **Blackjack**: Click "Deal" to start, "Hit" or "Stand" to play
   - **Roulette**: Choose bet type, click "Spin"
   - **Poker**: Click "Deal" to get cards, "Draw" to replace selected cards

## File Structure
```
[assets]/
├── as-phone/
│   ├── html/
│   │   ├── demo.html       ← Open this for phone
│   │   ├── index.html      (FiveM version)
│   │   ├── css/style.css
│   │   └── js/app.js
│   └── client.lua
├── as-tablet/
│   ├── html/
│   │   ├── demo.html       ← Open this for tablet
│   │   ├── index.html      (FiveM version)
│   │   ├── css/style.css
│   │   └── js/app.js
│   └── client.lua
├── as-laptop/
│   ├── html/
│   │   ├── demo.html       ← Open this for laptop
│   │   ├── index.html      (FiveM version)
│   │   ├── css/style.css
│   │   └── js/app.js
│   └── client.lua
└── as-core/
    └── fxmanifest.lua
```

## Troubleshooting

### PIN screen not appearing?
- Clear browser cache and reload
- Check browser console for errors (F12)
- Verify localStorage is enabled in browser

### Apps not clickable?
- Make sure you've unlocked the device with your PIN
- Check browser console for JavaScript errors
- Try different browser (Chrome recommended)

### Email inbox empty?
- Refresh the page (mock data should load automatically)
- Check browser console for errors
- Make sure you logged in/created account first

### Casino games not working?
- Only available on tablet and laptop (not phone)
- Make sure you unlocked device first
- Check console for errors
- Try clicking the game buttons multiple times

## Tips

1. **PIN**: Use something simple like "1234" for testing
2. **Email**: Any email/password works in demo mode
3. **Demo Mode**: Automatically detected when opening .html files directly
4. **FiveM Mode**: Triggered by NUI callback when used in-game
5. **Browser**: Chrome/Edge recommended for best compatibility

## Keyboard Shortcuts

- **ESC**: Close current app (phone only)
- **F5**: Refresh page (resets to PIN screen)
- **F12**: Open DevTools for debugging

---

**Need Help?** Check UPDATES.md for detailed technical documentation
