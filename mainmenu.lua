--[[
Main Menu (AndreWesleyPS, 2026-12): Start opens a menu in the style of the game, with the other addons in it.

  Start           opens and closes
  Left / Right    the category (L1 / R1 too)
  Up / Down       the entry
  Cross           opens it
  Circle          back, then closes
  /mainmenu       the same as Start

While it is open, a button that another addon already used, or one pressed with L2 or R2 held (the hotbar), is not
of this menu.

Who else listens to Start: the Journal closes itself with it, and leaves it to this menu while "mainmenu_present"
keeps arriving. The windows of the other addons say they are open with "xiui_menu_open" and "ffxi_journal_open";
this menu does not open over them, and says the same while it is open, so the jump and the map leave the buttons.
'1s' means "the buttons are taken, but the menu may open over it" (L1 held in the Skill Book, the Softcam window).
]]

addon.name = 'mainmenu'
addon.author = 'AndreWesleyPS'
addon.version = '1.0.0'
addon.desc = 'A main menu on Start, in the style of the game, made for the controller.'

require('common')
local ffi = require('ffi')
local window = require('window')
local categories = require('entries')

local BUTTON = { UP = 0, DOWN = 1, LEFT = 2, RIGHT = 3, START = 4, LB = 8, RB = 9, A = 12, B = 13 }
local ROOT = AshitaCore:GetInstallPath():gsub('[\\/]+$', '') .. '/addons/'

local state = { open = false, category = 1, entry = 1, confirm = nil, held = nil }
local ours = {} -- buttons whose press was taken from the game: their release is too
local others = { xiui_menu_open = 0, ffxi_journal_open = 0 } -- until when each says a window is open
local triggers = false -- L2 or R2 is held
local telling, told_at, present_at = false, 0, -10

local function say(words)
    print('[Main Menu] ' .. words)
end

local function raise(name, data)
    telling = true
    pcall(function() AshitaCore:GetPluginManager():RaiseEvent(name, data, 1) end)
    telling = false
end

local function tell(open)
    told_at = os.clock()
    raise('xiui_menu_open', open and '1' or '0')
    raise('ffxi_journal_open', open and '1' or '0') -- XIUI goes under this window
end

-- True in a cutscene or a talk with an NPC, and while the game hides its own interface.
local flag, hud = nil, nil

local function look()
    if flag == nil then
        flag = ashita.memory.find('FFXiMain.dll', 0,
            'A0????????84C0741AA1????????85C0741166A1????????663B05????????0F94C0C3', 0, 0) or 0
        hud = ashita.memory.find('FFXiMain.dll', 0, '8B4424046A016A0050B9????????E8????????F6D81BC040C3', 0, 0) or 0
    end
    if flag ~= 0 then
        local ptr = ashita.memory.read_uint32(flag + 1)
        if ptr ~= 0 and ashita.memory.read_uint8(ptr) == 1 then return true end
    end
    if hud ~= 0 then
        local ptr = ashita.memory.read_uint32(hud + 10)
        if ptr ~= 0 and ashita.memory.read_uint8(ptr + 0xB4) == 1 then return true end
    end
    return false
end

local function cutscene()
    local ok, found = pcall(look)

    return ok and found == true
end

local function exists(file)
    local f = io.open(ROOT .. file, 'rb')

    if f == nil then return false end
    f:close()
    return true
end

-- 'ready', 'off' (installed, not loaded) or 'missing'.
local function status(entry)
    if entry.addon == nil then return 'ready' end
    if not exists(entry.file) then return 'missing' end

    local ok, loaded = pcall(function() return AddonManager:IsLoaded(entry.addon) end)

    return ok and loaded == true and 'ready' or 'off'
end

-- What is installed is looked at when the menu opens, and each second while it is open.
local looked_at = 0

local function refresh()
    looked_at = os.clock()
    for _, category in ipairs(categories) do
        for _, entry in ipairs(category.entries) do entry.status = status(entry) end
    end
end

local function open()
    state.open, state.confirm, state.held = true, nil, nil
    state.category, state.entry = 1, 1
    refresh()
    tell(true)
end

local function close()
    if not state.open then return end
    state.open, state.confirm, state.held = false, nil, nil
    tell(false)
end

-- What the list shows: the entries of the category, or the question before leaving the game.
function state.list()
    if state.confirm then
        return {
            { label = 'Cancel', about = 'Stay in the game.', status = 'ready', cancel = true },
            { label = state.confirm.confirm, about = state.confirm.about, status = 'ready', command = state.confirm.command },
        }
    end
    return categories[state.category].entries
end

