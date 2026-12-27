-- The Mac's Cmd+Ctrl keys (~/.dotfiles/skhd/skhdrc): one key per app, and the
-- tiling keys. Omarchy actions that were on these keys are at the bottom.
-- Cmd+Ctrl+L is not here: it belongs to tmux (mac-keys.lua).

-- Global, so the keybindings menu can run these keys too.
mac = {}

-- Run a function as a key. The expression is how the menu calls it.
local function bind(keys, description, expression, action)
  hl.unbind(keys)
  o.bind_expressions[action] = expression
  return hl.bind(keys, action, { description = description })
end

local function dispatch(dispatcher)
  hl.dispatch(dispatcher)
end

----------------------------------------------------------------------- Apps --

-- `class` is the window's exact app id in lower case, not a part of its title,
-- so a Chrome tab about Slack is never taken for Slack.
local apps = {
  { key = "H", name = "Google Chrome", class = "google-chrome", launch = o.launch("google-chrome-stable") },
  { key = "I", name = "Firefox", class = "firefox", launch = o.launch("firefox") },
  { key = "J", name = "Ghostty", class = "com.mitchellh.ghostty", launch = o.launch("ghostty") },
  { key = "K", name = "Files", class = "folio", launch = "omarchy-launch-files" },
  { key = "M", name = "Slack", class = "slack", launch = o.launch("slack") },
  { key = "N", name = "Neovide", class = "neovide", launch = o.launch("neovide") },
  { key = "semicolon", name = "YouTube Music", class = "chrome-music.youtube.com__-default", launch = o.launch_webapp("https://music.youtube.com/") },
  { key = "O", name = "mpv", class = "mpv", launch = o.launch("mpv --player-operation-mode=pseudo-gui") },
  { key = "U", name = "Claude", class = "com.anthropic.claude", launch = o.launch("claude-desktop") },
  { key = "comma", name = "Obsidian", class = "md.obsidian.obsidian", launch = o.launch("obsidian") },
  { key = "W", name = "Herdr", class = "org.omarchy.herdr", launch = "omarchy-launch-terminal-herdr" },
}

-- Bring a window back that Cmd+M minimized, to the workspace it came from.
local function unminimize(window, selector)
  if window.workspace.name ~= "special:minimized" then
    return
  end
  local workspace = tostring(hl.get_active_workspace().id)
  for _, tag in ipairs(window.tags or {}) do
    workspace = tag:match("^omarchy%-minimized%-from%-(%d+)") or workspace
  end
  dispatch(hl.dsp.window.move({ workspace = workspace, follow = false, window = selector }))
  dispatch(hl.dsp.window.tag({ tag = "-omarchy-minimized-from-" .. workspace, window = selector }))
end

-- Focus the app's most recently used window, or start the app.
function mac.app(class)
  return function()
    local latest
    for _, window in ipairs(hl.get_windows()) do
      if window.class:lower() == class and (not latest or window.focus_history_id < latest.focus_history_id) then
        latest = window
      end
    end
    if latest then
      local selector = "address:" .. latest.address
      unminimize(latest, selector)
      dispatch(hl.dsp.focus({ window = selector }))
      return
    end
    for _, app in ipairs(apps) do
      if app.class == class then
        hl.exec_cmd(app.launch)
      end
    end
  end
end

for _, app in ipairs(apps) do
  bind("SUPER + CTRL + " .. app.key, app.name, ("mac.app(%q)"):format(app.class), mac.app(app.class))
end

--------------------------------------------------------------------- Tiling --

local function monitor_size(monitor)
  return monitor.width / monitor.scale, monitor.height / monitor.scale
end

-- T: float at two thirds of the screen, centered, and back. In mpv it keeps the
-- video on top of other windows instead, as in IINA.
function mac.float()
  return function()
    local window = hl.get_active_window()
    if not window then
      return
    end
    local mpv = window.class == "mpv"
    if window.pinned or (window.floating and not mpv) then
      if window.pinned then
        dispatch(hl.dsp.window.pin({ action = "off" }))
      end
      dispatch(hl.dsp.window.float({ action = "off" }))
      return
    end
    if not window.floating then
      local width, height = monitor_size(window.monitor)
      dispatch(hl.dsp.window.float({ action = "on" }))
      dispatch(hl.dsp.window.resize({ x = math.floor(width * 2 / 3), y = math.floor(height * 2 / 3) }))
      dispatch(hl.dsp.window.center())
    end
    if mpv then
      dispatch(hl.dsp.window.pin({ action = "on" }))
    end
  end
