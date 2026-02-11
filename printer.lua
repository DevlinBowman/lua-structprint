-- inspector/printer.lua
--
----------------------------------------------------------------
-- value printer (recursive)
----------------------------------------------------------------

local COLOR         = require("inspector.color")
local Helpers       = require("inspector.helpers")

local indent        = Helpers.indent
local is_array_like = Helpers.is_array_like
local colorize      = Helpers.colorize
local sorted_keys   = Helpers.sorted_keys

local function print_value(value, level, visited, opts, trailing_comma, inline)
    local t = type(value)
    local pad = indent(level)

    -- scalar values
    if t ~= "table" then
        local rendered
        if t == "string" then
            rendered = colorize(string.format("%q", value), "string")
        else
            rendered = colorize(value, t)
        end

        if inline then
            if trailing_comma then
                print(rendered .. ",")
            else
                print(rendered)
            end
        else
            if trailing_comma then
                print(pad .. rendered .. ",")
            else
                print(pad .. rendered)
            end
        end
        return
    end

    -- cycle detection
    if visited[value] then
        local s = COLOR.cycle .. "<cycle>" .. COLOR.reset
        if inline then
            if trailing_comma then
                print(s .. ",")
            else
                print(s)
            end
        else
            if trailing_comma then
                print(pad .. s .. ",")
            else
                print(pad .. s)
            end
        end
        return
    end

    visited[value] = true

    -- table header (always block)
    local is_array, length = is_array_like(value)
    if opts.show_type ~= false then
        local header = is_array and ("array[" .. length .. "]") or "table"
        print(pad .. COLOR.table .. header .. " {" .. COLOR.reset)
    else
        print(pad .. COLOR.table .. "{" .. COLOR.reset)
    end

    -- collect printable keys
    local keys = sorted_keys(value)
    local ignore_keys = opts.ignore_keys
    local out_keys = {}

    for _, k in ipairs(keys) do
        if not (ignore_keys and ignore_keys[k]) then
            out_keys[#out_keys + 1] = k
        end
    end

    -- body
    for i, k in ipairs(out_keys) do
        local v = value[k]
        local is_last = (i == #out_keys)

        local key_repr
        if type(k) == "string" then
            key_repr = COLOR.key .. k .. COLOR.reset
        else
            key_repr = "[" .. COLOR.key .. tostring(k) .. COLOR.reset .. "]"
        end

        io.write(indent(level + 1) .. key_repr .. " = ")
        print_value(v, level + 1, visited, opts, not is_last, true)
    end

    -- closing brace
    if trailing_comma then
        print(pad .. COLOR.table .. "}," .. COLOR.reset)
    else
        print(pad .. COLOR.table .. "}" .. COLOR.reset)
    end

    visited[value] = nil
end

return {
    print_value = print_value,
}
