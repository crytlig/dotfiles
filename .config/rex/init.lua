require("keys")
require("tmux")

-- Let neorex add its Rex prompt actions when present.
pcall(dofile, os.getenv("HOME") .. "/.local/state/neorex/rex.lua")