end

-- Ctrl+Alt+H and L: the left or right half of the screen, full height. A tiled
-- window stays tiled and the others share the other half. It floats only where
-- there is no other half to share: on a floating workspace, or with no other
-- tiled window. A pinned window stays pinned.
local function gap_size(option)
  local gap = hl.get_config(option)
  return type(gap) == "table" and (gap.left or gap[1]) or gap
end

local function usable_area(monitor)
  local width, height = monitor_size(monitor)
  local reserved = monitor.reserved
  return {
    x = monitor.x + reserved.left,
    y = monitor.y + reserved.top,
    width = width - reserved.left - reserved.right,
    height = height - reserved.top - reserved.bottom,
  }
end

local function has_tag(window, name)
  for _, tag in ipairs(window.tags) do
    if tag == name then
      return true
    end
  end
  return false
end

-- Run a function once the focused window is not full screen or maximized.
local function leave_fullscreen(action)
  local window = hl.get_active_window()
  if window and (window.fullscreen or 0) ~= 0 then
    dispatch(hl.dsp.window.fullscreen({ mode = window.fullscreen == 1 and "maximized" or "fullscreen" }))
    -- The window has its normal size again only after this key is handled.
    hl.timer(action, { type = "oneshot", timeout = 20 })
  else
    action()
  end
end

-- With a side: whether another tiled window starts further to that side.
local function has_tiled_neighbor(window, side)
  for _, other in ipairs(hl.get_workspace_windows(tostring(window.workspace.id))) do
    if other.address ~= window.address and not other.floating and not other.hidden
      and (not side or (side == "left" and other.at.x < window.at.x) or (side == "right" and other.at.x > window.at.x)) then
      return true
    end
  end
  return false
end

local function float_half(window, side)
  local area = usable_area(window.monitor)
  local border = hl.get_config("general.border_size")
  local outer, inner = gap_size("general.gaps_out") + border, gap_size("general.gaps_in") + border
  dispatch(hl.dsp.window.float({ action = "on" }))
  dispatch(hl.dsp.window.resize({ x = math.floor(area.width / 2 - outer - inner), y = math.floor(area.height - 2 * outer) }))
  dispatch(hl.dsp.window.move({ x = math.floor(area.x + (side == "left" and outer or area.width / 2 + inner)), y = math.floor(area.y + outer) }))
end

local function tile_half(window, side)
  local scrolling = window.workspace.tiled_layout == "scrolling"
  local area = usable_area(window.monitor)
  dispatch(hl.dsp.window.float({ action = "off" }))
  if scrolling then
    dispatch(hl.dsp.layout("promote"))
    dispatch(hl.dsp.layout("colresize 0.5"))
  else
    dispatch(hl.dsp.layout("movetoroot"))
    if window.size.x > area.width * 0.9 then
      dispatch(hl.dsp.layout("togglesplit"))
    end
    dispatch(hl.dsp.layout("splitratio 1.0 exact"))
  end
  local on_left = window.at.x + window.size.x / 2 < area.x + area.width / 2
  if on_left == (side == "left") then
    return
  end
  if not scrolling then
    dispatch(hl.dsp.layout("swapsplit"))
  elseif has_tiled_neighbor(window, side) then
    dispatch(hl.dsp.layout("swapcol " .. (side == "left" and "l" or "r")))
  else
    -- The first or last column: swapping would wrap around, so scroll instead.
    local inner = gap_size("general.gaps_in") + hl.get_config("general.border_size")
    local middle = area.x + area.width / 2
    local target = side == "left" and middle - inner - window.size.x or middle + inner
    dispatch(hl.dsp.layout(("move %+d"):format(math.floor(target - window.at.x))))
  end
end

function mac.half(side)
  local function place()
    local window = hl.get_active_window()
    if not window then
      return
    end
    if window.pinned or has_tag(window, "omarchy-floating-workspace") or not has_tiled_neighbor(window) then
      float_half(window, side)
    else
      tile_half(window, side)
    end
  end
  return function()
    leave_fullscreen(place)
  end
