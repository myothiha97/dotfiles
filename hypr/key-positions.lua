-- The Cmd keys reach an app as Ctrl+letter, sent by name (Omarchy's Cmd+C/V/X/A,
-- mac-app-keys.lua, ghostty-key.sh). Hyprland looks the name up in the active
-- layout, and Burmese has no Latin letters, so it fails with "send_key_state: key
-- not found". Send the key's position instead, which is the same in every layout.
-- Positions are for a US keyboard, the first layout in input.lua. Loaded before
-- all bindings.
local codes = { COMMA = 59 }
for first, row in pairs({ [10] = "1234567890", [24] = "QWERTYUIOP", [38] = "ASDFGHJKL", [52] = "ZXCVBNM" }) do
  for i = 1, #row do
    codes[row:sub(i, i)] = first + i - 1
  end
end

local send_key_state = hl.dsp.send_key_state
hl.dsp.send_key_state = function(options)
  local code = codes[tostring(options.key):upper()]
  if code then
    options.key = "code:" .. code
  end
  return send_key_state(options)
end
