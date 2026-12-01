local cmd = require("../lib/cmd")

-- a second activation while a command runs is refused
local c = cmd.new()
assert(cmd.begin(c) == true)
assert(cmd.begin(c) == false)

-- success stays busy until the daemon's next state line, then re-keys once
c = cmd.new()
cmd.begin(c)
cmd.result(c, 0, "")
assert(c.busy == true and c.rev == 0)
cmd.state(c)
assert(c.busy == false and c.rev == 1)
cmd.state(c)
assert(c.rev == 1)

-- a state line that arrived before the command's exit finishes it right away
c = cmd.new()
cmd.begin(c)
cmd.state(c)
assert(c.busy == true)
cmd.result(c, 0, "")
assert(c.busy == false and c.rev == 1)

-- failure frees the controls at once and keeps the error across state lines
c = cmd.new()
cmd.begin(c)
cmd.result(c, 1, "attendance writes are disabled\n")
assert(c.busy == false and c.rev == 1)
assert(c.err == "attendance writes are disabled")
cmd.state(c)
assert(c.err == "attendance writes are disabled")
cmd.result(c, 1, "")
assert(c.err == "Command failed")

-- a new command clears the old error
cmd.begin(c)
assert(c.err == nil)

-- state lines without a running command change nothing
c = cmd.new()
cmd.state(c)
assert(c.busy == false and c.rev == 0)

-- browser actions change no daemon state, so they free the controls at once
c = cmd.new()
cmd.begin(c)
cmd.result(c, 0, "", false)
assert(c.busy == false and c.rev == 1)

print("ok")
