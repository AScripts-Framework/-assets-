Config = {}

-- Framework Settings
Config.Framework = 'as' -- 'as', 'qb', 'esx', 'ox', 'standalone'
Config.Inventory = 'ox_inventory' -- 'ox_inventory', 'as-inventory', 'qb-inventory', 'esx_inventoryhud'

-- Tablet Settings
Config.TabletModel = 'iPad Pro 13"'
Config.ApplePencilSupport = true
Config.KeyboardSupport = true

-- Controls
Config.OpenKey = 'U' -- Key to open tablet
Config.EnableCommand = true
Config.Command = 'tablet'

-- Tablet Item
Config.RequireItem = true
Config.TabletItem = 'tablet'

-- Target System
Config.UseTarget = false
Config.TargetSystem = 'as-target'

-- Animations
Config.TabletAnimation = {
    dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@base',
    anim = 'base',
    flag = 49
}

-- Integration
Config.Integration = {
    Laptop = true, -- Sync with as-laptop
    Phone = true, -- Sync with as-phone
    SyncFiles = true,
    SyncNotes = true,
    SyncMail = true,
}

-- Apps
Config.Apps = {
    {
        id = 'mail',
        name = 'Mail',
        icon = 'fas fa-envelope',
        color = '#3b82f6',
        enabled = true,
        order = 1
    },
    {
        id = 'files',
        name = 'Files',
        icon = 'fas fa-folder',
        color = '#0ea5e9',
        enabled = true,
        order = 2
    },
    {
        id = 'notes',
        name = 'Notes',
        icon = 'fas fa-sticky-note',
        color = '#fbbf24',
        enabled = true,
        order = 3
    },
    {
        id = 'photos',
        name = 'Photos',
        icon = 'fas fa-image',
        color = '#ec4899',
        enabled = true,
        order = 4
    },
    {
        id = 'maps',
        name = 'Maps',
        icon = 'fas fa-map-marked-alt',
        color = '#10b981',
        enabled = true,
        order = 5
    },
    {
        id = 'browser',
        name = 'Safari',
        icon = 'fas fa-compass',
        color = '#0ea5e9',
        enabled = true,
        order = 6
    },
    {
        id = 'calendar',
        name = 'Calendar',
        icon = 'fas fa-calendar',
        color = '#ef4444',
        enabled = true,
        order = 7
    },
    {
        id = 'weather',
        name = 'Weather',
        icon = 'fas fa-cloud-sun',
        color = '#0284c7',
        enabled = true,
        order = 8
    },
    {
        id = 'stocks',
        name = 'Stocks',
        icon = 'fas fa-chart-line',
        color = '#000000',
        enabled = true,
        order = 9
    },
    {
        id = 'news',
        name = 'News',
        icon = 'fas fa-newspaper',
        color = '#ef4444',
        enabled = true,
        order = 10
    },
    {
        id = 'settings',
        name = 'Settings',
        icon = 'fas fa-cog',
        color = '#64748b',
        enabled = true,
        order = 11
    },
    {
        id = 'marketplace',
        name = 'Market',
        icon = 'fas fa-shopping-bag',
        color = '#f59e0b',
        enabled = true,
        order = 12
    },
    {
        id = 'casino',
        name = 'Casino',
        icon = 'fas fa-dice',
        color = '#dc2626',
        enabled = true,
        order = 13
    }
}

-- Widgets
Config.Widgets = {
    {
        id = 'clock',
        name = 'Clock',
        size = 'small', -- small, medium, large
        enabled = true
    },
    {
        id = 'weather',
        name = 'Weather',
        size = 'medium',
        enabled = true
    },
    {
        id = 'calendar',
        name = 'Calendar',
        size = 'small',
        enabled = true
    },
    {
        id = 'notes',
        name = 'Quick Notes',
        size = 'large',
        enabled = true
    }
}

-- Files
Config.Files = {
    maxFiles = 500,
    maxFileSize = 50, -- MB
    allowedTypes = {'pdf', 'doc', 'txt', 'img', 'xls'},
    cloudSync = true
}

-- Battery
Config.Battery = {
    enabled = true,
    drainRate = 0.05, -- Percent per minute
    chargeRate = 1.5,
    lowBatteryThreshold = 20
}

-- Screen
Config.Screen = {
    brightness = 80,
    nightShift = false,
    autoLock = 300 -- seconds
}

-- Webhooks
Config.Webhooks = {
    files = '',
    mail = '',
    general = ''
}

-- Casino/Gambling Settings
Config.Casino = {
    enabled = true,
    minBet = 10,
    maxBet = 10000,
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
            decks = 6
        },
        roulette = {
            enabled = true,
            minBet = 25,
            maxBet = 2500
        },
        poker = {
            enabled = true,
            minBet = 100,
            maxBet = 10000
        }
    }
}

-- Locales
Config.Locale = 'en'

Config.Locales = {
    ['en'] = {
        ['tablet_opened'] = 'Tablet opened',
        ['tablet_closed'] = 'Tablet closed',
        ['no_tablet'] = 'You don\'t have a tablet',
        ['file_uploaded'] = 'File uploaded successfully',
        ['file_deleted'] = 'File deleted',
        ['mail_sent'] = 'Mail sent',
        ['mail_received'] = 'New mail received',
        ['note_saved'] = 'Note saved',
        ['battery_low'] = 'Battery low (%s%%)',
        ['battery_dead'] = 'Tablet battery dead'
    }
}
