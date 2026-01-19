Config = {}

-- Framework Settings
Config.Framework = 'as' -- 'as', 'qb', 'esx', 'ox', 'standalone'
Config.Inventory = 'ox_inventory' -- 'ox_inventory', 'as-inventory', 'qb-inventory', 'esx_inventoryhud'

-- Phone Settings
Config.PhoneModel = 'iPhone 17 Pro Max'
Config.DynamicIsland = true -- Enable Dynamic Island
Config.AlwaysOnDisplay = true -- Show time/notifications when phone is locked

-- Controls
Config.OpenKey = 'F1' -- Key to open phone
Config.EnableCommand = true -- Enable /phone command
Config.Command = 'phone'

-- Phone Item
Config.RequireItem = true -- Require phone item in inventory
Config.PhoneItem = 'phone' -- Item name for phone

-- Target System
Config.UseTarget = false -- Use target system for phone props
Config.TargetSystem = 'as-target' -- 'as-target', 'qb-target', 'ox_target'

-- Animations
Config.PhoneAnimation = {
    dict = 'cellphone@',
    anim = 'cellphone_text_in',
    flag = 49
}

-- Integration
Config.Integration = {
    Laptop = true, -- Sync with as-laptop
    Tablet = true, -- Sync with as-tablet
    SyncMessages = true, -- Sync messages between devices
    SyncNotes = true, -- Sync notes between devices
    SyncContacts = true, -- Sync contacts between devices
}

-- Apps
Config.Apps = {
    {
        id = 'phone',
        name = 'Phone',
        icon = 'fas fa-phone',
        color = '#10b981',
        enabled = true,
        order = 1
    },
    {
        id = 'messages',
        name = 'Messages',
        icon = 'fas fa-comment',
        color = '#3b82f6',
        enabled = true,
        order = 2
    },
    {
        id = 'contacts',
        name = 'Contacts',
        icon = 'fas fa-address-book',
        color = '#8b5cf6',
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
        id = 'camera',
        name = 'Camera',
        icon = 'fas fa-camera',
        color = '#6b7280',
        enabled = true,
        order = 5
    },
    {
        id = 'settings',
        name = 'Settings',
        icon = 'fas fa-cog',
        color = '#64748b',
        enabled = true,
        order = 6
    },
    {
        id = 'weather',
        name = 'Weather',
        icon = 'fas fa-cloud-sun',
        color = '#0ea5e9',
        enabled = true,
        order = 7
    },
    {
        id = 'notes',
        name = 'Notes',
        icon = 'fas fa-sticky-note',
        color = '#fbbf24',
        enabled = true,
        order = 8
    },
    {
        id = 'mail',
        name = 'Mail',
        icon = 'fas fa-envelope',
        color = '#3b82f6',
        enabled = true,
        order = 9
    },
    {
        id = 'maps',
        name = 'Maps',
        icon = 'fas fa-map-marked-alt',
        color = '#10b981',
        enabled = true,
        order = 10
    },
    {
        id = 'bank',
        name = 'Bank',
        icon = 'fas fa-university',
        color = '#ef4444',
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
    }
}

-- Dynamic Island Notifications
Config.DynamicIslandNotifications = {
    calls = true,
    messages = true,
    music = true,
    navigation = true,
    charging = true
}

-- Notifications
Config.Notifications = {
    duration = 5000, -- 5 seconds
    sound = true,
    vibration = true
}

-- Contacts
Config.DefaultContacts = {
    {
        name = 'Emergency Services',
        number = '911',
        favorite = true,
        blocked = false
    },
    {
        name = 'Police',
        number = '911',
        favorite = true,
        blocked = false
    },
    {
        name = 'Ambulance',
        number = '911',
        favorite = true,
        blocked = false
    }
}

-- Messages
Config.Messages = {
    maxLength = 500,
    deleteOldMessages = true,
    deleteAfterDays = 30
}

-- Photos
Config.Photos = {
    maxPhotos = 100,
    photoQuality = 'high', -- 'low', 'medium', 'high', 'ultra'
    autoUpload = false
}

-- Battery
Config.Battery = {
    enabled = true,
    drainRate = 0.1, -- Percent per minute when in use
    chargeRate = 2.0, -- Percent per minute when charging
    lowBatteryThreshold = 20
}

-- Webhooks
Config.Webhooks = {
    calls = '',
    messages = '',
    photos = '',
    general = ''
}

-- Locales
Config.Locale = 'en'

Config.Locales = {
    ['en'] = {
        ['phone_opened'] = 'Phone opened',
        ['phone_closed'] = 'Phone closed',
        ['no_phone'] = 'You don\'t have a phone',
        ['call_incoming'] = 'Incoming call from %s',
        ['call_started'] = 'Call started',
        ['call_ended'] = 'Call ended',
        ['message_sent'] = 'Message sent',
        ['message_received'] = 'New message from %s',
        ['photo_taken'] = 'Photo taken',
        ['battery_low'] = 'Battery low (%s%%)',
        ['battery_dead'] = 'Phone battery dead',
        ['charging'] = 'Charging...'
    }
}
