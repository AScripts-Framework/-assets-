Config = {}

-- General Settings
Config.MenuKey = 'F7' -- Key to open drug menu
Config.PoliceJobs = {'police', 'sheriff'} -- Jobs that get notified
Config.MinPoliceOnline = 0 -- Minimum police needed for drug activities
Config.UseMinigames = true -- Enable minigames for crafting/selling

-- Drug Items (must exist in ox_inventory)
Config.Drugs = {
    -- Weed
    {
        item = 'weed',
        label = 'Weed',
        price = {min = 50, max = 100},
        sellChance = 85, -- % chance ped will buy
        policeAlert = 10, -- % chance to alert police
        effects = {
            duration = 60000, -- 60 seconds
            walkStyle = 'MOVE_M@DRUNK@SLIGHTLYDRUNK',
            screenEffect = 'DrugsMichaelAliensFight'
        }
    },
    {
        item = 'weed_brick',
        label = 'Weed Brick',
        price = {min = 800, max = 1200},
        sellChance = 70,
        policeAlert = 25,
        requiresLab = true
    },
    
    -- Cocaine
    {
        item = 'coke',
        label = 'Cocaine',
        price = {min = 150, max = 250},
        sellChance = 75,
        policeAlert = 20,
        effects = {
            duration = 45000,
            walkStyle = 'MOVE_M@DRUNK@VERYDRUNK',
            screenEffect = 'DrugsDrivingIn',
            speedBoost = 1.2
        }
    },
    {
        item = 'coke_brick',
        label = 'Cocaine Brick',
        price = {min = 2500, max = 3500},
        sellChance = 60,
        policeAlert = 35,
        requiresLab = true
    },
    
    -- Meth
    {
        item = 'meth',
        label = 'Methamphetamine',
        price = {min = 200, max = 300},
        sellChance = 70,
        policeAlert = 25,
        effects = {
            duration = 90000,
            walkStyle = 'MOVE_M@DRUNK@MODERATEDRUNK',
            screenEffect = 'DrugsMichaelAliensFightOut',
            healthRegen = true
        }
    },
    
    -- LSD
    {
        item = 'lsd',
        label = 'LSD Tab',
        price = {min = 75, max = 150},
        sellChance = 80,
        policeAlert = 15,
        effects = {
            duration = 120000,
            walkStyle = 'MOVE_M@DRUNK@VERYDRUNK',
            screenEffect = 'ChopVision',
            hallucinations = true
        }
    },
}

-- Raw Materials (for crafting)
Config.Materials = {
    {item = 'weed_seed', label = 'Weed Seed'},
    {item = 'coca_leaf', label = 'Coca Leaf'},
    {item = 'pseudoephedrine', label = 'Pseudoephedrine'},
    {item = 'lsd_paper', label = 'Blotter Paper'},
    {item = 'chemical', label = 'Chemical'},
}

-- NPC Drug Dealers (buy materials from them)
Config.Dealers = {
    {
        name = 'Street Dealer',
        model = 'g_m_m_chicold_01',
        coords = vector4(1.35, -1080.43, 29.2, 70.0),
        items = {
            {item = 'weed_seed', price = 25, stock = 50},
            {item = 'lsd_paper', price = 10, stock = 100},
        },
        blip = {
            enabled = false, -- Hidden dealer
            sprite = 140,
            color = 1,
            label = 'Dealer'
        }
    },
    {
        name = 'Chemical Supplier',
        model = 'g_m_m_chemwork_01',
        coords = vector4(2434.0, 4968.5, 42.3, 315.0),
        items = {
            {item = 'coca_leaf', price = 50, stock = 30},
            {item = 'pseudoephedrine', price = 75, stock = 20},
            {item = 'chemical', price = 100, stock = 15},
        },
        blip = {
            enabled = false,
            sprite = 499,
            color = 1,
            label = 'Supplier'
        }
    },
}

