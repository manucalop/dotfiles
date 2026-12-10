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

-- AeroSpace-style tiling (mod = Left Alt via altwin:swap_lalt_lwin in input.lua).
o.rebind("SUPER + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.rebind("SUPER + J", "Focus on below window", hl.dsp.focus({ direction = "d" }))
o.rebind("SUPER + K", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.rebind("SUPER + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))
o.rebind("SUPER + SHIFT + H", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.rebind("SUPER + SHIFT + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))
o.rebind("SUPER + SHIFT + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.rebind("SUPER + SHIFT + L", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))

o.rebind("SUPER + E", "Toggle window split", hl.dsp.layout("togglesplit"))
o.rebind("SUPER + F1", "Keybindings", { menu = "learn.keybindings" })
o.rebind("SUPER + R", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")

-- Step through this monitor's workspaces 1-10, empty ones included, wrapping around.
local function step_workspace(delta, move)
  return function()
    local workspace = hl.get_active_workspace()
    if not workspace or workspace.id < 1 then
      return
    end
    local slots = o.workspaces.slots
    local slot = (workspace.id - 1 + delta) % slots + 1
    if move then
      o.workspaces.move_window(slot)()
    else
      o.workspaces.focus(slot)()
    end
  end
end

o.rebind("SUPER + N", "Next workspace", step_workspace(1))
o.rebind("SUPER + P", "Previous workspace", step_workspace(-1))
o.rebind("SUPER + SHIFT + N", "Move window to next workspace", step_workspace(1, true))
o.rebind("SUPER + SHIFT + P", "Move window to previous workspace", step_workspace(-1, true))

o.rebind("SUPER + M", "Music workspace", o.workspaces.focus(10))
o.rebind("SUPER + SHIFT + M", "Minimize window to the dock", "omarchy-hyprland-window-minimize")
o.bind("SUPER + B", "Open next window below", hl.dsp.layout("preselect d"))
o.bind("SUPER + SHIFT + V", "Open next window to the right", hl.dsp.layout("preselect r"))

o.bind("SUPER + code:34", "Shrink window", hl.dsp.window.resize({ x = -50, y = -50, relative = true }))
o.bind("SUPER + code:35", "Grow window", hl.dsp.window.resize({ x = 50, y = 50, relative = true }))

o.bind("SUPER + U", "Former workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))

-- Stack every tiled window on the workspace into one tabbed group, or unstack it.
local function toggle_stack()
  local active = hl.get_active_window()
  if not active or active.floating or not active.workspace then
    return
  end
  local stacked = active.group ~= nil
  hl.dispatch(hl.dsp.group.toggle())
  if stacked then
    return
  end
  local group = hl.get_active_window().group
  for _, window in ipairs(hl.get_workspace_windows(tostring(active.workspace.id))) do
    if not window.floating and not window.group then
      group:add(window)
    end
  end
  hl.dispatch(hl.dsp.focus({ window = "address:" .. active.address }))
end

o.rebind("SUPER + S", "Toggle stacking all windows", toggle_stack)

if o.dictation_installed() then
  local hold = { ignore_mods = true }
  local keys = { "ALT + Alt_R" }
  if require("default.hypr.keyboard").altgr() then
    hold.long_press, hold.non_consuming = true, true
    table.insert(keys, "ISO_Level3_Shift")
  end
  for _, key in ipairs(keys) do
    hl.unbind(key)
    o.bind_hold(key, "Start dictation (push-to-talk)", "dictate-send press", "Stop dictation (push-to-talk), send in terminals", "dictate-send release", hold)
  end
end
