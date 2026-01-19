Config = {}

-- Framework Selection: 'as-core', 'qb-core', or 'esx'
-- Set to 'auto' for automatic detection
Config.Framework = 'auto' -- Change to 'as-core', 'qb-core', or 'esx' if you want to force a specific framework

-- Insurance Settings
Config.InsuranceCompany = "Los Santos Insurance Co."
Config.InsuranceNPC = {
    model = 'a_m_y_business_02',
    coords = vector4(-1082.09, -247.54, 37.76, 206.93), -- Legion Square Insurance Office
    blip = {
        enabled = true,
        sprite = 521,
        color = 3,
        scale = 0.7,
        label = "Vehicle Insurance"
    }
}

-- Insurance Plans
Config.InsurancePlans = {
    basic = {
        label = "Basic Coverage",
        price = 5000,
        coverage = 50, -- 50% of vehicle value covered
        deductible = 1000,
        description = "Basic protection - 50% coverage with $1,000 deductible"
    },
    standard = {
        label = "Standard Coverage",
        price = 10000,
        coverage = 75, -- 75% of vehicle value covered
        deductible = 500,
        description = "Standard protection - 75% coverage with $500 deductible"
    },
    premium = {
        label = "Premium Coverage",
        price = 20000,
        coverage = 100, -- 100% of vehicle value covered
        deductible = 0,
        description = "Full protection - 100% coverage with no deductible"
    }
}

-- Insurance Duration (in days)
Config.InsuranceDuration = 30 -- Insurance lasts 30 days

-- Claim Settings
Config.ClaimCooldown = 3600 -- Cooldown between claims in seconds (1 hour)
Config.ClaimProcessingTime = 300 -- Time to process claim in seconds (5 minutes)
Config.MaxClaimsPerDay = 3 -- Maximum claims allowed per day

-- Vehicle Value Multipliers (used to calculate payout)
Config.VehicleClassValues = {
    [0] = 10000,  -- Compacts
    [1] = 15000,  -- Sedans
    [2] = 25000,  -- SUVs
    [3] = 20000,  -- Coupes
    [4] = 30000,  -- Muscle
    [5] = 35000,  -- Sports Classics
    [6] = 50000,  -- Sports
    [7] = 75000,  -- Super
    [8] = 8000,   -- Motorcycles
    [9] = 12000,  -- Off-road
    [10] = 20000, -- Industrial
    [11] = 18000, -- Utility
    [12] = 25000, -- Vans
    [13] = 5000,  -- Cycles
    [14] = 15000, -- Boats
    [15] = 30000, -- Helicopters
    [16] = 40000, -- Planes
    [17] = 25000, -- Service
    [18] = 15000, -- Emergency
    [19] = 20000, -- Military
    [20] = 35000, -- Commercial
    [21] = 10000  -- Trains
}

-- Notification Settings
Config.UseOXLib = false -- Set to true if using ox_lib for notifications

-- Debug Mode
Config.Debug = false
