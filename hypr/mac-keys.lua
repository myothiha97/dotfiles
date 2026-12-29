-- The Mac window keys, and the Cmd keys that belong to Ghostty and Neovide.

-- Left Option on the Mac: Alt+H/J/K/L moves between windows, with Shift it swaps
-- them. Alt+1-0 goes to a workspace, with Shift it takes the window along.
local directions = { H = { "l", "left" }, J = { "d", "below" }, K = { "u", "above" }, L = { "r", "right" } }
for key, dir in pairs(directions) do
  o.bind("ALT + " .. key, "Focus on " .. dir[2] .. " window", hl.dsp.focus({ direction = dir[1] }))
  o.bind("ALT + SHIFT + " .. key, "Swap window " .. dir[2], hl.dsp.window.swap({ direction = dir[1] }))
end
-- Alt+/ switches between English and Burmese (layouts in input.lua). A bind, not
-- an XKB grp: option: the NuPhy has no Right Alt, and keyd merges both Shifts.
o.bind("ALT + code:61", "Switch between English and Burmese", "hyprctl switchxkblayout all next")
-- The arrows do the same, as a second layer: an app's own keys go first, and mpv
-- has its own Alt+arrows. Left and Right are in mac-app-keys.lua, because in
-- ordinary apps they move by word.
local arrows = { DOWN = directions.J, UP = directions.K }
local arrow_keys = {}
for key, dir in pairs(arrows) do
  table.insert(arrow_keys, hl.bind("ALT + " .. key, hl.dsp.focus({ direction = dir[1] }), { description = "Focus on " .. dir[2] .. " window (secondary)" }))
  table.insert(arrow_keys, hl.bind("ALT + SHIFT + " .. key, hl.dsp.window.swap({ direction = dir[1] }), { description = "Swap window " .. dir[2] .. " (secondary)" }))
end
for n = 1, 10 do
  o.bind("ALT + code:" .. (n + 9), "Switch to workspace " .. n, o.workspaces.focus(n))
  o.bind("ALT + SHIFT + code:" .. (n + 9), "Move window to workspace " .. n, o.workspaces.move_window(n))
end

-- Lock, as on the Mac. Cmd+Ctrl+L still locks outside Ghostty and Neovide.
o.bind("SUPER + CTRL + Q", "Lock system", "omarchy-system-lock")

-- Cmd+H/J/K/L move between tmux and Neovim panes, so Hyprland leaves them alone.
for _, key in ipairs({ "H", "J", "K", "L" }) do
  hl.unbind("SUPER + " .. key)
end

-- These Cmd keys also mean something inside Ghostty and Neovide (see
-- ~/.dotfiles/ghostty/config) and mpv. Their Omarchy action is switched off while one of
-- those has focus, so the app gets the real key press, with key repeat.
local shared = {}
local function share(keys, description, dispatcher)
  hl.unbind(keys)
  table.insert(shared, hl.bind(keys, dispatcher, { description = description }))
end

for n = 1, 10 do
  if n < 3 or n > 5 then -- 3, 4 and 5 take screenshots, below
    share("SUPER + code:" .. (n + 9), "Switch to workspace " .. n, o.workspaces.focus(n))
  end
end
local slash = require("default.hypr.keyboard").key("SLASH")
share("SUPER + " .. slash, "Monitor scaling up", hl.dsp.exec_cmd("omarchy-hyprland-monitor-scaling up"))
-- Shift reverses it. Omarchy has these two the other way round.
o.rebind("SUPER + SHIFT + " .. slash, "Monitor scaling down", "omarchy-hyprland-monitor-scaling down")
o.rebind("SUPER + ALT + " .. slash, "Passwords", { omarchy = "1password" })
share("SUPER + CTRL + L", "Lock system", hl.dsp.exec_cmd("omarchy-system-lock"))

-- Cmd+W closes any window and Cmd+F makes it full screen, or normal again. In a
-- browser Cmd+W closes the tab, and the window with its last tab.
-- Ghostty keeps them only while Neovim is in front, and Neovide always, because
-- there W accepts a word of a Copilot suggestion and F highlights a word.
local apps = require("hypr.mac-app-keys")
local close_tab = apps.send("CTRL", "W")
local function unless_neovim(key, dispatcher)
  return function()
    local window = hl.get_active_window()
    if key == "w" and apps.is_browser(window) then
      close_tab()
      return
    end
    if window and window.class == "com.mitchellh.ghostty" then
      local title = "'" .. (window.title or ""):gsub("'", "'\\''") .. "'"
      hl.exec_cmd("~/.config/hypr/ghostty-key.sh " .. key .. " " .. window.address .. " " .. title)
    else
      hl.dispatch(dispatcher)
    end
  end
end
hl.unbind("SUPER + W")
hl.unbind("SUPER + F")
local neovim_keys = {
  hl.bind("SUPER + W", unless_neovim("w", hl.dsp.window.close()), { description = "Close window" }),
  hl.bind("SUPER + F", unless_neovim("f", hl.dsp.window.fullscreen({ mode = "fullscreen" })), { description = "Full screen" }),
}

-- Cmd+3, 4 and 5 take a screenshot in every app, as on the Mac: the screen, a
-- part of it, or whatever you pick. Right after the tmux prefix in Ghostty they
-- still go to tmux, which switches session with them.
local shots = { [3] = { "fullscreen save", "Screenshot of the screen" }, [4] = { "region", "Screenshot of a part" }, [5] = { "smart", "Screenshot, pick what" } }
function mac_shot(n)
  local take = "omarchy-capture-screenshot " .. shots[n][1]
  return function()
    local window = hl.get_active_window()
    if window and window.class == "com.mitchellh.ghostty" then
      hl.exec_cmd("~/.config/hypr/ghostty-key.sh " .. n .. " " .. window.address .. " '" .. take .. "'")
    else
      hl.exec_cmd(take)
    end
  end
end
for n, shot in pairs(shots) do
  local keys, action = "SUPER + code:" .. (n + 9), mac_shot(n)
  hl.unbind(keys)
  o.bind_expressions[action] = ("mac_shot(%d)"):format(n)
  hl.bind(keys, action, { description = shot[2] })
end

local owners = { ["com.mitchellh.ghostty"] = true, neovide = true, mpv = true, ["org.omarchy.herdr"] = true }
local app_has_keys = false

local function follow_focus(window)
  for _, bind in ipairs(arrow_keys) do
    bind:set_enabled(not (window ~= nil and window.class == "mpv"))
  end
  for _, bind in ipairs(neovim_keys) do
    bind:set_enabled(not (window ~= nil and window.class == "neovide"))
  end
  local app = window ~= nil and owners[window.class] == true
  if app == app_has_keys then
    return
  end
  app_has_keys = app
  for _, bind in ipairs(shared) do
    bind:set_enabled(not app)
  end
end

hl.on("window.active", follow_focus)
-- A reload starts with every key enabled, even with Ghostty focused.
hl.on("config.reloaded", function()
  follow_focus(hl.get_active_window())
end)

-- For checks: hyprctl eval 'mac_keys_state("/path/to/file")'
function mac_keys_state(path)
  local file = assert(io.open(path, "w"))
  for _, bind in ipairs(shared) do
    file:write(tostring(bind.enabled), "\t", tostring(bind.description), "\n")
  end
  file:close()
end
