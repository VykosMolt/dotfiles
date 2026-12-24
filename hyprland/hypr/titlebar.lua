-- Title bars like vaxry's: [app] [title] [float, maximize, close].
-- Drag the title to move, double click maximizes, right click floats.
-- Needs a Hyprland newer than 0.57 (hl.decoration).
local ht = require("hyprtoolkit")

local HEIGHT = 24
local CHAR   = 8.75 -- width of one Departure Mono letter at 10.3125 pt (13.75 px)
local FOCUS, IDLE, BACK = 0xFF743029, 0xFF2B2727, 0xFF1A1818

local function wide(px)
    return ht.dynamic_size(ht.HT_SIZE_ABSOLUTE, ht.HT_SIZE_PERCENT, px, 1)
end

local function box(size)
    return ht.RectangleBuilder.begin():color(ht.color(BACK)):border_color(ht.color(IDLE)):border_thickness(1):size(size):commence()
end

local function text(str)
    local t = ht.TextBuilder.begin():text(str):font_family("Departure Mono"):font_size(ht.font_size(ht.HT_FONT_ABSOLUTE, 10.3125))
        :color(ht.color(0xFFDADADA)):commence()
    t:set_position_mode(ht.HT_POSITION_ABSOLUTE)
    t:set_position_flag(ht.HT_POSITION_FLAG_VCENTER, true)
    return t
end

return function(set_float, close)
    hl.decoration.register("titlebar", {
        edge     = "top",
        size     = HEIGHT,
        priority = 10001, -- inside the window border

        create = function(deco)
            local win = deco.window
            local function maximize()
                hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", window = win }))
            end

            local row  = ht.RowLayoutBuilder.begin():gap(0):size(ht.dynamic_size(ht.HT_SIZE_PERCENT, ht.HT_SIZE_PERCENT, 1, 1)):commence()
            local name = (win.class:match("[^.]+$") or win.class):sub(1, 16)
            local app  = box(wide(#name * CHAR + 16))
            local bar  = box(wide(10))
            app:set_receives_mouse(false)

            local label = text(name)
            label:set_position_flag(ht.HT_POSITION_FLAG_HCENTER, true)
            app:add_child(label)

            local title = text(win.title)
            title:set_absolute_position(ht.vec2(8, 0))
            bar:add_child(title)
            bar:set_grow(true)
            bar:set_receives_mouse(true)
            -- Act on release: if the window moves away on press, the toolkit never sees the release.
            local armed, double = false, false
            bar:set_mouse_button(function(button, pressed)
                if button == ht.MOUSE_BUTTON_RIGHT and not pressed then set_float(win, not win.floating) end
                if button ~= ht.MOUSE_BUTTON_LEFT then return end
                if not pressed then
                    if double then maximize() end
                    double = false
                elseif armed then
                    armed, double = false, true
                else
                    armed = true
                    hl.timer(function() armed = false end, { timeout = 350, type = "oneshot" })
                    deco:drag()
                end
            end)
            row:add_child(app)
            row:add_child(bar)

            local boxes = { app, bar }
            for _, b in ipairs({
                { "■", function() set_float(win, not win.floating) end },
                { "▲", maximize },
                { "×", function() close(win) end },
            }) do
                local cell, glyph = box(wide(HEIGHT)), text(b[1])
                glyph:set_position_flag(ht.HT_POSITION_FLAG_HCENTER, true)
                cell:add_child(glyph)
                cell:set_receives_mouse(true)
                cell:set_mouse_enter(function() cell:rebuild():color(ht.color(FOCUS)):commence() end)
                cell:set_mouse_leave(function() cell:rebuild():color(ht.color(BACK)):commence() end)
                cell:set_mouse_button(function(button, pressed)
                    if not pressed and button == ht.MOUSE_BUTTON_LEFT then b[2]() end
                end)
                row:add_child(cell)
                boxes[#boxes + 1] = cell
            end
            deco.root:add_child(row)

            local function focus(on)
                app:rebuild():color(ht.color(on and FOCUS or BACK)):commence()
                for _, b in ipairs(boxes) do b:rebuild():border_color(ht.color(on and FOCUS or IDLE)):commence() end
            end
            focus(hl.get_active_window() == win)
            deco:on("window.active", function(w) focus(w == win) end)
            deco:on("window.title", function(w)
                if w == win then title:set_text(w.title) end
            end)
            deco:on("decoration.pointer_button", function(w, deconame, _, pressed)
                if pressed and w == win and deconame == deco.name then hl.dispatch(hl.dsp.focus({ window = w })) end
            end)
        end,
    })
    hl.window_rule({ name = "titlebars", match = { csd = false }, decorations = "titlebar" })
end
