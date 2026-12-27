-- In Omarchy's menus, Ctrl+N and Ctrl+P move down and up like the arrow keys, and
-- Ctrl+L picks an item or opens its submenu like Enter, and Ctrl+H goes back like
-- the left arrow. They are on only while one of these layers is open, so terminals,
-- Neovim and browsers keep these keys.

local send = require("hypr.mac-app-keys").send

local menus = {
  ["omarchy-menu"] = true, -- main menu, app launcher and every submenu
  ["omarchy-clipboard"] = true,
  ["omarchy-emojis"] = true,
  ["omarchy-keyboard-panel"] = true, -- panels of the top bar
}

local binds = {
  hl.bind("CTRL + N", send("", "Down", true), { repeating = true }),
  hl.bind("CTRL + P", send("", "Up", true), { repeating = true }),
  hl.bind("CTRL + L", send("", "Return", true)),
  hl.bind("CTRL + H", send("", "Left", true)),
}

local open = 0
local function update(change)
  open = math.max(0, open + change)
  for _, bind in ipairs(binds) do
    bind:set_enabled(open > 0)
  end
end
update(0)

hl.on("layer.opened", function(layer)
  if menus[layer.namespace] then
    update(1)
  end
end)
hl.on("layer.closed", function(layer)
  if menus[layer.namespace] then
    update(-1)
  end
end)
