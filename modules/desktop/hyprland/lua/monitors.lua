-- Monitor layout, workspace assignment and lid handling.
--
-- Laptop only:            workspaces 1-10 on the laptop
-- Laptop + known monitor: the monitor gets its range below, the laptop the rest
-- Lid closed + monitor:   laptop panel off, workspaces 1-10 on the monitor
--
-- Suspend is left to logind: it ignores the lid while an external monitor is
-- connected and suspends on lid close otherwise.

local WORKSPACES = 10
local LID_STATE_FILE = "/proc/acpi/button/lid/LID0/state"

local laptopDisplay = "BOE NE135A1M-NY1"

-- first/last: workspaces the monitor gets while the laptop screen is also on
local externalMonitors = {
  {
    description = "Lenovo Group Limited P24h-2L V309TYTH",
    mode = "2560x1440@74.78",
    position = "auto",
    first = 1,
    last = 5
  },
  {
    -- MSI G271CP, left of the laptop and vertically centred on it.
    -- y = (1536 - 1080) / 2, where 1536 is the laptop height at 1.25x.
    -- The "auto" position puts the laptop to its right, at 1920x0.
    description = "Microstep MSI G271CP CC3H222700611",
    mode = "1920x1080@165",
    position = "0x228",
    first = 6,
    last = 10
  }
}

local function matches_description(monitor, description)
  return monitor.description == description
    or monitor.description:sub(1, #description + 2) == description .. " ("
end

local function lid_closed()
  local file = io.open(LID_STATE_FILE)
  if not file then
    return false
  end

  local state = file:read("a") or ""
  file:close()
  return state:find("closed", 1, true) ~= nil
end

-- Returns the laptop monitor (nil while its panel is off), the external monitor
-- that takes workspaces, and that monitor's entry in externalMonitors, if any.
local function find_monitors()
  local laptop, external, known

  for _, monitor in ipairs(hl.get_monitors()) do
    if matches_description(monitor, laptopDisplay) then
      laptop = monitor
    -- Hyprland creates FALLBACK when no real output is left
    elseif monitor.name ~= "FALLBACK" and not monitor.name:find("^HEADLESS") then
      local entry
      for _, candidate in ipairs(externalMonitors) do
        if matches_description(monitor, candidate.description) then
          entry = candidate
        end
      end

      if not external or (entry and not known) then
        external, known = monitor, entry
      end
    end
  end

  return laptop, external, known
end

local function set_laptop_panel(enabled)
  hl.monitor({
    output = "desc:" .. laptopDisplay,
    mode = "2880x1920@120",
    position = "auto",
    scale = 1.25,
    disabled = not enabled
  })
end

local function focus_workspace(id)
  -- Focusing the current workspace would jump back to the previous one
  -- (binds.workspace_back_and_forth).
  local active = hl.get_active_workspace()
  if not active or active.id ~= id then
    hl.dispatch(hl.dsp.focus({ workspace = tostring(id) }))
  end
end

local panel_enabled
local last_layout
local focus_after_change

local function apply_layout()
  local laptop, external, known = find_monitors()
  local want_panel = not (external and lid_closed())
  local active = hl.get_active_workspace()

  -- Decide which monitor owns each workspace
  local first, last = 0, -1
  if external and not want_panel then
    first, last = 1, WORKSPACES
  elseif known then
    first, last = known.first, known.last
  end

  local laptop_default
  for id = 1, WORKSPACES do
    local on_external = id >= first and id <= last
    if not on_external and not laptop_default then
      laptop_default = id
    end

    hl.workspace_rule({
      workspace = tostring(id),
      monitor = on_external and external.name or "desc:" .. laptopDisplay,
      default = id == first or id == laptop_default
    })
  end

  -- Switching the panel fires monitor.added/removed, which runs this again once
  -- the change is done. Keep the focused workspace for that second run.
  if panel_enabled ~= want_panel then
    if panel_enabled ~= nil and active then
      focus_after_change = active.id
    end
    panel_enabled = want_panel
    set_laptop_panel(want_panel)
  end

  if (laptop ~= nil) ~= want_panel then
    return
  end

  -- Move workspaces that are on the wrong monitor
  for _, workspace in ipairs(hl.get_workspaces()) do
    if workspace.id >= 1 and workspace.id <= WORKSPACES then
      local target = laptop
      if workspace.id >= first and workspace.id <= last then
        target = external
      end

      if target and workspace.monitor and workspace.monitor.name ~= target.name then
        hl.dispatch(hl.dsp.workspace.move({
          workspace = tostring(workspace.id),
          monitor = target.name
        }))
      end
    end
  end

  -- A newly connected monitor starts on an empty workspace above 10; show its
  -- first assigned workspace instead.
  local layout = (external and external.name or "") .. ":" .. first .. "-" .. last
  if layout ~= last_layout then
    last_layout = layout

    for _, item in ipairs({ { laptop, laptop_default }, { external, first } }) do
      local monitor, default = item[1], item[2]
      local shown = monitor and hl.get_active_workspace(monitor.name)
      if shown and default and default > 0 and shown.id > WORKSPACES and shown.windows == 0 then
        focus_workspace(default)
      end
    end
  end

  local restore = focus_after_change or (active and active.id)
  focus_after_change = nil
  if restore and restore > 0 and hl.get_workspace(tostring(restore)) then
    focus_workspace(restore)
  end
end

-- Monitor and lid events arrive in bursts and before Hyprland has finished
-- handling them, so wait briefly and apply once.
local pending = false
local function schedule_layout()
  if pending then
    return
  end

  pending = true
  hl.timer(function()
    pending = false
    apply_layout()
  end, { timeout = 250, type = "oneshot" })
end

-- Default fallback
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

for _, monitor in ipairs(externalMonitors) do
  hl.monitor({
    output = "desc:" .. monitor.description,
    mode = monitor.mode,
    position = monitor.position,
    scale = 1
  })
end

apply_layout()

hl.on("monitor.added", schedule_layout)
hl.on("monitor.removed", schedule_layout)

-- Fires on both open and close, also while the session is locked
hl.bind("switch:Lid Switch", schedule_layout, { locked = true })
