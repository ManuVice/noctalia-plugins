--!nonstrict
-- Bar widget: Razer mouse battery, read from `secbird battery`.
-- Expected output: "73% (discharging)" or "73% (charging)".

local showPercent = noctalia.getConfig("show_percent")
local interval = noctalia.getConfig("interval")
local lowThreshold = noctalia.getConfig("low_threshold")
local command = noctalia.getConfig("command")
local device = noctalia.getConfig("device")

local busy = false
local last = nil -- last good reading: { percent, charging }

local function quote(s)
  return "'" .. string.gsub(s, "'", "'\\''") .. "'"
end

local function buildCommand()
  local bin = quote(command)
  if device ~= "" then
    return `{bin} -d {quote(device)} battery`
  end
  -- Plain call first. If that fails (e.g. dongle and cable both present, or
  -- several Razer devices), try the Basilisk V4 HyperSpeed: wired, then 2.4 GHz.
  return `{bin} battery || {bin} -d 00EB battery || {bin} -d 00EA battery`
end

local function glyphFor(percent, charging)
  if charging then
    return "battery-charging"
  elseif percent >= 85 then
    return "battery-4"
  elseif percent >= 55 then
    return "battery-3"
  elseif percent >= 30 then
    return "battery-2"
  elseif percent >= 10 then
    return "battery-1"
  end
  return "battery-0"
end

local function show(glyph, text, color)
  barWidget.setGlyph(glyph)
  barWidget.setText(if showPercent then text else "")
  barWidget.setGlyphColor(color)
  barWidget.setColor(color)
end

local function showReading()
  local low = not last.charging and last.percent <= lowThreshold
  show(glyphFor(last.percent, last.charging), `{last.percent}%`, if low then "error" else "on_surface")
  barWidget.setTooltip(`{noctalia.tr("title")}: {last.percent}% - {noctalia.tr(if last.charging then "charging" else "discharging")}`)
end

-- Mouse asleep, switched off or secbird failing: keep the last value, dimmed.
local function showUnavailable(reason)
  if last then
    show(glyphFor(last.percent, false), `{last.percent}%`, "outline")
  else
    show("battery-exclamation", "--", "outline")
  end
  local tip = `{noctalia.tr("title")}: {noctalia.tr("unavailable")}`
  if reason ~= "" then
    tip ..= `\n{reason}`
  end
  barWidget.setTooltip(tip)
end

local function refresh()
  if busy then
    return
  end
  busy = true
  local started = noctalia.runAsync(buildCommand(), function(result)
    busy = false
    local percent, state = string.match(result.stdout or "", "(%d+)%% %((%a+)%)")
    local value = tonumber(percent)
    local charging = state == "charging"
    -- 0 % while not charging is what an unreachable mouse reports, not a real level.
    if result.exitCode == 0 and value and (value > 0 or charging) then
      last = { percent = value, charging = charging }
      showReading()
    else
      local reason = string.gsub((result.stderr or "") .. (result.stdout or ""), "%s+$", "")
      showUnavailable(reason)
    end
  end)
  if not started then
    busy = false
    showUnavailable("")
  end
end

show("battery", "…", "on_surface")

function update()
  noctalia.setUpdateInterval(interval * 1000)
  refresh()
end

function onClick()
  refresh()
end

function onIpc(event, _payload)
  if event == "refresh" then
    refresh()
  end
end
