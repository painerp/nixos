local v = require("./lib/view.luau")

local function sendMailSettings()
  noctalia.runAsync(v.settingsArgs(noctalia.getConfig("mail_count") ~= false, noctalia.getConfig("mail_notify") ~= false))
end

local daemonUp = false

-- runStream neither restarts nor reports an exited process, so the shell loop keeps watch alive
local CMD = "while :; do workmode watch; echo '{\"daemon_running\":false}'; sleep 2; done"

noctalia.runStream(CMD, function(line)
  local state = noctalia.json.decode(line)
  if type(state) ~= "table" then
    return
  end
  local up = state.daemon_running == true
  if up and not daemonUp then
    sendMailSettings()
  end
  daemonUp = up
  noctalia.state.set("state", state)
end)

function onConfigChanged()
  sendMailSettings()
end
