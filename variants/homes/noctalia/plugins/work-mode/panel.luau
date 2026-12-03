local v = require("./lib/view.luau")
local cmd = require("./lib/cmd.luau")

local state = noctalia.state.get("state")
local isOpen = false
local c = cmd.new()
-- noctalia adds 14 px around the panel, the root column another 14
local COLUMN_WIDTH = math.floor((560 - 2 * (14 + 14) - 9) / 2)

local function fmtTime(ts)
  return noctalia.formatTime("{:%H:%M}", ts)
end

local fmt = {
  time = fmtTime,
  date = function(ts)
    return noctalia.formatTime("{:%Y-%m-%d}", ts)
  end,
  weekday = function(ts)
    return noctalia.formatTime("{:%a}", ts)
  end,
}

local function now()
  return tonumber(noctalia.formatTime("{:%s}")) or 0
end

local render

local function run(argv, onSuccess, awaitState)
  if not cmd.begin(c) then
    return
  end
  render()
  noctalia.runAsync(argv, function(result)
    cmd.result(c, result.exitCode, result.stderr, awaitState)
    render()
    if result.exitCode == 0 and onSuccess then
      onSuccess()
    end
  end, 60000)
end

local function muted(text)
  return ui.label({ text = text, color = "on_surface_variant", fontSize = 11, maxLines = 1 })
end

local function note(text)
  return ui.label({ text = text, color = "on_surface_variant", fontSize = 11 })
end

local function card(children)
  return ui.column({ fill = "surface_container", radius = 11, padding = 10, gap = 6 }, children)
end

local function header()
  return ui.row({ align = "center", justify = "space_between" }, {
    ui.label({ text = "Work", color = "primary", fontWeight = "bold", fontSize = 14 }),
    ui.button({
      glyph = "x",
      variant = "ghost",
      controlSize = "sm",
      onClick = function()
        panel.close()
      end,
    }),
  })
end

local function workCard()
  local enabled, hint = v.switchState(state)
  local children = {
    ui.row({ align = "center", justify = "space_between" }, {
      ui.column({ gap = 2, flexGrow = 1 }, {
        ui.label({ text = "Work mode", fontWeight = "bold" }),
        muted(v.checkinLine(state, fmt, now())),
      }),
      ui.toggle({
        key = "switch-" .. c.rev,
        checked = state.checked_in == true,
        enabled = enabled and not c.busy,
        onChange = function(value)
          run({ "workmode", value == "true" and "start" or "stop" })
        end,
      }),
    }),
  }
  if hint then
    table.insert(children, note(hint))
  end
  return card(children)
end

local function statusCard()
  local current = state.presence and state.presence.code
  local active = state.checked_in == true and not c.busy
  local rows = { ui.label({ text = "Status", fontWeight = "bold" }) }
  for _, code in ipairs(v.PRESENCE_ORDER) do
    local selected = code == current
    table.insert(
      rows,
      ui.row({
        key = "presence-" .. code,
        align = "center",
        gap = 8,
        paddingH = 8,
        paddingV = 6,
        radius = 8,
        fill = selected and "surface_container_high" or nil,
        opacity = active and 1 or 0.45,
        onClick = active and function()
          run({ "workmode", "presence", code })
        end or nil,
      }, {
        ui.box({ width = 9, height = 9, radius = 4.5, fill = v.presenceColor(code) }),
        ui.label({ text = v.presenceLabel(code), fontSize = 12, flexGrow = 1, maxLines = 1 }),
        selected and ui.glyph({ name = "check", color = "primary", size = 14 }) or ui.box({ width = 14, height = 14 }),
      })
    )
  end
  return card(rows)
end

local function hoursCard()
  local h = state.hours or {}
  local children = {
    ui.label({ text = "Hours", fontWeight = "bold" }),
    ui.row({ justify = "space_between" }, { ui.label({ text = "Today" }), ui.label({ text = v.todayText(h) }) }),
  }
  if (h.daily_target_secs or 0) > 0 then
    table.insert(children, ui.progress({ progress = v.ratio(h.today_secs, h.daily_target_secs), height = 7, radius = 4 }))
  end
  table.insert(
    children,
    ui.row({ justify = "space_between" }, {
      ui.label({ text = "This week" }),
      ui.label({ text = v.hm(h.week_secs) .. " / " .. v.hm(h.weekly_target_secs) }),
    })
  )
  table.insert(
    children,
    ui.progress({ progress = v.ratio(h.week_secs, h.weekly_target_secs), height = 7, radius = 4, fill = "secondary" })
  )
  return card(children)
end

local function mailCard()
  local m = v.mailCard(state, fmtTime)
  if not m then
    return nil
  end
  local children = {
    ui.row({ align = "center", justify = "space_between" }, {
      ui.column({ gap = 2, flexGrow = 1 }, {
        ui.label({ text = "Mail", fontWeight = "bold" }),
        muted(m.sub),
      }),
      ui.label({ text = tostring(m.count), fontSize = 20, fontWeight = "bold" }),
    }),
  }
  if m.err then
    table.insert(children, ui.label({ text = m.err, color = "error", fontSize = 11 }))
  end
  return card(children)
end

local function tailnetCard()
  local row = v.tailnetRow(state)
  if not row then
    return nil
  end
  local children = {
    ui.row({ align = "center", justify = "space_between" }, {
      ui.column({ gap = 2, flexGrow = 1 }, {
        ui.label({ text = "Work tailnet", fontWeight = "bold" }),
        muted(row.status),
      }),
      ui.toggle({
        key = "tailnet-" .. c.rev,
        checked = row.checked,
        enabled = not c.busy,
        onChange = function(value)
          run({ "workmode", "tailnet", value == "true" and "on" or "off" }, nil, false)
        end,
      }),
    }),
  }
  if row.hint then
    table.insert(children, note(row.hint))
  end
  return card(children)
end

local function browserButton()
  local running = state.browser_running == true
  return ui.button({
    text = running and "Focus work browser" or "Open work browser",
    glyph = "external-link",
    variant = "outline",
    enabled = not c.busy,
    onClick = function()
      run({ "workmode", "browser", running and "focus" or "open" }, function()
        panel.close()
      end, false)
    end,
  })
end

render = function()
  if not isOpen then
    return
  end
  local children = { header() }
  if v.isDown(state) then
    table.insert(
      children,
      card({
        ui.label({ text = "Work mode daemon isn't running", fontWeight = "bold" }),
        note("systemctl --user status workmode"),
      })
    )
  else
    local right = { hoursCard() }
    local tailnet = tailnetCard()
    if tailnet then
      table.insert(right, tailnet)
    end
    local mail = mailCard()
    if mail then
      table.insert(right, mail)
    end
    table.insert(
      children,
      ui.row({ gap = 9, align = "start" }, {
        ui.column({ gap = 9, width = COLUMN_WIDTH }, { workCard(), statusCard() }),
        ui.column({ gap = 9, width = COLUMN_WIDTH }, right),
      })
    )
    table.insert(children, browserButton())
    local err = c.err or v.errorLine(state, fmtTime)
    if err then
      table.insert(children, note(err))
    end
  end
  panel.render(ui.column({ gap = 9, padding = 14 }, children))
end

noctalia.state.watch("state", function(s)
  state = s
  cmd.state(c)
  render()
end)

function onOpen()
  isOpen = true
  c.err = nil
  state = noctalia.state.get("state")
  render()
end

function onClose()
  isOpen = false
end
