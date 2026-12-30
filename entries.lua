-- What the main menu offers. An entry that belongs to another addon says which one, a file that shows it is
-- installed (from Ashita\addons\) and what to tell who does not have it.

-- Where to get each addon. Fill in an address when it is published: the menu shows it on the gray entry.
local LINKS = {
    journal = 'github.com/AndreWesleyPS/ffxi-journal',
    satchel = 'github.com/AndreWesleyPS/XIUI', -- Inventory and Equipment
    skillbook = 'github.com/AndreWesleyPS/ffxi-skillbook',
    softcam = 'github.com/AndreWesleyPS/ffxi-softcam',
    mogprofiles = 'github.com/AndreWesleyPS/ffxi-mogprofiles',
}

return {
    {
        name = 'Character',
        entries = {
            {
                label = 'Inventory', addon = 'xiui', file = 'xiui/modules/satchel/pad.lua', link = LINKS.satchel,
                command = '/xiui satchel', title = 'XIUI with the controller Satchel',
                about = 'Your bags, with the controller.',
            },
            {
                label = 'Equipment', addon = 'xiui', file = 'xiui/modules/satchel/equipment.lua', link = LINKS.satchel,
                command = '/xiui satchel gear', title = 'XIUI with the equipment window',
                about = 'What you wear and your gear sets.',
            },
            {
                label = 'Skill Book', addon = 'skillbook', file = 'skillbook/skillbook.lua',
                command = '/skillbook', title = 'the Skill Book addon', link = LINKS.skillbook,
                about = 'Spells, abilities and weapon skills, to pin on the hotbar.',
            },
        },
    },
    {
        name = 'Adventure',
        entries = {
            {
                label = 'Map', addon = 'journal', file = 'journal/map/worldmap.lua',
                command = '/worldmap', title = 'the Journal addon', link = LINKS.journal,
                about = 'The map of the world.',
            },
            {
                label = 'Journal', addon = 'journal', file = 'journal/journal.lua',
                command = '/journal', title = 'the Journal addon', link = LINKS.journal,
                about = 'Missions, quests and more.',
            },
        },
    },
    {
        name = 'System',
        entries = {
            {
                label = 'Camera', addon = 'softcam', file = 'softcam/softcam.lua',
                command = '/softcam', title = 'the Softcam addon', link = LINKS.softcam,
                about = 'Camera options: invert left and right, up and down.',
            },
            {
                label = 'Mog Profiles', addon = 'mogprofiles', file = 'mogprofiles/mogprofiles.lua',
                command = '/profiles', title = 'the Mog Profiles addon', link = LINKS.mogprofiles,
                about = 'Save and apply the settings of your addons.',
            },
            {
                label = 'Log Out', command = '/logout', confirm = 'Log out',
                about = 'Back to the character selection.',
            },
            {
                label = 'Exit Game', command = '/shutdown', confirm = 'Exit the game',
                about = 'Closes the game.',
            },
        },
    },
}