-- Drug Labs (IPL locations)
Config.Labs = {
    -- Weed Lab
    {
        name = 'Weed Farm',
        type = 'weed',
        coords = vector3(1066.0, -3183.3, -39.2),
        ipl = 'bkr_biker_interior_placement_interior_2_biker_dlc_int_01_milo',
        entrance = vector3(1088.8, -3187.7, -38.9),
        heading = 180.0,
        blip = {
            enabled = true,
            sprite = 496,
            color = 2,
            label = 'Weed Farm'
        },
        crafting = {
            {
                input = {
                    {item = 'weed_seed', count = 10},
                    {item = 'chemical', count = 2}
                },
                output = {item = 'weed', count = 20},
                duration = 10000, -- 10 seconds
                minigame = 'skillcheck'
            },
            {
                input = {
                    {item = 'weed', count = 25}
                },
                output = {item = 'weed_brick', count = 1},
                duration = 15000,
                minigame = 'skillcheck'
            }
        }
    },
    
    -- Cocaine Lab
    {
        name = 'Cocaine Lab',
        type = 'coke',
        coords = vector3(1093.5, -3195.6, -38.9),
        ipl = 'bkr_biker_interior_placement_interior_1_biker_dlc_int_01_milo',
        entrance = vector3(1093.6, -3196.6, -38.9),
        heading = 180.0,
        blip = {
            enabled = true,
            sprite = 501,
            color = 0,
            label = 'Cocaine Lab'
        },
        crafting = {
            {
                input = {
                    {item = 'coca_leaf', count = 15},
                    {item = 'chemical', count = 5}
                },
                output = {item = 'coke', count = 10},
                duration = 12000,
                minigame = 'skillcheck'
            },
            {
                input = {
                    {item = 'coke', count = 30}
                },
                output = {item = 'coke_brick', count = 1},
                duration = 20000,
                minigame = 'skillcheck'
            }
        }
    },
    
    -- Meth Lab
    {
        name = 'Meth Lab',
        type = 'meth',
        coords = vector3(1009.5, -3196.6, -38.9),
        ipl = 'bkr_biker_interior_placement_interior_0_biker_dlc_int_01_milo',
        entrance = vector3(997.0, -3200.5, -36.4),
        heading = 270.0,
        blip = {
            enabled = true,
            sprite = 499,
            color = 6,
            label = 'Meth Lab'
        },
        crafting = {
            {
                input = {
                    {item = 'pseudoephedrine', count = 10},
                    {item = 'chemical', count = 8}
                },
                output = {item = 'meth', count = 15},
                duration = 18000,
                minigame = 'thermite'
            }
        }
    },
}

-- Street Selling Zones
Config.SellingZones = {
    {
        name = 'Grove Street',
        coords = vector3(127.9, -1930.1, 21.4),
        radius = 150.0,
        pedDensity = 'high', -- high, medium, low
        policeAlert = 15,
        priceMultiplier = 1.0,
        blip = {
            enabled = false, -- Don't show selling zones to avoid meta
            sprite = 280,
            color = 1,
            label = 'Drug Zone'
        }
    },
    {
        name = 'Mirror Park',
        coords = vector3(1201.0, -697.0, 61.0),
        radius = 120.0,
        pedDensity = 'medium',
        policeAlert = 20,
        priceMultiplier = 1.2
    },
    {
        name = 'Vespucci Beach',
        coords = vector3(-1284.0, -1115.0, 7.0),
        radius = 100.0,
        pedDensity = 'high',
        policeAlert = 10,
        priceMultiplier = 0.9
    },
    {
        name = 'Sandy Shores',
        coords = vector3(1905.0, 3740.0, 32.0),
        radius = 200.0,
        pedDensity = 'low',
        policeAlert = 5,
        priceMultiplier = 0.8
    },
}

-- Drug Effects Configuration
Config.Effects = {
    enableWalkstyle = true,
    enableScreenEffects = true,
    enableArmor = true, -- Some drugs give temp armor
    enableHealth = true, -- Some drugs regen health
    enableSpeed = true, -- Some drugs increase speed
}

-- Police Configuration
Config.Police = {
    notifyOnSell = true,
    notifyOnCraft = true,
    notifyRadius = 300.0, -- Radius for blip on map
    blipDuration = 60000, -- 60 seconds
    blipColor = 1, -- Red
    blipSprite = 161, -- Drug icon
}

-- Minigame Settings
Config.Minigames = {
    skillcheck = {
        difficulty = 'medium', -- easy, medium, hard
        rounds = 3
    },
    thermite = {
        time = 10,
        gridsize = 6,
        incorrectBlocks = 3
    }
}

-- Logging
Config.EnableLogging = true
Config.WebhookURL = '' -- Discord webhook for drug activities
