local M = {}

local COLORS = {
  available = "#51cf66",
  busy = "#ff6b6b",
  dnd = "#e03131",
  away = "#fab005",
  invisible = "#868e96",
}

local LABELS = {
  available = "Available",
  busy = "Busy",
  away = "Away",
  dnd = "Do not disturb",
  invisible = "Invisible",
}

M.PRESENCE_ORDER = { "available", "busy", "away", "dnd", "invisible" }

function M.hm(secs)
  local minutes = math.floor((secs or 0) / 60)
  return string.format("%d:%02d", minutes // 60, minutes % 60)
end

function M.ratio(secs, target)
  if not target or target <= 0 then
    return 0
  end
  return math.clamp((secs or 0) / target, 0, 1)
end

function M.isDown(state)
  return state == nil or state.daemon_running ~= true
end

function M.presenceColor(code)
  return COLORS[code] or COLORS.invisible
end

function M.presenceLabel(code)
  return LABELS[code] or "Unknown"
end

function M.checkinLine(state, fmtTime)
  if state.checked_in then
    local line = state.checkin_text or "In"
    if state.checkin_since then
      line ..= " · since " .. fmtTime(state.checkin_since)
    end
    return line
  end
  if state.last_checkout then
    return "Out · last check-out " .. fmtTime(state.last_checkout)
  end
  return "Out"
end

function M.todayText(hours)
  local today = M.hm(hours.today_secs)
  if (hours.daily_target_secs or 0) > 0 then
    return today .. " / " .. M.hm(hours.daily_target_secs)
  end
  return today
end

function M.switchState(state)
  if not state.attendance_writes then
    return false, "Check-in disabled in config"
  end
  if state.last_sync == nil then
    return false, "Waiting for Zoho"
  end
  return true, nil
end

function M.errorLine(state, fmtTime)
  if state.error then
    return state.error.message
  end
  if state.rate_limited_until then
    return "Zoho blocks requests until " .. fmtTime(state.rate_limited_until)
  end
  return nil
end

function M.mailBadge(state)
  local mail = state.mail
  if mail and mail.enabled and mail.count and (mail.unread or 0) > 0 then
    return mail.unread
  end
  return nil
end

function M.mailParts(state, ui)
  local n = M.mailBadge(state)
  if not n then
    return {}
  end
  return {
    ui.label({ key = "mail-sep", text = "·", opacity = 0.35 }),
    ui.glyph({ key = "mail-icon", name = "mail" }),
    ui.label({ key = "mail-count", text = tostring(n) }),
  }
end

function M.mailCard(state, fmtTime)
  local mail = state.mail
  if not mail or not mail.enabled then
    return nil
  end
  return {
    count = mail.unread or 0,
    sub = mail.last_check and ("Inbox · checked " .. fmtTime(mail.last_check)) or "Inbox · not checked yet",
    err = mail.error and mail.error.message or nil,
  }
end

function M.settingsArgs(count, notify)
  return { "workmode", "mail-settings", "--count", count and "on" or "off", "--notify", notify and "on" or "off" }
end

return M
