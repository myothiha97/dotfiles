-- Ctrl+N, P, H and L next to the arrow keys, only in Omarchy's menu and in Folio
-- (files): down, up, back and in. In the menu Ctrl+L is Enter, so it picks an item
-- or opens its submenu. In Folio it is the right arrow, so it enters a folder;
-- Folio's own Ctrl+N, P and L stay on Cmd+N, P and L (mac-app-keys.lua).

local send = require("hypr.mac-app-keys").send

local MENU = "omarchy-menu" -- main menu, app launcher and every submenu

local function in_folio(window)
  return window ~= nil and window.class == "folio"
end

-- A menu that is fading out has let go of the keyboard already.
local function in_menu()
  for _, layer in ipairs(hl.get_layers()) do
    if layer.namespace == MENU and layer.mapped and layer.keyboard_interactivity ~= 0 then
      return true
    end
  end
  return false
end

-- Checked again at every press: if something else has the keyboard after all, like
-- a terminal, it gets the key it was meant to get.
local function navigate(key, menu_key, folio_key)
  local original, menu, folio = send("CTRL", key, true), send("", menu_key, true), send("", folio_key, true)
  return function()
    if in_menu() then
      menu()
    elseif in_folio(hl.get_active_window()) then
      folio()
    else
      original()
    end
  end
end

local binds = {
  hl.bind("CTRL + N", navigate("N", "Down", "Down"), { repeating = true, description = "Menu and Folio: down" }),
  hl.bind("CTRL + P", navigate("P", "Up", "Up"), { repeating = true, description = "Menu and Folio: up" }),
  hl.bind("CTRL + H", navigate("H", "Left", "Left"), { description = "Menu and Folio: back" }),
  hl.bind("CTRL + L", navigate("L", "Return", "Right"), { description = "Menu and Folio: open" }),
}

local function enable(on)
  for _, bind in ipairs(binds) do
    bind:set_enabled(on)
  end
end
local function follow(window)
  enable(in_folio(window) or in_menu())
end
follow(hl.get_active_window())

hl.on("window.active", follow)
hl.on("config.reloaded", function()
  follow(hl.get_active_window())
end)
hl.on("layer.opened", function(layer)
  if layer.namespace == MENU then
    enable(true)
  end
end)
hl.on("layer.closed", function(layer)
  if layer.namespace == MENU then
    -- Once the closed menu is off Hyprland's list.
    hl.timer(function() follow(hl.get_active_window()) end, { timeout = 50, type = "oneshot" })
  end
end)
