-- Keeps every key binding, so one app can switch off whatever is on a key while
-- it has focus (herdr-keys.lua). Loaded before all other bindings.
local M = { binds = {} }

local bind = hl.bind
hl.bind = function(...)
  local result = bind(...)
  table.insert(M.binds, result)
  return result
end

-- First in line on a focus change: undo what the last app switched off, before
-- the other files set their own keys for the new window.
local paused = {}
function M.resume()
  for _, entry in ipairs(paused) do
    pcall(entry.set_enabled, entry, true)
  end
  paused = {}
end
hl.on("window.active", M.resume)

-- Switch off the binds that `matches` accepts, until the focus moves on.
function M.pause(matches)
  for _, entry in ipairs(M.binds) do
    local ok, hit = pcall(function() return entry.enabled and matches(entry) end)
    if ok and hit then
      entry:set_enabled(false)
      table.insert(paused, entry)
    end
  end
end

return M
