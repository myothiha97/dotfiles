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
  { key = "I", name = "Zen Browser", class = "zen", launch = o.launch("zen-browser") },
  { key = "J", name = "Ghostty", class = "com.mitchellh.ghostty", launch = o.launch("ghostty") },
  { key = "K", name = "Files", class = "folio", launch = "omarchy-launch-files" },
  { key = "M", name = "Slack", class = "slack", launch = o.launch("slack") },
  { key = "N", name = "Neovide", class = "neovide", launch = o.launch("neovide") },
  { key = "semicolon", name = "YouTube Music", class = "chrome-music.youtube.com__-default", launch = o.launch_webapp("https://music.youtube.com/") },
  { key = "O", mods = "CTRL + ALT", name = "mpv", class = "mpv", launch = o.launch("mpv --player-operation-mode=pseudo-gui") },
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
  bind((app.mods or "SUPER + CTRL") .. " + " .. app.key, app.name, ("mac.app(%q)"):format(app.class), mac.app(app.class))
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

-- Cmd+Ctrl+P: pin the window, which moves it to workspace 0 and takes you along.
-- The same key there puts it back on the workspace, position and size it came from,
-- and the empty workspace 0 disappears.
-- Cmd+Ctrl+Shift+P: keep the window on top instead, where it is, on every
-- workspace. The same key puts it back too. Only a floating window can stay on
-- top, so a tiled one floats in the meantime.

-- Where it came from is kept in a tag on the window, which a reload keeps too.
local ORIGIN = "pinned-from_"
local function column_of(window)
  local left, column = {}, 0
  for _, other in ipairs(hl.get_workspace_windows(tostring(window.workspace.id))) do
    if not other.floating and not other.hidden and other.at.x < window.at.x and not left[other.at.x] then
      left[other.at.x], column = true, column + 1
    end
  end
  return column
end

