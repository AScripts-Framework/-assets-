Config = Config or {}

-- Radio Settings
Config.RadioItem = 'radio' -- ox_inventory item name

-- Key to open radio
Config.RadioKey = 'CAPITAL' -- Change to desired key

-- Restricted Frequencies (only certain jobs can access)
Config.RestrictedFrequencies = {
    {min = 1.0, max = 1.0, jobs = {'police', 'sheriff'}, label = 'Police'},
    {min = 2.0, max = 2.0, jobs = {'ambulance', 'doctor'}, label = 'EMS'},
}

-- Public frequency range
Config.PublicFrequencyRange = {
    min = 1.0,
    max = 300.0
}

-- Radio Settings
Config.Radio = {
    defaultVolume = 50, -- 0-100
    maxRange = 1000.0, -- Max transmission range in meters
    enableClicks = true, -- Radio click sounds
    enableAnimation = true, -- Play animation when using radio
    enableProximity = false, -- Enable proximity chat on radio
}

-- Sounds
Config.Sounds = {
    click = 'radio_click',
    static = 'radio_static',
    beep = 'radio_beep'
}

-- Animations
Config.Animation = {
    dict = 'cellphone@',
    clip = 'cellphone_text_in',
    flag = 49
}

-- Discord Logging
Config.Logging = {
    enabled = false,
    webhook = '', -- Discord webhook URL
    logFrequencyChanges = true,
    logChannelJoins = true
}
