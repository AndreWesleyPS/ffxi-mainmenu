-- How the menu looks: the title, the line that explains the chosen entry, the band of categories and the list
-- of the chosen one under it, in the colors of the menus of FFXI. Drawn for a screen 1080 tall and scaled.

local imgui = require('imgui')
local ffxi = require('ffxistyle')
local buttons = require('buttons')

local M = {}

local C = ffxi.C
local title_font, text_font = nil, nil
local mouse_x, mouse_y = nil, nil

function M.Load()
    title_font = imgui.AddFontFromFileTTF(addon.path .. 'assets/fonts/CarroisGothicSC-Regular.ttf', 30)
    text_font = imgui.AddFontFromFileTTF(addon.path .. 'assets/fonts/FiraSans-Regular.ttf', 30)
end

local function u32(color, alpha)
    return imgui.GetColorU32({ color[1], color[2], color[3], (color[4] or 1) * (alpha or 1) })
end

local function font(one, size, run)
    if one then imgui.PushFont(one, size) end

    local ok, why = pcall(run)

    if one then imgui.PopFont() end
    if not ok then error(why, 0) end
end

local function width(words)
    local w = imgui.CalcTextSize(words)

    return type(w) == 'number' and w or 0
end

local function text(draw, x, y, words, color)
    draw:AddText({ x + 2, y + 2 }, u32(C.shade), words)
    draw:AddText({ x, y }, u32(color or C.white), words)
end

local function centered(draw, x, y, w, words, color)
    text(draw, math.floor(x + (w - width(words)) / 2), y, words, color)
end

-- A panel of the menus: dark violet with fine stripes and two thin lines.
local function panel(draw, x, y, w, h, u)
    draw:AddRectFilled({ x, y }, { x + w, y + h }, u32(C.panel), 6 * u)
    for row = 4 * u, h - 4 * u, 6 * u do
        draw:AddLine({ x + 3 * u, y + row }, { x + w - 3 * u, y + row }, u32(C.stripe, 0.8), 2 * u)
    end
    draw:AddRect({ x, y }, { x + w, y + h }, u32(C.line), 6 * u, 0, 1.5 * u)
    draw:AddRect({ x + 4 * u, y + 4 * u }, { x + w - 4 * u, y + h - 4 * u }, u32(C.line_inner), 4 * u, 0, u)
end

local function missing_words(entry)
    if entry.status == 'missing' then
        return 'Not installed. Install ' .. entry.title .. (entry.link and ': ' .. entry.link or '') .. '.'
    end
    return 'Installed, but not loaded. Type /addon load ' .. entry.addon
end

