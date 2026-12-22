------------------------------------------------------------------------------------------------------------------------
-- Cheat Engine toolkit for Samurai Warriors 2 - Xtreme Legends (PlayStation 2).
------------------------------------------------------------------------------------------------------------------------
-- Author                  | Zé Gabriel
-- Repository              | https://github.com/jgdscarvalho
-- License                 | MIT
-- SPDX-License-Identifier | MIT
-- Game                    | Samurai Warriors 2 - Xtreme Legends
-- Platform                | PlayStation 2
-- Version                 | SLUS-21462
-- Description             | All officers and bodyguards tables.
------------------------------------------------------------------------------------------------------------------------

--- A table of colors used as palette of record colors.
local colors = {
    SOFT_RED      = 225 + (128 * 256) + (128 * 65536), -- R: 225 | G: 128 | B: 128
    EMERALD_GREEN =   0 + (255 * 256) + (128 * 65536), -- R:   0 | G: 255 | B: 128
    PINK          = 255 + (128 * 256) + (255 * 65536), -- R: 255 | G: 128 | B: 255
    ORANGE        = 255 + (128 * 256) + (  0 * 65536), -- R: 255 | G: 128 | B:   0
    LIGHT_GREEN   = 128 + (255 * 256) + (128 * 65536), -- R: 128 | G: 255 | B: 128
    BLUE          = 128 + (128 * 256) + (255 * 65536), -- R: 128 | G: 128 | B: 255
    YELLOW        = 255 + (255 * 256) + (  0 * 65536), -- R: 255 | G: 255 | B:   0
    CYAN          = 128 + (255 * 256) + (255 * 65536), -- R: 128 | G: 255 | B: 255
}

------------------------------------------------------------------------------------------------------------------------

