-- inspector/color.lua
--
----------------------------------------------------------------
-- ANSI colors (dependency-free)
----------------------------------------------------------------

local COLOR = {
    reset    = "\27[0m",

    key      = "\27[38;5;81m",  -- cyan
    string   = "\27[38;5;114m", -- green
    number   = "\27[38;5;215m", -- orange
    boolean  = "\27[38;5;203m", -- red
    nilv     = "\27[38;5;240m", -- gray
    comment  = "\27[38;5;240m", -- gray
    table    = "\27[38;5;45m",  -- blue
    func     = "\27[38;5;141m", -- purple
    userdata = "\27[38;5;214m", -- yellow
    thread   = "\27[38;5;213m", -- pink
    cycle    = "\27[38;5;196m", -- bright red
}

return COLOR