local function paint(draw, state, categories, pick, sw, sh)
    local u = sh / 1080
    local mx, my = imgui.GetMousePos()
    -- The mouse only takes the cursor when it moves, so a still one does not fight the controller.
    local moved = mouse_x ~= nil and (math.abs(mx - mouse_x) > 2 or math.abs(my - mouse_y) > 2)
    local clicked = imgui.IsMouseClicked(0)

    mouse_x, mouse_y = mx, my

    local function over(x, y, w, h)
        return mx >= x and mx < x + w and my >= y and my < y + h
    end

    draw:AddRectFilled({ 0, 0 }, { sw, sh }, u32({ 0.02, 0.01, 0.06, 0.45 }))

    local list = state.list()
    local chosen = list[state.entry]
    local pill_w, pill_h, gap = 260 * u, 54 * u, 34 * u
    local total = #categories * pill_w + (#categories - 1) * gap
    local left = math.floor((sw - total) / 2)
    local band_y, band_h = math.floor(sh * 0.36), 90 * u

    font(title_font, 44 * u, function()
        local y = sh * 0.2

        centered(draw, 0, y, sw, 'Main Menu', C.gold)
        draw:AddLine({ sw / 2 - 180 * u, y + 52 * u }, { sw / 2 + 180 * u, y + 52 * u }, u32(C.gold, 0.7), 2 * u)
    end)

    font(text_font, 24 * u, function()
        local ready = chosen.status == 'ready'
        local words = ready and chosen.about or missing_words(chosen)
        local w = math.max(760 * u, width(words) + 60 * u)

        panel(draw, (sw - w) / 2, sh * 0.275, w, 52 * u, u)
        centered(draw, 0, sh * 0.275 + 13 * u, sw, words, ready and C.white or C.pink)
    end)

    draw:AddRectFilled({ 0, band_y }, { sw, band_y + band_h }, u32(C.stripe_dark, 0.85))
    draw:AddLine({ 0, band_y }, { sw, band_y }, u32(C.line, 0.8), 1.5 * u)
    draw:AddLine({ 0, band_y + band_h }, { sw, band_y + band_h }, u32(C.line, 0.8), 1.5 * u)

    font(title_font, 30 * u, function()
        for i, category in ipairs(categories) do
            local x = left + (i - 1) * (pill_w + gap)
            local y = band_y + (band_h - pill_h) / 2
            local on = i == state.category

            draw:AddRectFilled({ x, y }, { x + pill_w, y + pill_h }, u32(on and C.button_on or C.button), pill_h / 2)
            draw:AddRect({ x, y }, { x + pill_w, y + pill_h }, u32(on and C.cursor or C.line), pill_h / 2, 0,
                (on and 3 or 1.5) * u)
            centered(draw, x, y + 11 * u, pill_w, category.name, on and C.gold or C.white)
            if clicked and over(x, y, pill_w, pill_h) and not on then pick.pick_category(i) end
        end

        local row = 52 * u
        local w, h = 340 * u, #list * row + 24 * u
        local x = math.floor(left + (state.category - 1) * (pill_w + gap) + (pill_w - w) / 2)
        local y = band_y + band_h + 14 * u

        panel(draw, x, y, w, h, u)
        for i, entry in ipairs(list) do
            local top = y + 12 * u + (i - 1) * row
            local on = i == state.entry
            local color = entry.status ~= 'ready' and { C.dim[1], C.dim[2], C.dim[3], 0.45 }
                or on and C.pink or C.white

            if on then
                draw:AddRectFilled({ x + 10 * u, top }, { x + w - 10 * u, top + row }, u32(C.button_hover, 0.85), 4 * u)
                local ax, ay = x + 22 * u + math.sin(os.clock() * 6) * 2 * u, top + row / 2
                draw:AddTriangleFilled({ ax, ay - 9 * u }, { ax + 15 * u, ay }, { ax, ay + 9 * u }, u32(C.cursor))
            end
            text(draw, x + 50 * u, top + 11 * u, entry.label, color)
            if over(x, top, w, row) and (moved or clicked) then pick.pick_entry(i, clicked) end
        end
    end)

    font(text_font, 22 * u, function()
        local hints = { { 'dpad', 'Move' }, { 'cross', 'Select' }, { 'circle', state.confirm and 'Back' or 'Close' } }
        local y = sh * 0.8
        local w = buttons.Row(nil, 0, 0, hints) + 48 * u

        panel(draw, (sw - w) / 2, y - 12 * u, w, 48 * u, u)
        buttons.Center(draw, 0, y, sw, hints)
    end)
end

function M.Draw(state, categories, pick)
    local size = imgui.GetIO().DisplaySize
    local sw, sh = size.x or size[1], size.y or size[2]
    local flags = bit.bor(
        ImGuiWindowFlags_NoDecoration or 0, ImGuiWindowFlags_NoMove or 0, ImGuiWindowFlags_NoSavedSettings or 0,
        ImGuiWindowFlags_NoBackground or 0, ImGuiWindowFlags_NoNav or 0, ImGuiWindowFlags_NoDocking or 0
    )

    imgui.SetNextWindowPos({ 0, 0 })
    imgui.SetNextWindowSize({ sw, sh })
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 0, 0 })

    local ok, why = true, nil

    if imgui.Begin('Main Menu##mainmenu', { true }, flags) then
        ok, why = pcall(function() paint(imgui.GetWindowDrawList(), state, categories, pick, sw, sh) end)
    end
    imgui.End()
    imgui.PopStyleVar(1)
    if not ok then error(why, 0) end
end

return M
