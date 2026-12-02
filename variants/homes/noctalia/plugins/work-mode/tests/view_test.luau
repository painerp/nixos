local v = require("../lib/view")

local function fmt()
  return "08:12"
end

assert(v.hm(20520) == "5:42")
assert(v.hm(0) == "0:00")
assert(v.hm(144000) == "40:00")
assert(v.hm(59) == "0:00")

assert(v.ratio(33000, 28800) == 1)
assert(v.ratio(14400, 28800) == 0.5)
assert(v.ratio(100, 0) == 0)

assert(v.isDown(nil))
assert(v.isDown({ daemon_running = false }))
assert(not v.isDown({ daemon_running = true }))

assert(v.presenceColor("dnd") == "#e03131")
assert(v.presenceColor("available") == "#51cf66")
assert(v.presenceColor("weird") == "#868e96")
assert(v.presenceLabel("dnd") == "Do not disturb")
assert(#v.PRESENCE_ORDER == 5 and v.PRESENCE_ORDER[1] == "available")

assert(v.todayText({ today_secs = 4200, daily_target_secs = 0 }) == "1:10")
assert(v.todayText({ today_secs = 20520, daily_target_secs = 28800 }) == "5:42 / 8:00")

-- days are 86400-second blocks in this stub formatter
local DAY, H = 86400, 3600
local f = {
  time = function()
    return "17:04"
  end,
  date = function(ts)
    return tostring(ts // DAY)
  end,
  weekday = function()
    return "Fri"
  end,
}
local inFmt = {
  time = function()
    return "08:12"
  end,
  date = f.date,
  weekday = f.weekday,
}
assert(v.checkinLine({ checked_in = true, checkin_text = "Remote In", checkin_since = 1 }, inFmt, 2) == "Remote In · since 08:12")

local last = 10 * DAY + 17 * H
assert(v.checkinLine({ checked_in = false, last_checkout = last }, f, last + 2 * H) == "Out · last check-out 17:04 · 2 h ago")
assert(v.checkinLine({ checked_in = false, last_checkout = last }, f, last + 35 * 60) == "Out · last check-out 17:04 · 35 min ago")
assert(
  v.checkinLine({ checked_in = false, last_checkout = 9 * DAY + 17 * H }, f, 10 * DAY + 8 * H)
    == "Out · last check-out yesterday 17:04 · 15 h ago"
)
assert(
  v.checkinLine({ checked_in = false, last_checkout = 7 * DAY + 17 * H }, f, 10 * DAY + 8 * H)
    == "Out · last check-out Fri 17:04 · 2 d ago"
)
assert(v.checkinLine({ checked_in = false }, f, last) == "Out")

assert(v.agoText(59) == "0 min ago")
assert(v.agoText(47 * H + 59 * 60) == "47 h ago")
assert(v.agoText(48 * H) == "2 d ago")

local ok, hint = v.switchState({ attendance_writes = false, last_sync = 1 })
assert(ok == false and hint == "Check-in disabled in config")
ok, hint = v.switchState({ attendance_writes = true })
assert(ok == false and hint == "Waiting for Zoho")
ok, hint = v.switchState({ attendance_writes = true, last_sync = 1 })
assert(ok == true and hint == nil)

assert(v.errorLine({ error = { kind = "auth", message = "Zoho login failed" } }, fmt) == "Zoho login failed")
assert(v.errorLine({ rate_limited_until = 3 }, function()
  return "14:05"
end) == "Zoho blocks requests until 14:05")
assert(v.errorLine({}, fmt) == nil)

local mail = { enabled = true, count = true, notify = true, url = "https://m", unread = 5, last_check = 1 }
assert(v.mailBadge({}) == nil)
assert(v.mailBadge({ mail = { enabled = true, count = true, unread = 0 } }) == nil)
assert(v.mailBadge({ mail = { enabled = true, count = false, unread = 5 } }) == nil)
assert(v.mailBadge({ mail = mail }) == 5)

assert(v.mailCard({}, fmt) == nil)
assert(v.mailCard({ mail = { enabled = false, unread = 3 } }, fmt) == nil)
local card = v.mailCard({ mail = mail }, function()
  return "09:41"
end)
assert(card.count == 5 and card.sub == "Inbox · checked 09:41" and card.err == nil)
card = v.mailCard({ mail = { enabled = true, unread = nil, error = { kind = "auth", message = "mailflow token expired" } } }, fmt)
assert(card.count == 0 and card.sub == "Inbox · not checked yet" and card.err == "mailflow token expired")

local args = v.settingsArgs(false, true)
assert(table.concat(args, " ") == "workmode mail-settings --count off --notify on")

-- mail parts keep their own keys, so the bar never reuses them for the hours (opacity carry-over)
local stubUi = {
  label = function(props) return { kind = "label", props = props } end,
  glyph = function(props) return { kind = "glyph", props = props } end,
}
local parts = v.mailParts({ mail = mail }, stubUi)
assert(#parts == 3)
for _, part in ipairs(parts) do
  assert(type(part.props.key) == "string" and string.sub(part.props.key, 1, 5) == "mail-")
end
assert(#v.mailParts({}, stubUi) == 0)

local LOGIN = "tailscale --socket=$XDG_RUNTIME_DIR/tailscale-work/tailscaled.sock up --shields-up"
assert(v.tailnetRow({}) == nil)
local row = v.tailnetRow({ tailnet = { active = true, backend = "Running", manual = false } })
assert(row.status == "Connected" and row.checked == true and row.hint == nil)
row = v.tailnetRow({ tailnet = { active = true, backend = "NeedsLogin" } })
assert(row.status == "Login needed" and row.hint == LOGIN and row.checked == true)
row = v.tailnetRow({ tailnet = { active = true, backend = "NeedsMachineAuth" } })
assert(row.status == "Waiting for approval")
row = v.tailnetRow({ tailnet = { active = true, backend = "Starting" } })
assert(row.status == "Starting…")
row = v.tailnetRow({ tailnet = { active = false, backend = nil } })
assert(row.status == "Off" and row.checked == false and row.hint == nil)
row = v.tailnetRow({ tailnet = { active = false, error = { kind = "api", message = "tailscale-work failed to start" } } })
assert(row.status == "Off" and row.hint == "tailscale-work failed to start")

row = v.tailnetRow({ tailnet = { active = true, backend = "Running", error = { kind = "api", message = "shields-up failed" } } })
assert(row.status == "Connected" and row.hint == "shields-up failed")
row = v.tailnetRow({ tailnet = { active = true, backend = "NeedsLogin", error = { kind = "api", message = "boom" } } })
assert(row.status == "Login needed" and row.hint == "boom")

print("ok")