end

-- Ctrl+Alt+P: pin the window where it is, at its own size, and unpin it. A pinned
-- window stays on top and on every workspace. Only a floating window can be
-- pinned, so a tiled one floats for as long as it is pinned.
local WAS_TILED = "pinned-from-tiling"
function mac.pin()
  local function toggle()
    local window = hl.get_active_window()
    if not window then
      return
    end
    if window.pinned then
      local tile = has_tag(window, WAS_TILED) and not has_tag(window, "omarchy-floating-workspace")
      dispatch(hl.dsp.window.pin({ action = "off" }))
      dispatch(hl.dsp.window.tag({ tag = "-" .. WAS_TILED }))
      if tile then
        dispatch(hl.dsp.window.float({ action = "off" }))
      end
      return
    end
    local tiled = not window.floating
    if tiled then
      local x, y, width, height = window.at.x, window.at.y, window.size.x, window.size.y
      dispatch(hl.dsp.window.float({ action = "on" }))
      dispatch(hl.dsp.window.resize({ x = width, y = height }))
      dispatch(hl.dsp.window.move({ x = x, y = y }))
    end
    dispatch(hl.dsp.window.tag({ tag = (tiled and "+" or "-") .. WAS_TILED }))
    dispatch(hl.dsp.window.pin({ action = "on" }))
  end
  return function()
    leave_fullscreen(toggle)
  end
end

-- Ctrl+Alt+O: go to the pinned window, and with the same key back to the window or
-- empty workspace it was pressed in, like prefix + o in tmux.
local came_from
local function latest_window(matches)
  local latest
  for _, window in ipairs(hl.get_windows({ mapped = true })) do
    if matches(window) and (not latest or window.focus_history_id < latest.focus_history_id) then
      latest = window
    end
  end
  return latest
end
function mac.go_to_pinned()
  return function()
    local window = hl.get_active_window()
    if window and window.pinned then
      local back = came_from
      came_from = nil
      local target = back and back.window and hl.get_window(back.window)
      if not target and back then
        dispatch(hl.dsp.focus({ workspace = back.workspace }))
      end
      -- Reached another way, or that window is closed: the last used one here.
      local workspace = hl.get_active_workspace()
      target = target or latest_window(function(other)
        return not other.pinned and not other.hidden and other.workspace.id == workspace.id
      end)
      if target then
        dispatch(hl.dsp.focus({ window = "address:" .. target.address }))
      end
      return
    end
    local pinned = latest_window(function(other) return other.pinned end)
    if pinned then
      came_from = { window = window and "address:" .. window.address, workspace = tostring(hl.get_active_workspace().id) }
      dispatch(hl.dsp.focus({ window = "address:" .. pinned.address }))
    else
      hl.exec_cmd("omarchy-notification-send 'No pinned window' 'Ctrl+Alt+P pins the focused one'")
    end
  end
end

-- Equals and minus: 60 px wider or narrower. A window at the right side of the
-- screen moves its left edge, so there the step goes the other way.
function mac.widen(step)
  return function()
    local window = hl.get_active_window()
    if not window then
      return
    end
    local width = monitor_size(window.monitor)
    local right = window.at.x + window.size.x
    local at_right = not window.floating and right > window.monitor.x + width - 40
    dispatch(hl.dsp.window.resize({ x = at_right and -step or step, y = 0, relative = true }))
  end
end

