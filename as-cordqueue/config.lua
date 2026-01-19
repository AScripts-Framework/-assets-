Config = {}
Config.Enabled = true -- Set to false to disable the queue system entirely

-- ====================================
-- DISCORD CONFIGURATION
-- ====================================

-- Discord bot token for fetching user roles
-- Create bot at: https://discord.com/developers/applications
Config.BotToken = "YOUR_BOT_TOKEN_HERE"

-- Discord Guild (Server) ID
Config.GuildId = "YOUR_GUILD_ID_HERE"

-- ====================================
-- QUEUE SETTINGS
-- ====================================

-- Maximum players is now read from server.cfg using the sv_maxclients convar
-- Set in your server.cfg: sv_maxclients 32

-- Reserved slots for priority players
-- These slots are reserved on top of MaxPlayers
Config.ReservedSlots = 8

-- Enable queue system (false = anyone can join if slots available)
Config.EnableQueue = true

-- Show detailed queue information to players
Config.ShowQueueInfo = true

-- Update interval for queue position (milliseconds)
Config.UpdateInterval = 1000

-- Allow reconnecting players to skip queue
Config.AllowReconnect = true

-- Reconnect grace period (seconds)
-- Players who disconnect can rejoin within this time
Config.ReconnectGracePeriod = 120

-- ====================================
-- PRIORITY CONFIGURATION
-- ====================================

-- Priority levels based on Discord roles
-- Higher power = higher priority in queue
-- Power 0 = No priority (regular player)

Config.Priorities = {
    -- HIGHEST PRIORITY
    {
        name = "Owner",
        roles = {"OWNER_ROLE_ID"}, -- Discord role IDs
        power = 1000,
        reservedSlots = true, -- Can use reserved slots
        bypassQueue = true -- Skip queue entirely
    },
    
    -- ADMIN PRIORITY
    {
        name = "Admin",
        roles = {"ADMIN_ROLE_ID"},
        power = 900,
        reservedSlots = true,
        bypassQueue = true
    },
    
    -- MODERATOR PRIORITY
    {
        name = "Moderator", 
        roles = {"MOD_ROLE_ID"},
        power = 800,
        reservedSlots = true,
        bypassQueue = false
    },
    
    -- MEMBER (verified Discord member)
    {
        name = "Member",
        roles = {"MEMBER_ROLE_ID"},
        power = 100,
        reservedSlots = false,
        bypassQueue = false
    }
}

-- ====================================
-- WHITELIST CONFIGURATION
-- ====================================

-- Enable whitelist mode (only whitelisted players can join)
Config.EnableWhitelist = false

-- Whitelist methods (can enable multiple)
Config.WhitelistMethods = {
    discord = true, -- Must be in Discord server
    ace = false, -- Check ace permissions
    license = false -- Hardcoded license whitelist
}

-- Required Discord role to join (if discord whitelist enabled)
-- Set to nil to just require being in the Discord server
Config.WhitelistRole = "WHITELIST_ROLE_ID"

-- Hardcoded license whitelist (if license whitelist enabled)
Config.WhitelistedLicenses = {
    -- "license:abc123",
    -- "license:def456",
}

-- ====================================
-- DISPLAY CONFIGURATION
-- ====================================

-- Queue messages
Config.Messages = {
    -- Connection messages
    connecting = "🔄 Connecting to AS Framework...",
    checkingPriority = "🎫 Verifying your priority status...",
    
    -- Queue messages
    inQueue = "⏳ Queue Position: %d / %d | Priority: %s",
    estimatedTime = "⏱️ Estimated Wait: ~%d minutes",
    serverFull = "🔒 Server is currently full (%d/%d players)",
    
    -- Priority messages
    bypassing = "✅ Fast-tracking you into the server...",
    reservedSlot = "🎟️ Using reserved slot...",
    
    -- Error messages
    noDiscord = "❌ You must be in our Discord server to join!\n🔗 Discord: dsc.gg/rhrp",
    noWhitelist = "❌ You are not whitelisted on this server!",
    noRole = "❌ Missing required Discord role: %s",
    queueError = "❌ Queue system error. Please reconnect.",
    banned = "🚫 You are banned from this server!\n📝 Reason: %s",
    
    -- Success messages
    joiningServer = "✅ Joining server...",
    welcome = "👋 Welcome to AS Framework!",
    
    -- Reconnect messages
    reconnecting = "🔄 Reconnecting... Skipping queue!",
    gracePeriodExpired = "⏰ Reconnect grace period expired. Joining queue..."
}

-- Card display configuration
Config.DisplayCard = {
    enabled = true,
    
    -- Colors (hex)
    background = "#1a1a2e",
    border = "#8B5CF6",
    text = "#ffffff",
    accent = "#10B981",
    
    -- Card styling
    borderRadius = "12px",
    borderWidth = "2px",
    padding = "30px",
    fontSize = "16px",
    
    -- Server info display
    showServerName = true,
    showPlayerCount = true,
    showQueueCount = true,
    showPriority = true,
    
    -- Animations
    enableAnimations = true,
    pulseAnimation = true,
}

-- ====================================
-- ADVANCED CONFIGURATION
-- ====================================

-- Deferrals configuration
Config.Deferrals = {
    -- How long to wait before timing out (milliseconds)
    timeout = 60000,
    
    -- Update deferrals interval (milliseconds)
    updateInterval = 500,
}

-- Rate limiting
Config.RateLimit = {
    enabled = true,
    
    -- Max connection attempts per IP in timeframe
    maxAttempts = 5,
    
    -- Timeframe for rate limiting (seconds)
    timeframe = 60,
    
    -- Cooldown after exceeding limit (seconds)
    cooldown = 300
}

-- Adaptive queue
Config.AdaptiveQueue = {
    -- Enable adaptive queue speed (faster when server is emptier)
    enabled = true,
    
    -- Base queue processing interval (milliseconds)
    baseInterval = 5000,
    
    -- Minimum interval when server is empty (milliseconds)
    minInterval = 1000,
    
    -- How many players to process per interval
    processPerInterval = 1,
    
    -- Increase process count when queue is long
    adaptiveProcessing = true,
    
    -- Process extra players when queue exceeds this threshold
    queueThreshold = 20,
    extraPlayers = 2
}

-- Logging configuration
Config.Logging = {
    -- Enable console logging
    console = true,
    
    -- Log levels: 0=None, 1=Errors, 2=Warnings, 3=Info, 4=Debug
    level = 3,
    
    -- Discord webhook for queue logs
    webhook = "",
    
    -- What to log to Discord
    logJoins = true,
    logLeaves = false,
    logPriority = true,
    logErrors = true
}

-- ====================================
-- GRACE PERIOD & ANTI-SPAM
-- ====================================

-- Minimum time between disconnect/reconnect to trigger grace period (seconds)
-- Prevents abuse of reconnect feature
Config.MinDisconnectTime = 5

-- Clean up disconnected players from grace list (seconds)
Config.GraceCleanupInterval = 60

-- Maximum queue time before auto-kick (minutes)
-- Set to 0 to disable
Config.MaxQueueTime = 30

-- Anti-spam: Minimum time between connection attempts (seconds)
Config.MinConnectionInterval = 3

-- ====================================
-- EXPORTS & API
-- ====================================

-- Allow other resources to add/remove priority
Config.AllowExternalPriority = true

-- Allow other resources to manage whitelist
Config.AllowExternalWhitelist = true
