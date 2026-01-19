-- ========================================
-- AS Laptop Configuration
-- Highly Configurable Settings
-- ========================================

Config = {}

-- ========================================
-- General Settings
-- ========================================

Config.Framework = 'as' -- Options: 'as', 'ox', 'qb', 'esx', 'standalone'
Config.Inventory = 'ox_inventory' -- Inventory system: 'ox_inventory', 'qb-inventory', 'qs-inventory'
Config.LaptopItem = 'laptop' -- Item name in inventory
Config.OpenKey = 'F6' -- Key to open laptop (or set to false to disable)
Config.OpenCommand = 'laptop' -- Command to open laptop (or set to false to disable)
Config.RequireItem = true -- Require laptop item in inventory to open
Config.CloseOnDeath = true -- Auto-close laptop when player dies
Config.CloseInVehicle = false -- Auto-close laptop when player enters vehicle
Config.EnableAnimations = true -- Enable tablet animations
Config.UseTarget = true -- Use as-target for interacting with laptop props

-- ========================================
-- UI Settings
-- ========================================

Config.UI = {
    -- Default apps shown in dock
    EnabledApps = {
        browser = true,
        blackmarket = true,
        email = true,
        notes = true,
        calculator = true,
        casino = true,
        settings = true,
    },
    
    -- Notification settings
    NotificationDuration = 3000, -- milliseconds
    NotificationPosition = 'top-right', -- top-right, top-left, bottom-right, bottom-left
    
    -- Theme settings
    DockPosition = 'bottom', -- bottom, top, left, right
    EnableGlassEffect = true,
    EnableAnimations = true,
}

-- ========================================
-- Browser Settings
-- ========================================

Config.Browser = {
    Enabled = true,
    DefaultHomepage = 'lossantos.com',
    AllowedWebsites = {
        'lossantos.com',
        'news.com',
        'jobs.com',
        'market.com',
        'social.com',
    },
    QuickLinks = {
        { name = 'News', url = 'news.com', icon = 'fas fa-newspaper' },
        { name = 'Jobs', url = 'jobs.com', icon = 'fas fa-briefcase' },
        { name = 'Market', url = 'market.com', icon = 'fas fa-shopping-cart' },
        { name = 'Social', url = 'social.com', icon = 'fas fa-users' },
        { name = 'Casino', url = 'lscasino.com', icon = 'fas fa-dice' },
    }
}

-- ========================================
-- Blackmarket Settings
-- ========================================

Config.Blackmarket = {
    Enabled = true,
    RequireEncryptedLaptop = false, -- Require special laptop to access
    EncryptedLaptopItem = 'encrypted_laptop',
    
    -- Items available in blackmarket
    Items = {
        {
            item = 'lockpick',
            name = 'Lockpick',
            description = 'Professional lockpicking tool',
            price = 150,
            icon = 'fas fa-key',
            category = 'tools',
        },
        {
            item = 'advancedlockpick',
            name = 'Advanced Lockpick',
            description = 'High-quality lockpicking set',
            price = 500,
            icon = 'fas fa-unlock',
            category = 'tools',
        },
        {
            item = 'drill',
            name = 'Power Drill',
            description = 'Heavy duty drilling equipment',
            price = 2500,
            icon = 'fas fa-tools',
            category = 'tools',
        },
        {
            item = 'electronickit',
            name = 'Electronic Kit',
            description = 'Kit for hacking electronic devices',
            price = 1500,
            icon = 'fas fa-microchip',
            category = 'electronics',
        },
        {
            item = 'encrypted_laptop',
            name = 'Encrypted Laptop',
            description = 'Untraceable laptop with encryption',
            price = 5000,
            icon = 'fas fa-laptop-code',
            category = 'electronics',
        },
        {
            item = 'pistol_ammo',
            name = 'Pistol Ammunition',
            description = '9mm ammunition box',
            price = 100,
            icon = 'fas fa-box',
            category = 'ammunition',
        },
        {
            item = 'armor',
            name = 'Body Armor',
            description = 'Lightweight protective vest',
            price = 500,
            icon = 'fas fa-shield-alt',
            category = 'protection',
        },
        {
            item = 'radio',
            name = 'Encrypted Radio',
            description = 'Secure communication device',
            price = 800,
            icon = 'fas fa-walkie-talkie',
            category = 'electronics',
        },
    },
    
    -- Category filters
    Categories = {
        { id = 'all', name = 'All Items' },
        { id = 'tools', name = 'Tools' },
        { id = 'electronics', name = 'Electronics' },
        { id = 'ammunition', name = 'Ammunition' },
        { id = 'protection', name = 'Protection' },
    }
}

-- ========================================
-- Email Settings
-- ========================================

Config.Email = {
    Enabled = true,
    MaxEmailsPerPlayer = 100,
    DeleteAfterDays = 30, -- Auto-delete emails older than X days
    AllowPlayerToPlayer = true, -- Allow sending emails to other players
    AllowNPCEmails = true, -- Receive emails from NPCs/system
    
    -- Predefined email addresses
    SystemAddresses = {
        'admin@lossantos.gov',
        'jobs@lossantos.com',
        'support@lossantos.net',
    }
}

-- ========================================
-- Notes Settings
-- ========================================

