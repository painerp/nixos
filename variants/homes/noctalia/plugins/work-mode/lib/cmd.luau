-- The daemon replies first and broadcasts the refreshed state right after, so a successful command
-- stays busy until that state line; rev re-keys the toggle so a refused flip is rebuilt from the real state.
local M = {}

function M.new()
  return { busy = false, awaiting = false, sawState = false, err = nil, rev = 0 }
end

local function finish(c)
  c.busy = false
  c.awaiting = false
  c.rev += 1
end

function M.begin(c)
  if c.busy then
    return false
  end
  c.busy = true
  c.sawState = false
  c.err = nil
  return true
end

function M.result(c, exitCode, stderr, awaitState)
  if exitCode == 0 then
    if c.sawState or awaitState == false then
      finish(c)
    else
      c.awaiting = true
    end
    return
  end
  local msg = (stderr or ""):gsub("%s+$", "")
  c.err = msg ~= "" and msg or "Command failed"
  finish(c)
end

function M.state(c)
  if c.awaiting then
    finish(c)
  elseif c.busy then
    c.sawState = true
  end
end

return M
