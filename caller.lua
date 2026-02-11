-- inspector/caller.lua

----------------------------------------------------------------
-- helpers
----------------------------------------------------------------

local COLOR = require("inspector.color")

local function get_call_chain(start_level, max_depth)
    if not debug or not debug.getinfo then
        return nil
    end

    start_level = start_level or 3
    max_depth   = max_depth or 4

    local chain = {}

    for level = start_level, start_level + max_depth - 1 do
        local info = debug.getinfo(level, "Slnf")
        if not info then break end

        local source = info.short_src or info.source or "<unknown>"
        local line   = info.currentline or 0

        local name   = info.name
        if not name or name == "" then
            if info.what == "main" then
                name = "<chunk>"
            else
                name = "<local>"
            end
        end

        chain[#chain + 1] = {
            source = source,
            name   = name,
            line   = line,
        }
    end

    return #chain > 0 and chain or nil
end

local function print_call_chain(chain)
    if not chain then return end

    local parts = {}
    for _, c in ipairs(chain) do
        -- strip directory, keep filename
        local src =
            c.source:match("([^/]+)$") or
            c.source

        parts[#parts + 1] =
            src .. ":" .. c.name .. ":" .. c.line
    end

    local color = COLOR.comment or COLOR.nilv or COLOR.reset

    print(
        color ..
        "-- inspect @ " .. table.concat(parts, " << ") ..
        COLOR.reset
    )
end

return {
    get_call_chain   = get_call_chain,
    print_call_chain = print_call_chain,
}