local function forget_origin(window)
  for _, tag in ipairs(window.tags) do
    if tag:sub(1, #ORIGIN) == ORIGIN then
      dispatch(hl.dsp.window.tag({ tag = "-" .. tag }))
    end
  end
end

local function remember_origin(window)
  forget_origin(window)
  dispatch(hl.dsp.window.tag({ tag = ("+%s%d_%d_%d_%d_%d_%d_%s"):format(ORIGIN, window.workspace.id, window.at.x, window.at.y,
    window.size.x, window.size.y, column_of(window), window.floating and "floating" or "tiled") }))
end

local function origin_of(window)
  for _, tag in ipairs(window.tags) do
    local id, x, y, width, height, column, state = tag:match("^" .. ORIGIN:gsub("%-", "%%-") .. "(%d+)_(%-?%d+)_(%-?%d+)_(%d+)_(%d+)_(%d+)_(%a+)$")
    if id then
      return { workspace = id, x = tonumber(x), y = tonumber(y), width = tonumber(width), height = tonumber(height), column = tonumber(column), tiled = state == "tiled" }
    end
  end
end

-- Give the window the share of its split that it had: `size` out of `total`.
local function set_share(size, total, first)
  local gap = 2 * (gap_size("general.gaps_in") + hl.get_config("general.border_size"))
  local share = (size + gap) / (total + gap)
  dispatch(hl.dsp.layout(("splitratio %.4f exact"):format(2 * (first and share or 1 - share))))
end

-- Scrolling: the same column again, as wide as before.
local function tile_in_column(window, origin, area)
  dispatch(hl.dsp.window.float({ action = "off" }))
  dispatch(hl.dsp.layout("promote"))
  local gap = 2 * (gap_size("general.gaps_in") + hl.get_config("general.border_size"))
  dispatch(hl.dsp.layout(("colresize %.4f"):format(math.min(1, (origin.width + gap) / (area.width - 2 * gap_size("general.gaps_out"))))))
  for _ = 1, 20 do
    local column = column_of(window)
    if column == origin.column or (column < origin.column and not has_tiled_neighbor(window, "right")) then
      break
    end
    dispatch(hl.dsp.layout(column > origin.column and "swapcol l" or "swapcol r"))
  end
end

local function tiled_windows(workspace)
  local list = {}
  for _, window in ipairs(hl.get_workspace_windows(workspace)) do
    if not window.floating and not window.hidden then
      table.insert(list, { address = window.address, x = window.at.x, y = window.at.y, width = window.size.x, height = window.size.y })
    end
  end
  return list
end

-- Cut a list of tiles in two along a straight line, as the tiling did.
local function cut(tiles)
  for _, way in ipairs({ { "x", "width", "r" }, { "y", "height", "d" } }) do
    local at, size = way[1], way[2]
    table.sort(tiles, function(a, b) return a[at] < b[at] end)
    local start, reach = tiles[1][at], tiles[1][at] + tiles[1][size]
    for index = 2, #tiles do
      if tiles[index][at] >= reach then
        local last = reach
        for rest = index, #tiles do
          last = math.max(last, tiles[rest][at] + tiles[rest][size])
        end
        local one, two = {}, {}
        for n, tile in ipairs(tiles) do
          table.insert(n < index and one or two, tile)
        end
        return one, two, way[3], reach - start, last - start
      end
      reach = math.max(reach, tiles[index][at] + tiles[index][size])
    end
  end
end

-- The tile in the top left corner stands for a whole group until that is cut.
local function corner(tiles)
  local found = tiles[1]
  for _, tile in ipairs(tiles) do
    if tile.x + tile.y < found.x + found.y then
      found = tile
    end
  end
  return found.address
end

-- Build a layout again: the corner tile has all the space, and every cut gives a
-- part of it to another one.
local function split_again(tiles)
  if #tiles < 2 then
    return
  end
  local one, two, side, size, total = cut(tiles)
  if not one then
    return
  end
  dispatch(hl.dsp.focus({ window = "address:" .. corner(one) }))
  dispatch(hl.dsp.layout("preselect " .. side))
  dispatch(hl.dsp.window.float({ action = "off", window = "address:" .. corner(two) }))
  dispatch(hl.dsp.focus({ window = "address:" .. corner(two) }))
  set_share(size, total, true)
  split_again(one)
  split_again(two)
end
local function rebuild(tiles)
  for _, tile in ipairs(tiles) do
    dispatch(hl.dsp.window.float({ action = "on", window = "address:" .. tile.address }))
  end
  dispatch(hl.dsp.window.float({ action = "off", window = "address:" .. corner(tiles) }))
  split_again(tiles)
end

-- The tiles as they were when the window was pinned. Forgotten by a reload.
local layouts = {}
local function known_layout(window, workspace)
  local tiles, now = layouts[window.address], {}
  for _, tile in ipairs(tiled_windows(workspace)) do
    now[tile.address] = true
  end
  local count = 0
  for _, tile in ipairs(tiles or {}) do
    if tile.address ~= window.address then
      if not now[tile.address] then
        return nil
      end
      now[tile.address] = nil
      count = count + 1
    end
  end
  return count > 0 and next(now) == nil and tiles or nil
end

-- Tiling: the same layout if the other windows are still the same ones.
-- Otherwise split the window that has its old place now.
local function tile_in_place(window, origin)
  local tiles = known_layout(window, origin.workspace)
  if tiles then
    rebuild(tiles)
    return
  end
  local x, y = origin.x + origin.width / 2, origin.y + origin.height / 2
  for _, over in ipairs(tiled_windows(origin.workspace)) do
    if x >= over.x and x <= over.x + over.width and y >= over.y and y <= over.y + over.height then
      local beside = over.width - origin.width > over.height - origin.height
      local first
      if beside then
        first = x < over.x + over.width / 2
      else
        first = y < over.y + over.height / 2
      end
      dispatch(hl.dsp.focus({ window = "address:" .. over.address }))
      dispatch(hl.dsp.layout("preselect " .. (beside and (first and "l" or "r") or (first and "u" or "d"))))
      break
    end
  end
  dispatch(hl.dsp.window.float({ action = "off", window = "address:" .. window.address }))
end

-- You stay where you are, unless that is an empty workspace now or `go_along` is set.
local function put_back(window, origin, go_along)
  local here = tostring(hl.get_active_workspace().id)
  local away = here ~= origin.workspace
  local come_back = false
  for _, other in ipairs(hl.get_workspace_windows(here)) do
    come_back = come_back or (away and not go_along and other.address ~= window.address and not other.pinned)
  end
  -- Going there and back, and building the layout again, must not show.
  local animated = hl.get_config("animations.enabled")
  hl.config({ animations = { enabled = false } })
  if away then
    dispatch(hl.dsp.window.move({ workspace = origin.workspace }))
    dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
  end
  if not origin.tiled then
    dispatch(hl.dsp.window.resize({ x = origin.width, y = origin.height }))
    dispatch(hl.dsp.window.move({ x = origin.x, y = origin.y }))
  elseif not has_tiled_neighbor(window) then
    dispatch(hl.dsp.window.float({ action = "off" }))
  else
    local area = usable_area(window.monitor)
    local place = window.workspace.tiled_layout == "scrolling" and tile_in_column or tile_in_place
    place(window, origin, area)
  end
  if come_back then
    dispatch(hl.dsp.focus({ workspace = here }))
  else
    dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
  end
  hl.config({ animations = { enabled = animated } })
end

local function note_origin(window)
  remember_origin(window)
  layouts[window.address] = not window.floating and tiled_windows(tostring(window.workspace.id)) or nil
end

local function latest_window(matches)
  local latest
  for _, window in ipairs(hl.get_windows({ mapped = true })) do
    if matches(window) and (not latest or window.focus_history_id < latest.focus_history_id) then
      latest = window
    end
  end
  return latest
end

-- Workspace 0 is Omarchy's workspace 10. Every screen has its own.
local function workspace_zero(monitor)
  return o.workspaces.workspace_id(monitor, 10)
end
local function on_zero(window)
  return window.monitor ~= nil and window.workspace.id == workspace_zero(window.monitor)
end

function mac.pin()
  local function toggle()
    local window = hl.get_active_window()
    if not window then
      return
    end
    if not on_zero(window) then
      if window.pinned then -- kept on top until now
        dispatch(hl.dsp.window.pin({ action = "off" }))
      else
        note_origin(window)
      end
      local origin = origin_of(window)
      dispatch(hl.dsp.window.move({ workspace = tostring(workspace_zero(window.monitor)) }))
      if origin and origin.tiled then
        dispatch(hl.dsp.window.float({ action = "off" }))
      end
      return
    end

    local origin = origin_of(window)
    forget_origin(window)
    if origin then
      if origin.tiled then
        dispatch(hl.dsp.window.float({ action = "on" }))
      end
      put_back(window, origin, true)
    else -- moved here by hand
      local other = latest_window(function(other) return not on_zero(other) and other.workspace.id > 0 end)
      if other then
        dispatch(hl.dsp.window.move({ workspace = tostring(other.workspace.id) }))
      end
    end
    layouts[window.address] = nil
  end
  return function()
    leave_fullscreen(toggle)
  end
end

function mac.keep_on_top()
  local function toggle()
    local window = hl.get_active_window()
    if not window then
      return
    end
    if window.pinned then
      local origin = origin_of(window)
      dispatch(hl.dsp.window.pin({ action = "off" }))
      forget_origin(window)
      if origin then
        put_back(window, origin)
      end
      layouts[window.address] = nil
      return
    end
    note_origin(window)
    if not window.floating then
      local x, y, width, height = window.at.x, window.at.y, window.size.x, window.size.y
      dispatch(hl.dsp.window.float({ action = "on" }))
      dispatch(hl.dsp.window.resize({ x = width, y = height }))
      dispatch(hl.dsp.window.move({ x = x, y = y }))
    end
    dispatch(hl.dsp.window.pin({ action = "on" }))
  end
  return function()
    leave_fullscreen(toggle)
  end
end

-- Cmd+Ctrl+O: go to workspace 0, and with the same key back to where you were, like
-- prefix + o in tmux. With nothing there it goes to a window that is kept on top.
local came_from
local function leave_top_window()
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
end
function mac.go_to_pinned()
  return function()
    local window, workspace = hl.get_active_window(), hl.get_active_workspace()
    if workspace.id == workspace_zero(hl.get_active_monitor()) then
      dispatch(hl.dsp.focus({ workspace = "previous_per_monitor" }))
      return
    end
    local pinned = latest_window(on_zero)
    if pinned then
      dispatch(hl.dsp.focus({ window = "address:" .. pinned.address }))
      return
    end
    if window and window.pinned then
      leave_top_window()
      return
    end
    local top = latest_window(function(other) return other.pinned end)
    if top then
      came_from = { window = window and "address:" .. window.address, workspace = tostring(workspace.id) }
      dispatch(hl.dsp.focus({ window = "address:" .. top.address }))
    else
      hl.exec_cmd("omarchy-notification-send 'No pinned window' 'Cmd+Ctrl+P pins the focused one'")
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
bind("SUPER + CTRL + P", "Pin window to workspace 0, or put it back", "mac.pin()", mac.pin())
bind("SUPER + CTRL + SHIFT + P", "Keep window on top, or put it back", "mac.keep_on_top()", mac.keep_on_top())
bind("SUPER + CTRL + O", "Go to the pinned window, and back", "mac.go_to_pinned()", mac.go_to_pinned())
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
o.bind("SUPER + CTRL + ALT + P", "Power", { panel = "omarchy.power" })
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
