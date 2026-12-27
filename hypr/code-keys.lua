-- VS Code tells Cmd and Ctrl apart, as on the Mac: ~/.config/Code/User/keybindings.json
-- names Cmd "meta". So these keys go to it untouched while it has focus.
--
-- The desktop keeps what it also kept on the Mac or has in every app: Cmd+F (full
-- screen), Cmd+Shift+U (fill), Cmd+Shift+C (center), Cmd+Alt+arrows (nudge),
-- Cmd+digits, and Cmd+C, X and V, which Omarchy turns into copy, cut and paste.

local registry = require("hypr.bind-registry")

local CMD, SHIFT, ALT = 64, 1, 8
local arrows = { "left", "right", "up", "down" }
local punctuation = { comma = 59, period = 60, slash = 61, bracketleft = 34, bracketright = 35, backslash = 51, minus = 20, equal = 21 }
local passed = {}
local function pass(mods, names)
  for _, name in ipairs(names) do
    passed[mods .. "/" .. name] = true
    if punctuation[name] then
      passed[mods .. "/code:" .. punctuation[name]] = true
    end
  end
end

pass(CMD, { "a", "b", "d", "g", "i", "j", "k", "l", "n", "o", "p", "s", "t", "u", "w", "z", "comma", "period", "slash", "bracketleft", "bracketright", "backslash", "minus", "equal", "return", "backspace", "delete" })
pass(CMD + SHIFT, { "d", "e", "f", "h", "i", "k", "l", "m", "n", "o", "p", "s", "t", "w", "x", "z", "slash", "bracketleft", "bracketright", "return" })
pass(CMD + ALT, { "f", "s" })
pass(CMD, arrows)
pass(CMD + SHIFT, arrows)

local function follow_focus(window)
  if window and window.class == "com.microsoft.VSCode" then
    registry.pause(function(bind)
      local name = (bind.key and bind.key ~= "") and bind.key:lower() or "code:" .. bind.keycode
      return passed[bind.modmask .. "/" .. name] == true
    end)
  end
end
hl.on("window.active", follow_focus)
hl.on("config.reloaded", function()
  follow_focus(hl.get_active_window())
end)