--- Scans the memory to locate Yukimura's statistics (at level 1) base address.
---
--- @return number The memory address corresponding to Yukimura's table.
local function search_yukimura_address()
    print("Searching for Yukimura Sanada's address...")

    -- This scan attempts to locate Yukimura's base statistics as an array of bytes.
    local scan = AOBScan("73 00 00 00 5C 00 00 00 58 00 00 00 5B 00 00 00 \z
                          5C 00 00 00 6E 00 00 00 72 00 00 00 5D 00 00 00")

    -- The offset that points to the experience value used as base address to find all other addresses.
    local offset = 32

    if not scan or scan.Count == 0 then
        error("No address has been found! Are you running the script with an empty save?")
    end

    -- Iterate through the scan results to find the first address after the module's base address.
    -- This ensures the correct address is returned, since multiple static instances of Yukimura's data may be found.
    for i = 0, scan.Count - 1 do
        local address = tonumber(scan[i], 16) + offset

        print(string.format("Checking address: %X...", address))

        -- The true Yukimura's address is usually the second one.
        if i == 1 then
            print(string.format("Yukimura's address found, address %X!", address))

            scan.destroy()

            return address
        end
    end

    scan.destroy()

    error("The master address was not found! Are you running the script with an empty save?")
end

------------------------------------------------------------------------------------------------------------------------

--- Creates the "Attributes" sub-group for an officer or bodyguard.
---
--- @param base_address number The base address of the officer/bodyguard.
--- @param parent_header any The parent header to which the "Attributes" table will be attached.
local function create_attribute_records(base_address, parent_header)
    local statistics_header = AddressList.createMemoryRecord()

    statistics_header.Description = "Attributes"
    statistics_header.IsGroupHeader = true
    statistics_header.Parent = parent_header
    statistics_header.DisplayAsChild = true

    local attributes_struct = { -- Size: 36 bytes (4 * 9).
        "Experience",
        "Luck",
        "Dexterity",
        "Speed",
        "Ride",
        "Defense",
        "Attack",
        "Musou",
        "Life",
    }

    -- Create each statistic entry (offsets go backwards from base), in reverse order.
    for i = #attributes_struct, 1, -1 do
        local offset = -(i - 1) * 4
        local address = string.format("%X", base_address + offset)
        local description = attributes_struct[i]
        local entry = AddressList.createMemoryRecord()

        local color

        if description == "Life" then
            color = colors.EMERALD_GREEN
        elseif description == "Musou" then
            color = colors.PINK
        elseif description == "Attack" then
            color = colors.ORANGE
        elseif description == "Defense" then
            color = colors.LIGHT_GREEN
        else
            color = colors.BLUE
        end

        entry.Parent = statistics_header
        entry.Description = description
        entry.Address = address
        entry.VarType = vtDword
        entry.Color = color
        entry.DisplayAsChild = true
    end

    local level_entry = AddressList.createMemoryRecord()

    level_entry.Parent = statistics_header
    level_entry.Description = "Lv"
    level_entry.Address = string.format("%X", base_address + 4)
    level_entry.VarType = vtDword
    level_entry.Color = colors.BLUE
end

------------------------------------------------------------------------------------------------------------------------

--- Creates the "Skills" sub-group for an officer.
---
--- @param officer_address number The memory address of the officer.
--- @param parent_header any The parent header to which the "Skills" header will be attached.
local function create_skill_records(officer_address, parent_header)
    local skills_header = AddressList.createMemoryRecord()

    skills_header.Description = "Skills"
    skills_header.IsGroupHeader = true
    skills_header.Parent = parent_header
    skills_header.DisplayAsChild = true

    local skills_struct = { -- Size: 40 bytes (1 * 40).

        -- Ability: Increase character attributes.
        --
        -- Size: 10 bytes.
        "Vitality",
        "Focus",
        "Potence",
        "Fortitude",
        "Cavalier",
        "Impulse",
        "Grace",
        "Karma",
        "Sensei",
        "Master",

        -- Growth: Increase character growth.
        --
        -- Size: 10 bytes.
        "Vitality",
        "Focus",
        "Potence",
        "Fortitude",
        "Cavalier",
        "Impulse",
        "Grace",
        "Karma",
        "Sensei",
        "Acclaim",

        -- Battle: Increase character battle attributes.
        --
        -- Size: 10 bytes.
        "Reach",
        "Sickle",
        "Rage",
        "Chaos",
        "Resilience",
        "Element",
        "Ele-Charge",
        "Musou Power",
        "True Power",
        "Awakening",

        -- Special: Miscellaneous effects.
        --
        -- Size: 10 bytes.
        "Glutonny",
        "Cutthroat",
        "Equestrian",
        "Opportunity",
        "Ration",
        "Prodigy",
        "Discern",
        "Greed",
        "Fitness",
        "Plunder",
    }

    local base_skill_address = officer_address + 161 -- The first skill starts 161 bytes after the base address.

    -- Create memory records for each skill with appropriate label and color.
    for i = 1, #skills_struct do
        local address = string.format("%X", base_skill_address + (i - 1)) -- Directly use the base address for skills.

        -- Create an entry of the skills as array, useful to copy and paste the same skills between officers.
        if i == 1 then
            local skill_array_entry = AddressList.createMemoryRecord()

            skill_array_entry.Parent = skills_header
            skill_array_entry.DisplayAsChild = true
            skill_array_entry.Address = address
            skill_array_entry.Description = "Skills as Array[40]"
            skill_array_entry.VarType = vtByteArray
            skill_array_entry.Aob.Size = 40
            skill_array_entry.ShowAsHex = true
        end

        local entry = AddressList.createMemoryRecord()

        entry.Parent = skills_header
        entry.Address = address
        entry.Description = skills_struct[i]
        entry.VarType = vtByte

        -- Set the description color based on skill category, to match in-game colors.
        if i <= 10 then
            entry.Color = colors.CYAN
        elseif i <= 20 then
            entry.Color = colors.YELLOW
        elseif i <= 30 then
            entry.Color = colors.SOFT_RED
        else
            entry.Color = colors.LIGHT_GREEN
        end
    end
end

------------------------------------------------------------------------------------------------------------------------

--- Creates the "S. Skills" sub-group for an officer.
---
--- @param officer_address number The memory address of the officer.
--- @param parent_header any The parent header to which the "Special Skills" header will be attached.
local function create_special_skill_records(officer_address, parent_header)
    local entry = AddressList.createMemoryRecord()

    entry.Parent = parent_header
    entry.DisplayAsChild = true
    entry.Address = officer_address + 201
    entry.Description = "Self Skill"
    entry.VarType = vtByte

    local entry = AddressList.createMemoryRecord()

    entry.Parent = parent_header
    entry.DisplayAsChild = true
    entry.Address = officer_address + 204 -- Offsets 202 and 203 were ignored since looks like they are padding.
    entry.Description = "S. Skills (Bitmask)"
    entry.VarType = vtDword
    entry.ShowAsHex = true
end

------------------------------------------------------------------------------------------------------------------------

--- Creates the "Weapons" sub-group for an officer.
---
--- @param base_address number The base memory address of the officer. The first weapon starts 8 bytes after this address.
--- @param parent_header any The parent group to which the "Weapons" group will be attached.
local function create_weapon_records(base_address, parent_header)
    local weapons_header = AddressList.createMemoryRecord()

    weapons_header.IsGroupHeader = true
    weapons_header.Parent = parent_header
    weapons_header.Description = "Weapons"
    weapons_header.DisplayAsChild = true

    local weapon_struct = { -- Size: 19 bytes.

        -- Weapon identifier.
        --
        --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        -- Yukimura Sanada           | 000: Cross Spear          | 001: Lunar Spear          | 002: Crimson Fang         | 003: Dragon's Tail        | 004: Tiger's Blood
        -- Keiji Maeda               | 005: Double Pike          | 006: Snake Tongue         | 007: Ogre Horn            | 008: Divine Mandible      | 009: Winged Serpent
        -- Nobunaga Oda              | 010: King's Sword         | 011: King's Rage          | 012: Demon's Slayer       | 013: Demon Regalla        | 014: Muramasa
        -- Mistuhide Akechi          | 015: Katana               | 016: Masterpiece          | 017: Hallowed Edge        | 018: Gilded Talon         | 019: Liberator
        -- Kenshin Uesugi            | 020: Spiked Blade         | 021: Seven Spirits        | 022: Barbed Fang          | 023: Frozen Flame         | 024: Bishamonten's Fury
        -- Oichi                     | 025: Cup & Ball           | 026: Cup & Stone          | 027: Cup & Iron           | 028: Cup & Gold           | 029: Golden Grail
        -- Okuni                     | 030: Umbrella             | 031: Dance Parasol        | 032: Scomed Moon          | 033: Raging Sun           | 034: Heavenly Flower
        -- Magoichi Saika            | 035: Musket               | 036: Silver Trigger       | 037: Thunder Thrower      | 038: Marksman's Pride     | 039: Sengoku Spear
        -- Shingen Takeda            | 040: War Fan              | 041: Takeda Fan           | 042: Pressed Element      | 043: Heaven's Sign        | 044: Fūrin Kazan
        -- Masamune Date             | 045: Blade & Pistol       | 046: Edge & Powder        | 047: Metal & Fire         | 048: Manhunters           | 049: Hell's Dragons
        -- Nō                        | 050: Hand Claw            | 051: Spider Sting         | 052: Scorpion Tail        | 053: Delicious Venom      | 054: Blood Viper
        -- Hanzō Hattori             | 055: Scythe               | 056: Flash Cutter         | 057: Shadow Fang          | 058: Chained Dragon       | 059: Sudden Death
        -- Ranmaru Mori              | 060: Long Sword           | 061: Brave Metal          | 062: Storm Blade          | 063: Iron Vengeance       | 064: Prodigious Brand
        -- Hideyoshi Toyotomi        | 065: Triple Staff         | 066: Painful Triad        | 067: Monster Bones        | 068: Simian Sansetsu      | 069: Mighty Claw
        -- Tadakatsu Honda           | 070: Great Spear          | 071: Tiger Slayer         | 072: War Trident          | 073: Tonbo-giri           | 074: Demon's Tongue
        -- Ina                       | 075: Long Bow             | 076: Bladed Bow           | 077: Wind Rider           | 078: Colled Viper         | 079: Celestial Archer
        -- Ieyasu Tokugawa           | 080: Cannon Spear         | 081: Fuse Pike            | 082: Boom Blade           | 083: Quake Maker          | 084: Earth Render
        -- Mitsunari Ishida          | 085: Folding Fan          | 086: Fuji's Grace         | 087: Open Valor           | 088: Golden Frill         | 089: Heaven's Bliss
        -- Nagamasa Azai             | 090: Lance                | 091: Knight's Staff       | 092: Impaler              | 093: King's Honor         | 094: Oichi's Faith
        -- Sakon Shima               | 095: Broadsword           | 096: Machete              | 097: Body Cleaver         | 098: Wrecking Blade       | 099: Fiery Destruction
        -- Yoshihiro Shimazu         | 100: War Hammer           | 101: Giant's Mallet       | 102: Bone Grinder         | 103: Beast Crusher        | 104: Disintegrater
        -- Ginchiyo Tachibana        | 105: Serrate Blade        | 106: Lighting Sword       | 107: Thunder's Roar       | 108: Heaven's Bite        | 109: Raging Tempest
        -- Kanetsugu Naoe            | 110: Sword & Charms       | 111: Metal & Magic        | 112: Sacred Arms          | 113: Evil's Bane          | 114: Truth & Honor
        -- Nene                      | 115: Flying Swords        | 116: Kunoichi Blades      | 117: Tempered Windg       | 118: Devil Feathers       | 119: Soaring Steel
        -- Kotarō Fūma               | 120: Gauntlet             | 121: Chaos Guards         | 122: Demon Claws          | 123: Thorns of Peril      | 124: Infernal Fists
        -- Musashi Miyamoto          | 125: Twin Blades          | 126: Rage & Desire        | 127: Skill & Finesse      | 128: Mastery & Vision     | 129: Courage & Conviction
        -- Toshiie Maeda             | 130: Training Blades      | 131: Strength & Loyalty   | 132: Valor & Trust        | 133: Dragon's Bite        | 134: Katsuie's Pride
        -- Motochika Chōsokabe       | 135: Shamisen             | 136: Tsugaru-jamisen      | 137: Silken Strings       | 138: Golden Ginkgo        | 139: Faltal Echo
        -- Gracia                    | 140: Bracelet             | 141: Emerald Brace        | 142: Exalted Beauty       | 143: Sacred Grace         | 144: Divine Mercy
        -- Yoshimoto Imagawa         | 145: Cloth Kemari         | 146: Leather Kemari       | 147: Silk Kemari          | 148: Noble Kemari         | 149: Elite Kemari
        -- Kojirō Sasaki             | 150: Nodachi              | 151: Drying Pole          | 152: Blade of Ganryū      | 153: Deathly Shadow       | 152: Eternal Sleep
        -- Katsuie Shibata           | 155: Twin Axes            | 156: Black Whirlwind      | 157: Land and Sky         | 158: Heaven and Earth     | 159: Epoch Makers
        --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        --
        -- Size: 1 byte.
        "Identifier",

        -- Weapon element identifier, following.
        --
        --   0 | Empty
        --   1 | Fire
        --   2 | Ice
        --   3 | Thunder
        --   4 | Wind
        --   5 | Death
        --
        -- Size: 1 byte.
        "Element",

        -- An array of 8 bytes, each 1 byte containing the type of attribute boost for that slot, following:
        --
        --   00 | Life
        --   01 | Musou
        --   02 | Attack:
        --   03 | Defense
        --   04 | Ride
        --   05 | Speed
        --   06 | Dexterity
        --   07 | Luck
        --   08 | Musou Charge
        --   09 | Range
        --   0A | Empty
        --
        -- Any other value placed become 0A, empty slot.
        --
        -- Size: 8 bytes (1 * 8).
        "Slot 1: Type",
        "Slot 2: Type",
        "Slot 3: Type",
        "Slot 4: Type",
        "Slot 5: Type",
        "Slot 6: Type",
        "Slot 7: Type",
        "Slot 8: Type",

        -- An array of 8 bytes, each 1 byte containing the power of attribute boost for that slot.
        --
        -- A non-cheated range in-game is between 0 and 20.
        --
        -- Size: 8 bytes (1 * 8).
        "Slot 1: Power",
        "Slot 2: Power",
        "Slot 3: Power",
        "Slot 4: Power",
        "Slot 5: Power",
        "Slot 6: Power",
        "Slot 7: Power",
        "Slot 8: Power",

        -- How many slots are available on that weapon.
        --
        -- Size: 1 byte.
        "Nº Slots",
    }

    local first_weapon_address = base_address + 8 -- 8 bytes offset.
    local weapon_block_size = 19

    for i = 0, 7 do
        local weapon_header = AddressList.createMemoryRecord()

        weapon_header.Description = "Weapon " .. (i + 1)
        weapon_header.IsGroupHeader = true
        weapon_header.Parent = weapons_header
        weapon_header.DisplayAsChild = true

        for j = 0, weapon_block_size - 1 do -- 19 bytes per weapon block.
            local address = string.format("%X", first_weapon_address + (i * weapon_block_size) + j)

            -- Create an entry of the elements and slots as array.
            -- Useful to copy and paste the same boosts between weapons.
            if j == 1 then
                local weapon_array_entry = AddressList.createMemoryRecord()

                weapon_array_entry.Parent = weapon_header
                weapon_array_entry.DisplayAsChild = true
                weapon_array_entry.Address = address
                weapon_array_entry.Description = "Boosts as Array[18]"
                weapon_array_entry.VarType = vtByteArray
                weapon_array_entry.Aob.Size = 18
                weapon_array_entry.ShowAsHex = true
            end

            local entry = AddressList.createMemoryRecord()

            entry.Parent = weapon_header
            entry.Description = weapon_struct[j + 1]
            entry.Address = address
            entry.VarType = vtByte
            entry.DisplayAsChild = true
        end
    end
end

------------------------------------------------------------------------------------------------------------------------

--- Creates the "Officers" group on the root address list.
---
--- @param yukimura_address number The memory address of Yukimura Sanada (base address of all officers).
local function create_officer_records(yukimura_address)
    local officers_header = AddressList.createMemoryRecord()

    officers_header.Description = "Officers"
    officers_header.IsGroupHeader = true

    local officers_struct = {
        "Yukimura Sanada",
        "Keiji Maeda",
        "Nobunaga Oda",
        "Mitsuhide Akechi",
        "Kenshin Uesugi",
        "Oichi",
        "Okuni",
        "Magoichi Saika",
        "Shingen Takeda",
        "Masamune Date",
        "Nō",
        "Hanzō Hattori",
        "Ranmaru Mori",
        "Hideyoshi Toyotomi",
        "Tadakatsu Honda",
        "Ina",
        "Ieyasu Tokugawa",
        "Mitsunari Ishida",
        "Nagamasa Azai",
        "Sakon Shima",
        "Yoshihiro Shimazu",
        "Ginchiyo Tachibana",
        "Kanetsugu Naoe",
        "Nene",
        "Kotarō Fūma",
        "Musashi Miyamoto",
        "Toshiie Maeda",
        "Motochika Chōsokabe",
        "Gracia",
        "Yoshimoto Imagawa",
        "Kojirō Sasaki",
        "Katsuie Shibata",
    }

    -- Iterate through each officer and create their own sub-header.
    for i = 1, #officers_struct do
        local base_address = yukimura_address + ((i - 1) * 240)
        local name = officers_struct[i] or ("Officer " .. i)

        local officer_header = AddressList.createMemoryRecord()

        officer_header.Description = name
        officer_header.IsGroupHeader = true
        officer_header.Parent = officers_header

        create_attribute_records(base_address, officer_header)
        create_weapon_records(base_address, officer_header)
        create_skill_records(base_address, officer_header)
        create_special_skill_records(base_address, officer_header)
    end
end

------------------------------------------------------------------------------------------------------------------------

--- Creates the "Guards" group on the root address list.
---
--- @param master_address number Memory address of Yukimura's table.
local function create_bodyguard_records(master_address)
    local guards_header = AddressList.createMemoryRecord()

    guards_header.Description = "Guards"
    guards_header.IsGroupHeader = true

    local guards_struct = {
        "Takanobu Ryūzōji",
        "Kosuke Anayama",
        "Shikanosuke Yamanaka",
        "Masatoshi Hoshima",
        "Moriyasu Tozawa",
        "Sekishūsai Yagyū",
        "Nobutsuna Kamiizumi",
        "Koma",
        "Nana",
        "Inu Ōura",
        "Matsu Maeda",
        "Kai",
        "Nagato Fujibayashi",
        "Isuke Ninokuruwa",
        "Tamba Momochi",
        "Sasuke Sarutobi",
        "Koji Kashin",
        "Maria Konishi",
        "Tiger Gamō",
        "Usui",
        "Tsune Katō",
        "Chiyojo Mochizuki",
        "Sukenao Inadome",
        "Hisatoki Tanegashima",
        "Zenjūbō Sugitani",
        "Dōjun Igasaki",
        "Jūzō Kakei",
        "Koshōshō",
        "Tatsuko Kyōgoku",
        "Myōrinni Yoshioka",
        "Chiyo Yamanouchi",
        "Tsuru",
        "Sansa Honinbō",
        "Shōki Kaisen",
        "Sūden Ishin",
        "Sōhō Takuan",
        "Tenkai Nankōbō",
        "Itoko Ikeda",
        "Sayuri",
        "Ise",
        "Aya",
        "Otsū Ono",
        "Mataichirō Namasue",
        "Yoemon Aochi",
        "Isa Miyoshi",
        "Kumawaka",
        "Seikai Miyoshi",
        "Rokurō Mochizuki",
        "Ginpachirō Ono",
        "Danzō Katō",
        "Saizō Kirigatuke",
        "Hisahide Matsunaga",
        "Yoshiteru Ashikaga",
        "Jōun Takahashi",
    }

    -- Iterate through each guard and create their own statistics address.
    for i = 1, #guards_struct do
        local base_address = master_address + ((i - 1) * 44)
        local guard_header = AddressList.createMemoryRecord()

        guard_header.Description = guards_struct[i] or ("Guard " .. i)
        guard_header.IsGroupHeader = true
        guard_header.Parent = guards_header

        create_attribute_records(base_address, guard_header)

        local unknown_entry = AddressList.createMemoryRecord()

        unknown_entry.Parent = guard_header
        unknown_entry.Description = "???" -- Padding?
        unknown_entry.Address = string.format("%X", base_address + 8)
        unknown_entry.VarType = vtDword
    end
end

------------------------------------------------------------------------------------------------------------------------

--- Applies the "hide when deactivated" option recursively to all group headers and memory records in the address list.
--- This ensures a cleaner layout by hiding collapsed children unless expanded.
local function collapse_all_headers()

    --- Recursively apply "moHideChildren" to all child records of a memory record.
    ---
    --- @param memory_record any The memory record to apply the option to.
    local function apply_recursive(memory_record)
        local group_header = 11

        -- Check if the memory record is a group header (Type == 11) or has children.
        if memory_record.Type == group_header or memory_record.Count > 0 then
            memory_record.Options = "moHideChildren"
            memory_record.IsCollapsed = false

            -- Recursively apply to each child record.
            for i = 1, memory_record.Count do
                apply_recursive(memory_record.Child[i - 1])
            end
        end
    end

    local address_list = getAddressList()

    print("Collapsing all headers...")

    -- Apply recursively to all top-level records.
    for i = 0, address_list.Count - 1 do
        apply_recursive(address_list.MemoryRecord[i])
    end

    -- Refresh the UI if the form is available.
    if getMainForm() then
        getMainForm().refresh()
    end
end

------------------------------------------------------------------------------------------------------------------------

--- Runs the script and creates the game memory records.
---
--- Run the script with an empty save while the game is at the "There is no memory card (PS2) in MEMORY CARD slot"
--- screen so the game has loaded its default in-memory data layout.
local function run()
    local master_address = search_yukimura_address()

    create_officer_records(master_address)
    create_bodyguard_records(master_address + 0x1E00)
    collapse_all_headers()
end

------------------------------------------------------------------------------------------------------------------------

run()
