
-- ====================================
-- ox_inventory Item Definitions
-- ====================================
-- Add these to your ox_inventory/data/items.lua file:

-- DRUGS
['weed'] = {
    label = 'Weed',
    weight = 50,
    stack = true,
    close = true,
    description = 'Some dried cannabis buds',
    client = {
        status = { drunk = 100000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_cs_ciggy_01', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        usetime = 3000,
    }
},

['weed_brick'] = {
    label = 'Weed Brick',
    weight = 1000,
    stack = true,
    close = true,
    description = 'A brick of compressed weed (1kg)',
},

['coke'] = {
    label = 'Cocaine',
    weight = 50,
    stack = true,
    close = true,
    description = 'Pure white powder',
    client = {
        status = { drunk = 100000 },
        anim = { dict = 'switch@trevor@trev_smoking_meth', clip = 'trev_smoking_meth_loop' },
        usetime = 3000,
    }
},

['coke_brick'] = {
    label = 'Cocaine Brick',
    weight = 1000,
    stack = true,
    close = true,
    description = 'A brick of cocaine (1kg)',
},

['meth'] = {
    label = 'Methamphetamine',
    weight = 50,
    stack = true,
    close = true,
    description = 'Crystal meth',
    client = {
        status = { drunk = 100000 },
        anim = { dict = 'switch@trevor@trev_smoking_meth', clip = 'trev_smoking_meth_loop' },
        usetime = 3000,
    }
},

['lsd'] = {
    label = 'LSD',
    weight = 5,
    stack = true,
    close = true,
    description = 'Psychedelic paper tabs',
    client = {
        status = { drunk = 200000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        usetime = 2000,
    }
},

-- MATERIALS
['weed_seed'] = {
    label = 'Weed Seeds',
    weight = 10,
    stack = true,
    close = true,
    description = 'Cannabis seeds for growing',
},

['coca_leaf'] = {
    label = 'Coca Leaves',
    weight = 25,
    stack = true,
    close = true,
    description = 'Raw coca plant leaves',
},

['pseudoephedrine'] = {
    label = 'Pseudoephedrine',
    weight = 20,
    stack = true,
    close = true,
    description = 'Chemical precursor for meth',
},

['lsd_paper'] = {
    label = 'Blotter Paper',
    weight = 5,
    stack = true,
    close = true,
    description = 'Paper for making LSD tabs',
},

['chemical'] = {
    label = 'Chemical',
    weight = 50,
    stack = true,
    close = true,
    description = 'Industrial chemicals',
},