local function move(step)
    local count = #state.list()

    state.entry = (state.entry - 1 + step) % count + 1
end

local function turn(step)
    state.confirm = nil
    state.category = (state.category - 1 + step) % #categories + 1
    state.entry = 1
end

local function back()
    if state.confirm then
        -- Back on the entry that asked.
        for i, entry in ipairs(categories[state.category].entries) do
            if entry == state.confirm then state.entry = i end
        end
        state.confirm = nil
        return
    end
    close()
end

local function run()
    local entry = state.list()[state.entry]

    if entry.cancel then return back() end
    if entry.status ~= 'ready' then return end
    if entry.confirm then
        state.confirm, state.entry = entry, 1
        return
    end
    close() -- first, so that the window that opens does not see this one as open
    AshitaCore:GetChatManager():QueueCommand(1, entry.command)
end

local ACTIONS = {
    [BUTTON.UP] = function() move(-1) end,
    [BUTTON.DOWN] = function() move(1) end,
    [BUTTON.LEFT] = function() turn(-1) end,
    [BUTTON.RIGHT] = function() turn(1) end,
    [BUTTON.LB] = function() turn(-1) end,
    [BUTTON.RB] = function() turn(1) end,
    [BUTTON.A] = run,
    [BUTTON.B] = back,
}

ashita.events.register('xinput_button', 'mainmenu_button', function(e)
    if e.state == 0 then
        if state.held and state.held.button == e.button then state.held = nil end
        if ours[e.button] then
            ours[e.button] = nil
            e.blocked = true
        end
        return
    end

    if not state.open then
        -- Blocked: the Journal or another window used it to close itself.
        if e.button ~= BUTTON.START or e.blocked then return end
        if cutscene() then return end

        local now = os.clock()

        -- A window that closes itself with this Start still counts as open here: the game does not get it either.
        if now >= others.xiui_menu_open and now >= others.ffxi_journal_open then open() end
    elseif e.button ~= BUTTON.START and (e.blocked or triggers) then
        return
    elseif e.button == BUTTON.START then
        close()
    elseif ACTIONS[e.button] then
        ACTIONS[e.button]()
        if state.open and e.button <= BUTTON.RIGHT then
            state.held = { button = e.button, at = os.clock() + 0.35 }
        end
    end

    ours[e.button] = true
    e.blocked = true
end)

ashita.events.register('xinput_state', 'mainmenu_triggers', function(e)
    if e.state == nil then return end

    local pad = ffi.cast('uint8_t*', e.state)

    triggers = pad[6] > 30 or pad[7] > 30
end)

-- Leaving the zone (0x0B) or coming into one (0x0A): the menu does not stay over it.
ashita.events.register('packet_in', 'mainmenu_zone', function(e)
    if e.id == 0x0A or e.id == 0x0B then close() end
end)

ashita.events.register('plugin_event', 'mainmenu_others', function(e)
    if telling or others[e.name] == nil then return end

    local data = tostring(e.data)

    if data == '1s' then return end
    if data:sub(1, 1) == '1' then
        others[e.name] = os.clock() + 1.1
        close() -- one window at a time: the one that opened last stays
    else
        -- A window that is still open says '1' again before this runs out.
        others[e.name] = math.min(others[e.name], os.clock() + 0.45)
    end
end)

ashita.events.register('command', 'mainmenu_command', function(e)
    local args = e.command:args()

    if #args == 0 or args[1]:lower() ~= '/mainmenu' then return end
    e.blocked = true
    if state.open then close() else open() end
end)

ashita.events.register('load', 'mainmenu_load', function()
    local ok, why = pcall(window.Load)

    if not ok then say('The fonts could not be loaded: ' .. tostring(why)) end
end)

local broken = false

ashita.events.register('d3d_present', 'mainmenu_present', function()
    local now = os.clock()

    -- Only while it can be drawn: without it the Journal takes Start back after a moment.
    if not broken and now - present_at > 1 then
        present_at = now
        raise('mainmenu_present', '1')
    end

    if not state.open then return end
    if cutscene() then return close() end
    if now - told_at > 0.4 then tell(true) end
    if now - looked_at > 1 then refresh() end

    if state.held and now >= state.held.at then
        state.held.at = now + 0.09
        ACTIONS[state.held.button]()
    end

    local ok, why = pcall(window.Draw, state, categories, {
        pick_category = function(i) turn(i - state.category) end,
        pick_entry = function(i, click) state.entry = i; if click then run() end end,
    })

    if not ok then
        broken = true
        close()
        say('Stopped by an error: ' .. tostring(why))
    end
end)

ashita.events.register('unload', 'mainmenu_unload', close)
