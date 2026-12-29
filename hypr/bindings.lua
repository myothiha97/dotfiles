-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Cmd+Tab switches apps like macOS (was: next/previous workspace, which are
-- still on Super+1-0 and Super+scroll).
require("hypr.app-switcher")

-- Alt moves between windows and workspaces, Cmd belongs to Ghostty and Neovide.
require("hypr.mac-keys")
require("hypr.mac-cmd-ctrl")
require("hypr.herdr-keys")
require("hypr.code-keys")
require("hypr.menu-keys")
-- What Cmd+J and Cmd+K did before. Cmd+L cycled the layout, which Cmd+Alt+L still does.
o.bind("SUPER + SHIFT + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + SHIFT + K", "Keybindings", { menu = "learn.keybindings" })

-- Omarchy's Tmux key, started through zsh so it joins the same tmux server as
-- every Ghostty window (zshrc sets TMUX_TMPDIR).
o.rebind("SUPER + ALT + RETURN", "Tmux", [[omarchy-launch-terminal zsh -ic "tmux attach || tmux new -s Work"]])

-- Cmd+V in Ghostty also pastes an image (yazi's y, a screenshot) into an agent.
-- The text paste goes first, as before, and does nothing when there is no text.
local function paste()
  o.universal_paste()
  local window = hl.get_active_window()
  if window and window.class == "com.mitchellh.ghostty" then
    hl.exec_cmd("~/.config/hypr/ghostty-key.sh v " .. window.address)
  end
end
o.bind_expressions[paste] = "o.universal_paste"
o.rebind("SUPER + V", "Universal paste", paste)
