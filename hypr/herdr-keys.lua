-- The Mac's Herdr keys (~/.dotfiles/herdr/keys.json). Linux has the terminal
-- version, which cannot see Cmd, so while Herdr has focus each key is sent as the
-- Ctrl+Alt+Shift key that ~/.config/herdr/config.toml gives to the same action.
--
-- Not here: Cmd+F is full screen and Cmd+3, 4 and 5 take screenshots everywhere.
-- "Switch layout" (Cmd+Shift+L) does not exist in the terminal version.

local registry = require("hypr.bind-registry")
local apps = require("hypr.mac-app-keys")

local CLASS = "org.omarchy.herdr"
local CHORD = "CTRL ALT SHIFT"
local keys = {}

local function key(combo, description, action)
  if type(action) == "string" then
    action = apps.send(CHORD, action)
  end
  o.bind_expressions[action] = ("herdr_key(%q)"):format(combo)
  local entry = { combo = combo, action = action, bind = hl.bind(combo, action, { description = "Herdr: " .. description }) }
  table.insert(keys, entry)
end

-- Tabs, spaces and agents
key("SUPER + T", "new tab", "T")
key("SUPER + W", "close tab", "W")
key("CTRL + TAB", "next tab", "K")
key("CTRL + SHIFT + TAB", "previous tab", "G")
key("SUPER + SHIFT + code:35", "next tab", "K")
key("SUPER + SHIFT + code:34", "previous tab", "G")
key("SUPER + N", "new space", "N")
key("SUPER + ALT + code:35", "next space", "I")
key("SUPER + ALT + code:34", "previous space", "U")
key("SUPER + code:35", "next agent", "O")
key("SUPER + code:34", "previous agent", "Y")
for n = 1, 9 do
  if n < 3 or n > 5 then
    key("SUPER + code:" .. (n + 9), "tab " .. n, "code:" .. (n + 9))
  end
end

-- Panes
key("SUPER + D", "split right", "D")
key("SUPER + SHIFT + D", "split down", "E")
key("SUPER + SHIFT + W", "close pane", "C")
key("SUPER + SHIFT + RETURN", "zoom pane", "Z")
for arrow, to in pairs({ LEFT = "H", DOWN = "S", UP = "X", RIGHT = "L" }) do
  key("SUPER + ALT + " .. arrow, "pane " .. arrow:lower(), to)
  key("SUPER + ALT + SHIFT + " .. arrow, "swap pane " .. arrow:lower(), function()
    hl.exec_cmd("herdr pane swap --direction " .. arrow:lower())
  end)
end

-- Window and text
key("SUPER + P", "go to", "P")
key("SUPER + SHIFT + P", "go to", "P")
key("SUPER + comma", "settings", "M")
key("SUPER + code:61", "all shortcuts", "Q")
key("SUPER + B", "sidebar", "B")
key("SUPER + code:21", "larger text", apps.send("CTRL", "equal"))
key("SUPER + code:20", "smaller text", apps.send("CTRL", "minus"))
key("SUPER + code:19", "normal text size", apps.send("CTRL", "0"))
key("SUPER + LEFT", "start of line", apps.send("CTRL", "A"))
key("SUPER + RIGHT", "end of line", apps.send("CTRL", "E"))
key("SUPER + BACKSPACE", "delete to start of line", apps.send("CTRL", "U"))

local own, taken = {}, {}
local function id(bind)
  local name = bind.key
  return bind.modmask .. "/" .. ((name and name ~= "") and name:lower() or "code:" .. bind.keycode)
end
for _, entry in ipairs(keys) do
  own[entry.bind] = true
  taken[id(entry.bind)] = true
end
taken["64/slash"] = true

local function follow_focus(window)
  local herdr = window ~= nil and window.class == CLASS
  for _, entry in ipairs(keys) do
    entry.bind:set_enabled(herdr)
  end
  if herdr then
    registry.pause(function(bind) return not own[bind] and taken[id(bind)] end)
  end
end
hl.on("window.active", follow_focus)
hl.on("config.reloaded", function()
  follow_focus(hl.get_active_window())
end)

-- Runs a key by name, for the keybindings menu.
function herdr_key(combo)
  return function()
    for _, entry in ipairs(keys) do
      if entry.combo == combo then
        entry.action()
      end
    end
  end
end
