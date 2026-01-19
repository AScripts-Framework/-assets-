# AS-CordQueue 🎫

**Discord-Based Queue System with Priority Support** - Highly configurable FiveM queue system with Discord role integration, reserved slots, and advanced features.

## Features

✅ **Discord Integration**
- Role-based priority system
- Automatic role detection via Discord API
- Whitelist based on Discord membership or specific roles
- Multiple role support per priority tier

✅ **Priority System**
- 10+ configurable priority tiers
- Power-based queue ordering
- Reserved slots for VIP/Staff
- Queue bypass for admins
- Automatic priority detection

✅ **Advanced Queue Management**
- Adaptive queue processing (faster when server is emptier)
- Reconnect grace period (skip queue on reconnect)
- Rate limiting to prevent spam
- Maximum queue time auto-kick
- Real-time position updates

✅ **Whitelist System**
- Discord-based whitelist
- ACE permission whitelist
- License-based whitelist
- Multiple whitelist methods supported

✅ **Highly Configurable**
- 200+ configuration options
- Customizable messages
- Display card styling
- Priority tiers fully customizable
- Logging and debugging options

## Installation

1. **Create Discord Bot**
   - Go to [Discord Developer Portal](https://discord.com/developers/applications)
   - Create new application
   - Go to "Bot" section
   - Click "Reset Token" and copy the token
   - Enable "SERVER MEMBERS INTENT"
   - Invite bot to your Discord server

2. **Get Discord IDs**
   - Enable Developer Mode in Discord (Settings → Advanced)
   - Right-click your Discord server → Copy ID (Guild ID)
   - Right-click roles → Copy ID (Role IDs)

3. **Configure Resource**
   - Edit `config.lua`
   - Add your Discord bot token
   - Add your Guild ID
   - Configure role IDs for each priority tier

4. **Add to server.cfg**
   ```cfg
   ensure as-cordqueue
   ```

## Configuration

### Discord Setup

```lua
Config.BotToken = "YOUR_BOT_TOKEN_HERE"
Config.GuildId = "YOUR_GUILD_ID_HERE"
```

### Server Settings

```lua
Config.ReservedSlots = 8  -- Extra slots for priority players
Config.EnableQueue = true
Config.ShowQueueInfo = true
```

### Priority Tiers

Configure as many priority tiers as needed:

```lua
Config.Priorities = {
    {
        name = "Owner",
        roles = {"ROLE_ID_HERE"}, -- Discord role IDs
        power = 1000,              -- Higher = higher priority
        reservedSlots = true,      -- Can use reserved slots
        bypassQueue = true         -- Skip queue entirely
    },
    {
        name = "VIP Gold",
        roles = {"ROLE_ID_1", "ROLE_ID_2"}, -- Multiple roles
        power = 600,
        reservedSlots = true,
        bypassQueue = false
    },
    -- Add more tiers...
}
```

### Whitelist Configuration

```lua
Config.EnableWhitelist = false
Config.WhitelistMethods = {
    discord = true,  -- Must be in Discord server
    ace = false,     -- Check ace permissions
    license = false  -- Hardcoded license list
}
Config.WhitelistRole = "WHITELIST_ROLE_ID" -- Required role (optional)
```

### Reconnect Grace Period

```lua
Config.AllowReconnect = true
Config.ReconnectGracePeriod = 120  -- Seconds
Config.MinDisconnectTime = 5
```

### Adaptive Queue

```lua
Config.AdaptiveQueue = {
    enabled = true,
    baseInterval = 5000,           -- 5 seconds
    minInterval = 1000,            -- 1 second when empty
    processPerInterval = 1,
    adaptiveProcessing = true,
    queueThreshold = 20,           -- Speed up when >20 in queue
    extraPlayers = 2
}
```

### Rate Limiting

```lua
Config.RateLimit = {
    enabled = true,
    maxAttempts = 5,    -- Max attempts per IP
    timeframe = 60,     -- In 60 seconds
    cooldown = 300      -- 5 minute cooldown
}
```

### Custom Messages

All messages are fully customizable in `config.lua`:

```lua
Config.Messages = {
    connecting = "🔄 Connecting to AS Framework...",
    inQueue = "⏳ Queue Position: %d / %d | Priority: %s",
    noDiscord = "❌ You must be in our Discord server to join!",
    -- 20+ customizable messages
}
```

## How It Works

### Priority Calculation

1. Player connects
2. System fetches Discord ID from identifiers
3. Gets player's Discord roles via Discord API
4. Checks all priority tiers for matching roles
5. Assigns highest priority tier found
6. Places in queue based on priority power

### Queue Processing

1. Queue is sorted by priority power (highest first)
2. Every interval, system checks if players can join
3. Players are processed in priority order
4. Reserved slots used if player has permission
5. Bypass queue users skip directly to server

### Reserved Slots

- Regular players: Can join if count < MaxPlayers
- Priority players: Can join if count < (MaxPlayers + ReservedSlots)
- Bypass queue: Can join regardless of player count

**Example:** MaxPlayers = 32, ReservedSlots = 8
- Regular: Can join when < 32 players
- VIP with reservedSlots: Can join when < 40 players
- Admin with bypassQueue: Can always join

## Priority Tier Setup Example

### Owner (Power 1000)
- Discord Role: "Server Owner"
- Reserved Slots: Yes
- Bypass Queue: Yes
- **Joins instantly, always**

### Admin (Power 900)
- Discord Role: "Admin"
- Reserved Slots: Yes
- Bypass Queue: Yes
- **Joins instantly, always**

### VIP Diamond (Power 700)
- Discord Role: "💎 Diamond VIP"
- Reserved Slots: Yes
- Bypass Queue: No
- **First in queue, can use reserved slots**

### VIP Gold (Power 600)
- Discord Role: "🥇 Gold VIP"
- Reserved Slots: Yes
- Bypass Queue: No
- **Second in queue, can use reserved slots**

### VIP Silver (Power 500)
- Discord Role: "🥈 Silver VIP"
- Reserved Slots: No
- Bypass Queue: No
- **Third in queue, regular slots only**

### Regular (Power 0)
- No special roles
- Reserved Slots: No
- Bypass Queue: No
- **Last in queue, regular slots only**

## Exports

### Get Queue Information

```lua
local queueInfo = exports['as-cordqueue']:GetQueueInfo()
-- Returns: {count, players, max, reserved}
```

### Get Player Priority

```lua
local priority = exports['as-cordqueue']:GetPlayerPriority(source)
-- Returns: {name, power, reservedSlots, bypassQueue}
```

### Manage Whitelist

```lua
-- Add to whitelist
exports['as-cordqueue']:AddToWhitelist("license:abc123")

-- Remove from whitelist
exports['as-cordqueue']:RemoveFromWhitelist("license:abc123")
```

## Commands

```
/queue - View queue status (admin only)
```

## Discord Webhook Logging

Enable logging to Discord:

```lua
Config.Logging = {
    webhook = "YOUR_WEBHOOK_URL",
    logJoins = true,
    logLeaves = false,
    logPriority = true,
    logErrors = true
}
```

Logs include:
- Player joins with priority info
- Player disconnects
- Priority bypasses
- Queue errors

## Troubleshooting

### Players not getting priority

**Check:**
1. Discord bot token is correct
2. Bot has "SERVER MEMBERS INTENT" enabled
3. Bot is in your Discord server
4. Role IDs are correct (right-click role → Copy ID)
5. Guild ID is correct
6. Player has Discord linked in FiveM

### Queue not working

**Check:**
1. `Config.EnableQueue = true`
2. MaxPlayers is set correctly
3. Check console for errors
4. Verify Discord API is responding

### Whitelist not working

**Check:**
1. `Config.EnableWhitelist = true`
2. Discord whitelist method is enabled
3. WhitelistRole ID is correct
4. Player is in Discord server

### Rate limiting false positives

**Adjust:**
```lua
Config.RateLimit = {
    enabled = true,
    maxAttempts = 10,  -- Increase
    timeframe = 60,
    cooldown = 60      -- Reduce
}
```

## Performance Tips

1. **Increase queue interval** if you have many players
2. **Enable adaptive queue** for dynamic processing
3. **Use rate limiting** to prevent spam
4. **Set MaxQueueTime** to auto-kick stale connections
5. **Disable unnecessary logging** in production

## Advanced Configuration

### Multiple Roles Per Tier

```lua
{
    name = "Staff",
    roles = {"MOD_ROLE", "HELPER_ROLE", "SUPPORT_ROLE"},
    power = 850,
    reservedSlots = true,
    bypassQueue = false
}
```

### ACE Permissions

Grant queue bypass via ACE:

```cfg
add_ace group.admin as.whitelist allow
add_principal identifier.license:LICENSE group.admin
```

### Logging Levels

```lua
Config.Logging = {
    level = 3,  -- 0=None, 1=Errors, 2=Warnings, 3=Info, 4=Debug
}
```

## Dependencies

- None! Pure standalone resource

## Credits

Developed by AS Framework Development Team

---

**Need Help?** Join our Discord for support!
