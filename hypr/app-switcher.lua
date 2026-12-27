-- macOS-style Cmd+Tab. Tap to jump to the last used window. Keep Super held and
-- press Tab again to go further back, Shift+Tab to go the other way. It stays on
-- the current workspace. The Cmd+Ctrl app keys reach the others.

local recent = {} -- window addresses, most recently used first
local cycle -- the frozen list and position while Super is held

local function promote(address)
  for i, other in ipairs(recent) do
    if other == address then
      table.remove(recent, i)
      break
    end
  end
  table.insert(recent, 1, address)
end

local function open_windows()
  local windows = hl.get_windows({ mapped = true })
  table.sort(windows, function(a, b)
    return a.focus_history_id < b.focus_history_id
  end)

  local open = {}
  for _, window in ipairs(windows) do
    if not window.hidden and window.workspace and not window.workspace.special then
      table.insert(open, window.address)
    end
  end
  return open
end

local function ordered_windows()
  local open, is_open, listed, list = open_windows(), {}, {}, {}
  for _, address in ipairs(open) do
    is_open[address] = true
  end
  for _, addresses in ipairs({ recent, open }) do
    for _, address in ipairs(addresses) do
      if is_open[address] and not listed[address] then
        listed[address] = true
        table.insert(list, address)
      end
    end
  end
  return list
end

local function on_this_workspace(addresses)
  local workspace, list = hl.get_active_workspace(), {}
  for _, address in ipairs(addresses) do
    local window = hl.get_window("address:" .. address)
    if workspace and window and window.workspace and window.workspace.id == workspace.id then
      table.insert(list, address)
    end
  end
  return list
end

local function finish()
  if cycle then
    cycle = nil
    local active = hl.get_active_window()
    if active then
      promote(active.address)
    end
  end
end

local function step(direction)
  return function()
    if not cycle then
      local active = hl.get_active_window()
      if active then
        promote(active.address)
      end
      recent = ordered_windows()
      -- Without a focused window the first press lands on the latest one.
      local list = on_this_workspace(recent)
      local on_list = active and list[1] == active.address
      cycle = { list = list, index = on_list and 1 or 0 }
    end

    local count = #cycle.list
    for _ = 1, count do
      cycle.index = (cycle.index - 1 + direction) % count + 1
      local selector = "address:" .. cycle.list[cycle.index]
      if hl.get_window(selector) then -- skip windows closed meanwhile
        hl.dispatch(hl.dsp.focus({ window = selector }))
        return
      end
    end
  end
end

-- As on the Mac, a floating window comes to the front when it gets focus, however
-- it was reached. Pinned windows stay above it.
local function raise(window)
  if not window or not window.floating then
    return
  end
  local function to_top(address)
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = "address:" .. address }))
  end
  to_top(window.address)
  if not window.pinned then
    for _, other in ipairs(hl.get_windows()) do
      if other.pinned then
        to_top(other.address)
      end
    end
  end
end

hl.on("window.active", function(window)
  if window and not cycle then
    promote(window.address)
  end
  raise(window)
end)

o.rebind("SUPER + TAB", "Next app", step(1))
o.rebind("SUPER + SHIFT + TAB", "Previous app", step(-1))

-- Transparent, so the Tab presses in between do not swallow the release.
for _, key in ipairs({ "Super_L", "Super_R" }) do
  for _, mods in ipairs({ "SUPER + ", "SUPER + SHIFT + " }) do
    hl.bind(mods .. key, finish, { release = true, non_consuming = true, transparent = true })
  end
end

-- Lets the logic be tested without a keyboard, through hyprctl eval.
return { next = step(1), previous = step(-1), finish = finish }
