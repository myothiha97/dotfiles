-- Mac shortcuts inside apps: Cmd+T, Cmd+S, Cmd+Z and so on. Linux apps expect
-- Ctrl, so while an ordinary app has focus the Cmd key is sent to it as Ctrl.
-- Terminals, Neovide, mpv and VS Code have their own Cmd keys and get none of this.
-- Omarchy's own action on a key still runs when no ordinary app has focus.
--
-- Not here on purpose: Cmd+F is full screen and Cmd+W closes (mac-keys.lua),
-- Cmd+C/V/X/A come from Omarchy, and Cmd+1-0, Cmd+Return and Cmd+Space
-- stay with the desktop.

local M = {}

local own_keys = { neovide = true, mpv = true, ["com.microsoft.VSCode"] = true } -- the last one: code-keys.lua

-- Zen is built on Firefox and has the same keys.
local function is_firefox(window)
  local class = window and window.class:lower() or ""
  return class == "firefox" or class == "zen"
end

function M.is_browser(window)
  local class = window and window.class:lower() or ""
  return is_firefox(window) or class:match("^google%-chrome") ~= nil or class:match("^chrom") ~= nil
end

local function is_chrome(window)
  return M.is_browser(window) and not is_firefox(window)
end

local function is_obsidian(window)
  return window.class:lower() == "md.obsidian.obsidian"
end

-- Ordinary means: not a terminal (Omarchy's tag) and not in the list above.
local function is_ordinary(window)
  if not window or own_keys[window.class] then
    return false
  end
  for _, tag in ipairs(window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return false
    end
  end
  return true
end

-- Press and release a key in the focused app. Separate events, as in Omarchy's
-- clipboard keys, so the key never stays stuck. Held keys repeat faster than the
-- pause, so those are released at once.
function M.send(mods, key, at_once)
  local function state(value)
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = value }))
  end
  return function()
    state("down")
    if at_once then
      state("up")
    else
      hl.timer(function() state("up") end, { timeout = 50, type = "oneshot" })
    end
  end
end

local keys = {}

-- to      what the app receives: { mods, key }, or a function that picks it
-- only    limits the key to some apps
-- omarchy Omarchy's action for the same key: { description, dispatcher }
-- ghostty the key also means something in Ghostty and Neovide
-- mpv     the key also means something in mpv
local function app_key(combo, description, to, options)
  options = options or {}
  hl.unbind(combo)
  local action = type(to) == "function" and to or M.send(to[1], to[2], options.repeating)
  o.bind_expressions[action] = ("mac_app_key(%q)"):format(combo)
  local entry = { combo = combo, action = action, only = options.only, ghostty = options.ghostty, mpv = options.mpv }
  entry.app = hl.bind(combo, action, { description = description, repeating = options.repeating })
  if options.omarchy then
    entry.omarchy = hl.bind(combo, options.omarchy[2], { description = options.omarchy[1] })
  end
  table.insert(keys, entry)
end

local exec = hl.dsp.exec_cmd
local scratchpad = hl.dsp.workspace.toggle_special("scratchpad")

