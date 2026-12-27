-- Ctrl+N and Ctrl+P move down and up like the arrow keys, Ctrl+H goes back and
-- Ctrl+L goes in, in two places:
--   Omarchy's menus: Ctrl+L is Enter, so it picks an item or opens its submenu
--   Folio (files):   Ctrl+L is the right arrow, so it enters a folder. Its own
--                    Ctrl+N, P and L stay on Cmd+N, P and L (mac-app-keys.lua)
-- They are off everywhere else, so terminals, Neovim and browsers keep these keys.

local send = require("hypr.mac-app-keys").send

local menus = {
  ["omarchy-menu"] = true, -- main menu, app launcher and every submenu
  ["omarchy-clipboard"] = true,
  ["omarchy-emojis"] = true,
  ["omarchy-keyboard-panel"] = true, -- panels of the top bar
}
local file_managers = { folio = true, ["folio-chooser"] = true }

local open = 0 -- menus on screen; they have the keyboard, whatever window is behind
local pick, enter = send("", "Return", true), send("", "Right", true)

local binds = {
  hl.bind("CTRL + N", send("", "Down", true), { repeating = true }),
  hl.bind("CTRL + P", send("", "Up", true), { repeating = true }),
  hl.bind("CTRL + H", send("", "Left", true)),
  hl.bind("CTRL + L", function()
    if open > 0 then
      pick()
    else
      enter()
    end
  end),
}

local function update(window)
  local on = open > 0 or (window ~= nil and file_managers[window.class] == true)
  for _, bind in ipairs(binds) do
    bind:set_enabled(on)
  end
end
update(hl.get_active_window())

hl.on("window.active", update)
hl.on("config.reloaded", function()
  update(hl.get_active_window())
end)
hl.on("layer.opened", function(layer)
  if menus[layer.namespace] then
    open = open + 1
    update(hl.get_active_window())
  end
end)
hl.on("layer.closed", function(layer)
  if menus[layer.namespace] then
    open = math.max(0, open - 1)
    update(hl.get_active_window())
  end
end)
