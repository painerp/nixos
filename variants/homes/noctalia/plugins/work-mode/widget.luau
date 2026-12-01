local v = require("./lib/view.luau")

local function fmtTime(ts)
  return noctalia.formatTime("{:%H:%M}", ts)
end

local function withMail(state, children)
  local n = v.mailBadge(state)
  if n then
    table.insert(children, ui.label({ text = "·", opacity = 0.35 }))
    table.insert(children, ui.glyph({ name = "mail" }))
    table.insert(children, ui.label({ text = tostring(n) }))
  end
  return children
end

local function render(state)
  local container = barWidget.isVertical() and ui.column or ui.row

  if v.isDown(state) then
    barWidget.setTooltip("Work mode daemon isn't running")
    barWidget.render(container({ align = "center" }, { ui.glyph({ name = "briefcase", color = "error" }) }))
    return
  end

  local tip = v.checkinLine(state, fmtTime)
  local err = v.errorLine(state, fmtTime)
  barWidget.setTooltip(err and (tip .. "\n" .. err) or tip)

  if not state.checked_in then
    barWidget.render(container({ gap = 5, align = "center" }, withMail(state, { ui.glyph({ name = "briefcase" }) })))
    return
  end

  local code = state.presence and state.presence.code
  barWidget.render(container({ gap = 5, align = "center" }, withMail(state, {
    ui.box({ width = 8, height = 8, radius = 4, fill = v.presenceColor(code), opacity = state.error and 0.5 or 1 }),
    ui.label({ text = v.hm(state.hours and state.hours.today_secs) }),
  })))
end

render(noctalia.state.get("state"))
noctalia.state.watch("state", render)
