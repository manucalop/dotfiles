-- Omarchy gives each monitor its own workspaces 1-10, so app workspaces are
-- resolved on the monitor the window opens on, when it opens.
local app_workspaces = {
  { "^chrome%-web%.whatsapp%.com__%-Default$", 1 },
  { "^google%-chrome$", 2 },
  { "^chrome%-open%.spotify%.com__%-Default$", "Music" },
  { "^[Ss]potify$", "Music" },
}

local function target(slot)
  if type(slot) == "string" then
    return "name:" .. slot
  end
  local monitor = hl.get_active_monitor()
  return monitor and tostring(o.workspaces.workspace_id(monitor, slot))
end

hl.on("window.open", function(window)
  local class = window.class or ""
  for _, rule in ipairs(app_workspaces) do
    if class:match(rule[1]) then
      local workspace = target(rule[2])
      if workspace then
        hl.dispatch(hl.dsp.window.move({ workspace = workspace, follow = false, window = "address:" .. window.address }))
      end
      return
    end
  end
end)