-- Tabs and windows
app_key("SUPER + T", "App: new tab", { "CTRL", "T" }, { ghostty = true, omarchy = { "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }) } })
app_key("SUPER + SHIFT + T", "App: reopen closed tab", { "CTRL SHIFT", "T" }, { only = M.is_browser, omarchy = { "Activity", exec("omarchy-launch-tui btop") } })
app_key("SUPER + N", "App: new", { "CTRL", "N" })
app_key("SUPER + SHIFT + N", "App: private window", function()
  M.send("CTRL SHIFT", is_firefox(hl.get_active_window()) and "P" or "N")()
end, { only = M.is_browser, omarchy = { "Editor", exec("omarchy-launch-editor") } })
app_key("SUPER + SHIFT + code:34", "App: previous tab", { "CTRL", "Page_Up" })
app_key("SUPER + SHIFT + code:35", "App: next tab", { "CTRL", "Page_Down" })

-- Obsidian goes back and forward with Ctrl+Alt, everything else with Alt.
local function history(key)
  return function()
    M.send(is_obsidian(hl.get_active_window()) and "CTRL ALT" or "ALT", key)()
  end
end
app_key("SUPER + code:34", "App: back", history("Left"))
app_key("SUPER + code:35", "App: forward", history("Right"))

-- Edit and find
app_key("SUPER + Z", "App: undo", { "CTRL", "Z" }, { repeating = true })
app_key("SUPER + SHIFT + Z", "App: redo", { "CTRL SHIFT", "Z" }, { repeating = true })
app_key("SUPER + SHIFT + V", "App: paste as plain text", { "CTRL SHIFT", "V" })
app_key("SUPER + G", "App: find next", { "CTRL", "G" }, { omarchy = { "Toggle window grouping", hl.dsp.group.toggle() } })
app_key("SUPER + SHIFT + F", "Obsidian: search all notes", { "CTRL SHIFT", "F" }, { only = is_obsidian, omarchy = { "File manager", exec("omarchy-launch-files") } })
app_key("SUPER + H", "Obsidian: left sidebar. Chrome: previous tab", function()
  M.send("CTRL", is_chrome(hl.get_active_window()) and "Page_Up" or "H")()
end, { only = function(window) return is_obsidian(window) or is_chrome(window) end })
app_key("SUPER + SHIFT + H", "Obsidian: focus mode", { "CTRL SHIFT", "H" }, { only = is_obsidian })
app_key("SUPER + SHIFT + D", "Obsidian: delete note", { "CTRL SHIFT", "D" }, { only = is_obsidian })
app_key("SUPER + ALT + N", "Obsidian: new folder", { "CTRL ALT", "N" }, { only = is_obsidian })
app_key("SUPER + B", "App: bold", { "CTRL", "B" })
app_key("SUPER + I", "App: italic", { "CTRL", "I" }, { ghostty = true, omarchy = { "Switch input language", exec("omarchy-input-method cycle") } })
app_key("SUPER + U", "App: underline", { "CTRL", "U" })

-- File, page and app
app_key("SUPER + S", "App: save", { "CTRL", "S" }, { mpv = true, omarchy = { "Toggle scratchpad", scratchpad } })
app_key("SUPER + O", "App: open", { "CTRL", "O" }, { omarchy = { "Pop window out (float & pin)", exec("omarchy-hyprland-window-pop") } })
app_key("SUPER + P", "App: print, or command palette", { "CTRL", "P" })
app_key("SUPER + R", "App: reload", { "CTRL", "R" })
app_key("SUPER + SHIFT + R", "App: reload without cache", { "CTRL SHIFT", "R" })
-- In Chrome Cmd+H and Cmd+L go through the tabs, so the address bar is also on
-- Cmd+Shift+L, in every browser.
app_key("SUPER + SHIFT + L", "Browser: address bar", { "CTRL", "L" }, { only = M.is_browser })
app_key("SUPER + L", "App: address bar. Chrome: next tab", function()
  M.send("CTRL", is_chrome(hl.get_active_window()) and "Page_Down" or "L")()
end)
app_key("SUPER + K", "App: link, or quick switcher", { "CTRL", "K" })
app_key("SUPER + J", "App: Ctrl+J", { "CTRL", "J" })
app_key("SUPER + D", "App: bookmark", { "CTRL", "D" })
app_key("SUPER + E", "App: Ctrl+E", { "CTRL", "E" })
app_key("SUPER + comma", "App: settings", { "CTRL", "comma" }, { omarchy = { "Dismiss, invoke, or focus last notification", hl.dsp.global("omarchy:ipc.notifications.act") } })
app_key("SUPER + code:21", "App: zoom in", { "CTRL", "equal" }, { ghostty = true, omarchy = { "Shrink window left", hl.dsp.window.resize({ x = 100, y = 0, relative = true }) } })
app_key("SUPER + code:20", "App: zoom out", { "CTRL", "minus" }, { ghostty = true, omarchy = { "Expand window left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }) } })

-- Developer tools
app_key("SUPER + ALT + I", "App: developer tools", { "CTRL SHIFT", "I" })
app_key("SUPER + ALT + J", "Browser: console", { "CTRL SHIFT", "J" }, { only = M.is_browser })

-- Cmd+arrows go to the start or end of the line or the text, with Shift they
-- select up to there. Windows: Alt+H/J/K/L moves, Alt+Shift+H/J/K/L swaps.
for _, arrow in ipairs({
  { "LEFT", "l", "", "Home", "start of line", "Focus on left window", "Swap window to the left" },
  { "RIGHT", "r", "", "End", "end of line", "Focus on right window", "Swap window to the right" },
  { "UP", "u", "CTRL", "Home", "start of text", "Focus on above window", "Swap window up" },
  { "DOWN", "d", "CTRL", "End", "end of text", "Focus on below window", "Swap window down" },
}) do
  local key, direction, mods, to, place, focus, swap = table.unpack(arrow)
  app_key("SUPER + " .. key, "App: " .. place, { mods, to }, { ghostty = true, mpv = true, omarchy = { focus, hl.dsp.focus({ direction = direction }) } })
  app_key("SUPER + SHIFT + " .. key, "App: select to " .. place, { mods == "" and "SHIFT" or mods .. " SHIFT", to }, { omarchy = { swap, hl.dsp.window.swap({ direction = direction }) } })
end

-- Option+Left and Option+Right move by word, with Shift they select. Outside
-- ordinary apps they control windows, like Alt+H and Alt+L (mac-keys.lua).
for _, arrow in ipairs({ { "LEFT", "Left", "l" }, { "RIGHT", "Right", "r" } }) do
  local key, to, direction = table.unpack(arrow)
  local side = to:lower()
  app_key("ALT + " .. key, "App: word " .. side, { "CTRL", to }, { repeating = true, mpv = true, omarchy = { "Focus on " .. side .. " window (secondary)", hl.dsp.focus({ direction = direction }) } })
  app_key("ALT + SHIFT + " .. key, "App: select word " .. side, { "CTRL SHIFT", to }, { repeating = true, mpv = true, omarchy = { "Swap window " .. side .. " (secondary)", hl.dsp.window.swap({ direction = direction }) } })
end

-- Option deletes by word.
app_key("ALT + BACKSPACE", "App: delete word", { "CTRL", "BackSpace" }, { repeating = true })

-- Cmd+Backspace deletes to the start of the line: select it, then delete. Not in
-- Folio, where Backspace acts on files.
local select_line, delete = M.send("SHIFT", "Home", true), M.send("", "BackSpace", true)
local transparency = "omarchy-hyprland-window-transparency-toggle"
app_key("SUPER + BACKSPACE", "App: delete to start of line", function()
  select_line()
  delete()
end, { only = function(window) return window.class ~= "folio" end, ghostty = true, omarchy = { "Toggle transparency on a window", exec(transparency) } })
o.bind("SUPER + CTRL + ALT + BACKSPACE", "Toggle transparency on a window", transparency)

-- A second key for Omarchy actions that an app can now cover. Floating is also
-- on Cmd+Ctrl+T and resizing on Cmd+Ctrl+= and Cmd+Ctrl+-.
o.bind("SUPER + SHIFT + ALT + S", "Toggle scratchpad", scratchpad)
o.bind("SUPER + SHIFT + ALT + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop")
o.bind("SUPER + SHIFT + ALT + T", "Activity", { tui = "btop" })
o.bind("SUPER + CTRL + ALT + G", "Toggle window grouping", hl.dsp.group.toggle())

local function follow_focus(window)
  local ordinary = is_ordinary(window)
  local ghostty = window ~= nil and (window.class == "com.mitchellh.ghostty" or window.class == "neovide")
  local mpv = window ~= nil and window.class == "mpv"
  for _, entry in ipairs(keys) do
    local app = ordinary and (not entry.only or entry.only(window))
    entry.app:set_enabled(app)
    if entry.omarchy then
      entry.omarchy:set_enabled(not app and not (entry.ghostty and ghostty) and not (entry.mpv and mpv))
    end
  end
end
hl.on("window.active", follow_focus)
hl.on("config.reloaded", function()
  follow_focus(hl.get_active_window())
end)

-- Runs a key by name, for the keybindings menu.
function mac_app_key(combo)
  return function()
    for _, entry in ipairs(keys) do
      if entry.combo == combo then
        entry.action()
      end
    end
  end
end

-- For checks: hyprctl eval 'mac_app_keys_state("/path/to/file")'
function mac_app_keys_state(path)
  local file = assert(io.open(path, "w"))
  for _, entry in ipairs(keys) do
    file:write(entry.combo, "\t", tostring(entry.app.enabled), "\t", entry.omarchy and tostring(entry.omarchy.enabled) or "-", "\n")
  end
  file:close()
end

return M