-- ] and [: 2 px more or less between the windows of this workspace, until the
-- config reloads. Hyprland counts a gap once per window, so 1 is a step of 2.
local gaps = {}
function mac.gap(step)
  return function()
    local workspace = tostring(hl.get_active_workspace().id)
    local current = gaps[workspace] or hl.get_config("general.gaps_in")
    if type(current) == "table" then
      current = current.left or current[1]
    end
    gaps[workspace] = math.max(0, current + step)
    hl.workspace_rule({ workspace = workspace, gaps_in = gaps[workspace] })
  end
end

-- A: rebuild the grid from every window here, floating ones too. The focused
-- window goes first and each next one splits the largest, so four make 2x2.
function mac.tile_all()
  return function()
    local focused = hl.get_active_window()
    local workspace = hl.get_active_workspace()
    if not focused then
      return
    end
    o.workspace_mode({ workspace = tostring(workspace.id), mode = "dwindle" })
    local windows = hl.get_workspace_windows(tostring(workspace.id))
    table.sort(windows, function(a, b)
      if (a.address == focused.address) ~= (b.address == focused.address) then
        return a.address == focused.address
      end
      if a.at.x ~= b.at.x then
        return a.at.x < b.at.x
      end
      return a.at.y < b.at.y
    end)
    for _, window in ipairs(windows) do
      dispatch(hl.dsp.window.float({ action = "on", window = "address:" .. window.address }))
    end
    for index, window in ipairs(windows) do
      local largest
      for before = 1, index - 1 do
        local tiled = hl.get_window("address:" .. windows[before].address)
        if tiled and (not largest or tiled.size.x * tiled.size.y > largest.size.x * largest.size.y) then
          largest = tiled
        end
      end
      if largest then
        dispatch(hl.dsp.focus({ window = "address:" .. largest.address }))
      end
      dispatch(hl.dsp.window.float({ action = "off", window = "address:" .. window.address }))
    end
    dispatch(hl.dsp.focus({ window = "address:" .. focused.address }))
  end
end

o.rebind("SUPER + CTRL + F", "Fill the workspace", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + CTRL + T", "Float window, or tile it again", "mac.float()", mac.float())
bind("CTRL + ALT + H", "Left half of the screen", 'mac.half("left")', mac.half("left"))
bind("CTRL + ALT + L", "Right half of the screen", 'mac.half("right")', mac.half("right"))
bind("CTRL + ALT + P", "Pin window on top, or unpin it", "mac.pin()", mac.pin())
bind("CTRL + ALT + O", "Go to the pinned window, and back", "mac.go_to_pinned()", mac.go_to_pinned())
-- J and K, next to them: the next or previous layout for this workspace (tiling,
-- floating, scrolling). Omarchy's Cmd+Alt+L still works; its Cmd+L is a pane key.
o.rebind("CTRL + ALT + J", "Next workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.rebind("CTRL + ALT + K", "Previous workspace layout", "omarchy-hyprland-workspace-layout-toggle back")
bind("SUPER + CTRL + code:21", "Wider", "mac.widen(60)", mac.widen(60))
bind("SUPER + CTRL + code:20", "Narrower", "mac.widen(-60)", mac.widen(-60))
bind("SUPER + CTRL + code:35", "Wider gap between windows", "mac.gap(1)", mac.gap(1))
bind("SUPER + CTRL + code:34", "Narrower gap between windows", "mac.gap(-1)", mac.gap(-1))
o.rebind("SUPER + CTRL + G", "Turn tiling on or off here", [=[bash -c 'mode=floating; [[ $(omarchy-hyprland-workspace-layout-current) == floating ]] && mode=dwindle; exec omarchy-hyprland-workspace-layout-toggle $mode']=])

-- mpv has its own Cmd+Ctrl+A, S and V (audio, subtitle and video track), as IINA
-- did, so these three are off while it is focused (~/.config/mpv/input.conf).
hl.unbind("SUPER + CTRL + S")
hl.unbind("SUPER + CTRL + V")
mac.mpv_keys = {
  bind("SUPER + CTRL + A", "Tile every window here", "mac.tile_all()", mac.tile_all()),
  hl.bind("SUPER + CTRL + S", hl.dsp.layout("togglesplit"), { description = "Toggle window split" }),
  hl.bind("SUPER + CTRL + V", hl.dsp.exec_cmd("omarchy-shell shell toggle omarchy.clipboard"), { description = "Clipboard manager" }),
}
local function follow_focus(window)
  local mpv = window ~= nil and window.class == "mpv"
  for _, key in ipairs(mac.mpv_keys) do
    key:set_enabled(not mpv)
  end
end
hl.on("window.active", follow_focus)
hl.on("config.reloaded", function()
  follow_focus(hl.get_active_window())
end)

----------------------------------------------------- Floating windows --

-- Cmd+Alt+arrows: move a floating window by 20 px. A tiled one joins the group on
-- that side, as in Omarchy.
local nudges = { LEFT = { -20, 0, "l" }, RIGHT = { 20, 0, "r" }, UP = { 0, -20, "u" }, DOWN = { 0, 20, "d" } }
function mac.nudge(key)
  local x, y, side = table.unpack(nudges[key])
  return function()
    local window = hl.get_active_window()
    if window and window.floating then
      dispatch(hl.dsp.window.move({ x = x, y = y, relative = true }))
    elseif window then
      dispatch(hl.dsp.window.move({ into_group = side }))
    end
  end
end
for key in pairs(nudges) do
  local action = mac.nudge(key)
  hl.unbind("SUPER + ALT + " .. key)
  o.bind_expressions[action] = ("mac.nudge(%q)"):format(key)
  hl.bind("SUPER + ALT + " .. key, action, { description = "Move floating window, or group " .. key:lower(), repeating = true })
end

-- Cmd+Shift+C: center a floating window. For a tiled one it inspects an element
-- in a browser, and opens Omarchy's calendar elsewhere.
local app_keys = require("hypr.mac-app-keys")
function mac.center()
  return function()
    local window = hl.get_active_window()
    if window and window.floating then
      dispatch(hl.dsp.window.center())
    elseif app_keys.is_browser(window) then
      app_keys.send("CTRL SHIFT", "C")()
    else
      hl.exec_cmd(o.launch_webapp("https://app.hey.com/calendar/weeks/"))
    end
  end
end
bind("SUPER + SHIFT + C", "Center floating window", "mac.center()", mac.center())

-- Cmd+Shift+Y in Ghostty: small, medium, then tiled again. YouTube elsewhere.
function mac.size_cycle()
  return function()
    local window = hl.get_active_window()
    if not window or window.class ~= "com.mitchellh.ghostty" then
      hl.exec_cmd(o.launch_webapp("https://youtube.com/"))
      return
    end
    local function is(width)
      return window.floating and math.abs(window.size.x - width) <= 2
    end
    if is(1300) then
      dispatch(hl.dsp.window.float({ action = "off" }))
      return
    end
    local size = is(892) and { x = 1300, y = 990 } or { x = 892, y = 652 }
    dispatch(hl.dsp.window.float({ action = "on" }))
    dispatch(hl.dsp.window.resize(size))
    dispatch(hl.dsp.window.center())
  end
end
bind("SUPER + SHIFT + Y", "Ghostty size, YouTube elsewhere", "mac.size_cycle()", mac.size_cycle())
o.rebind("SUPER + SHIFT + U", "Fill the workspace", hl.dsp.window.fullscreen({ mode = "maximized" }))

----------------------------------- Where the Omarchy actions went --

-- Same key, with Alt added.
o.bind("SUPER + CTRL + ALT + H", "Hardware menu", { menu = "hardware" })
o.bind("SUPER + CTRL + ALT + I", "Toggle locking on idle", "omarchy-toggle-idle")
o.bind("SUPER + CTRL + ALT + K", "Herdr keybindings", "omarchy-menu-herdr-keybindings")
o.bind("SUPER + CTRL + ALT + N", "Network", { panel = "omarchy.network" })
o.bind("SUPER + CTRL + ALT + O", "Toggle menu", { menu = "toggle" })
o.bind("SUPER + CTRL + ALT + A", "Audio", { panel = "omarchy.audio" })
o.bind("SUPER + CTRL + ALT + S", "Share", { menu = "share" })
o.bind("SUPER + CTRL + ALT + code:20", "Expand window left a lot", hl.dsp.window.resize({ x = -300, y = 0, relative = true }))
o.bind("SUPER + CTRL + ALT + code:21", "Shrink window left a lot", hl.dsp.window.resize({ x = 300, y = 0, relative = true }))
-- Alt was taken for these two, so they have Shift.
o.bind("SUPER + CTRL + SHIFT + F", "Tiled full screen", "omarchy-hyprland-window-tiled-fullscreen-toggle")
o.bind("SUPER + CTRL + SHIFT + comma", "Control notifications with the keyboard", { ipc = "notifications.keyboard" })
-- Theme and background had a second key already: Cmd+Ctrl+Shift+Space and
-- Cmd+Ctrl+Space.
