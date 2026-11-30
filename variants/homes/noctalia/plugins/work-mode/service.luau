-- runStream neither restarts nor reports an exited process, so the shell loop keeps watch alive
local CMD = "while :; do workmode watch; echo '{\"daemon_running\":false}'; sleep 2; done"

noctalia.runStream(CMD, function(line)
  local state = noctalia.json.decode(line)
  if type(state) == "table" then
    noctalia.state.set("state", state)
  end
end)