Config.Notes = {
    Enabled = true,
    MaxNotesPerPlayer = 50,
    MaxNoteLength = 5000, -- characters
    AutoSave = true, -- Auto-save notes while typing
    AutoSaveDelay = 2000, -- milliseconds
    ShareNotes = true, -- Allow sharing notes with other players
}

-- ========================================
-- Calculator Settings
-- ========================================

Config.Calculator = {
    Enabled = true,
    ScientificMode = false, -- Enable scientific calculator features
}

-- ========================================
-- Settings App
-- ========================================

Config.SettingsApp = {
    Enabled = true,
    AllowCustomization = true, -- Allow players to customize UI
    AllowThemeChange = true,
    AllowNotificationToggle = true,
}

-- ========================================
-- Admin Settings
-- ========================================

Config.Admin = {
    -- Command to give laptop to player
    GiveLaptopCommand = 'givelaptop',
    GiveLaptopPermission = 'admin', -- Permission required (depends on framework)
    
    -- Logging
    EnableLogging = true,
    LogBlackmarketPurchases = true,
    LogEmailsSent = true,
    
    -- Debug mode
    Debug = false,
}

-- ========================================
-- Permissions
-- ========================================

Config.Permissions = {
    -- Who can access blackmarket
    Blackmarket = {
        enabled = true,
        jobs = {}, -- Leave empty for all jobs, or specify: {'police', 'ambulance'}
        gangs = {}, -- Specify gangs if using gang system
        minLevel = 0, -- Minimum player level (if using level system)
    },
    
    -- Who can send emails
    Email = {
        enabled = true,
        jobs = {},
        minLevel = 0,
    },
}

-- ========================================
-- Webhook Settings (for logging)
-- ========================================

Config.Webhooks = {
    Enabled = false,
    BlackmarketPurchase = '', -- Discord webhook URL
    EmailSent = '',
    LaptopOpened = '',
}

-- ========================================
-- Localization
-- ========================================

Config.Locale = 'en'

Config.Locales = {
    en = {
        -- General
        laptop_opened = 'Laptop opened',
        laptop_closed = 'Laptop closed',
        no_laptop = 'You don\'t have a laptop',
        
        -- Blackmarket
        purchase_success = 'Purchase successful',
        purchase_failed = 'Purchase failed',
        insufficient_funds = 'Insufficient funds',
        item_received = 'Item received: %s',
        
        -- Email
        email_sent = 'Email sent successfully',
        email_failed = 'Failed to send email',
        invalid_recipient = 'Invalid recipient',
        
        -- Notes
        note_saved = 'Note saved successfully',
        note_deleted = 'Note deleted',
        note_shared = 'Note shared with %s',
        
        -- Errors
        error_occurred = 'An error occurred',
        invalid_input = 'Invalid input',
        action_cancelled = 'Action cancelled',
    }
}

-- ========================================
-- Performance Settings
-- ========================================

Config.Performance = {
    -- Update intervals (milliseconds)
    ClockUpdateInterval = 1000,
    
    -- Resource optimization
    UnloadWhenClosed = true, -- Unload NUI resources when laptop is closed
    MaxRenderDistance = 5.0, -- Maximum distance to render laptop (if using prop)
}

-- ========================================
-- Laptop Prop Locations (Optional)
-- ========================================

Config.LaptopLocations = {
    Enabled = false, -- Enable fixed laptop locations in the world
    Locations = {
        -- Example: Library laptop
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
        -- Example: Internet cafe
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
        -- Add more locations as needed
    }
}

-- ========================================
-- Target Models
-- ========================================

Config.TargetModels = {
    'prop_laptop_01a',
    'prop_laptop_02_closed',
    'prop_laptop_lester',
    'prop_laptop_lester2',
    'v_res_laptop',
    'hei_prop_hst_laptop',
    'prop_cs_laptop_01',
}

-- ========================================
-- Casino/Gambling Settings
-- ========================================

Config.Casino = {
    enabled = true,
    minBet = 10,
    maxBet = 10000,
    houseEdge = 0.02, -- 2% house advantage
    games = {
        slots = {
            enabled = true,
            minBet = 10,
            maxBet = 1000,
            jackpotChance = 0.01, -- 1% chance
            winMultipliers = {2, 3, 5, 10, 50, 100}
        },
        blackjack = {
            enabled = true,
            minBet = 50,
            maxBet = 5000,
            decks = 6,
            dealerHitsOn = 16,
            dealerStandsOn = 17
        },
        roulette = {
            enabled = true,
            minBet = 25,
            maxBet = 2500,
            payouts = {
                straight = 35, -- Single number
                split = 17,    -- Two numbers
                street = 11,   -- Three numbers
                corner = 8,    -- Four numbers
                line = 5,      -- Six numbers
                dozen = 2,     -- 12 numbers
                column = 2,    -- 12 numbers
                redBlack = 1,  -- Red or Black
                oddEven = 1,   -- Odd or Even
                highLow = 1    -- 1-18 or 19-36
            }
        },
        poker = {
            enabled = true,
            minBet = 100,
            maxBet = 10000,
            variant = 'texas_holdem' -- texas_holdem, video_poker
        }
    },
    dailyLimit = 50000, -- Maximum daily winnings/losses per player
    cooldown = 0, -- Cooldown between bets in seconds (0 = no cooldown)
}

return Config
