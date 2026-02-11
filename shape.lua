-- inspector/shape.lua
--
----------------------------------------------------------------
-- shape printer (structure-only)
----------------------------------------------------------------

local COLOR         = require("inspector.color")
local Helpers       = require("inspector.helpers")

local indent        = Helpers.indent
local is_array_like = Helpers.is_array_like
local sorted_keys   = Helpers.sorted_keys

local function print_shape(value, level, visited, opts, trailing_comma)
    local t = type(value)
    local pad = indent(level)

    -- scalar → just type
    if t ~= "table" then
        print(pad .. COLOR.comment .. t .. COLOR.reset .. (trailing_comma and "," or ""))
        return
    end

    -- cycle detection
    if visited[value] then
        local s = COLOR.cycle .. "<cycle>" .. COLOR.reset
        print(pad .. s .. (trailing_comma and "," or ""))
        return
    end
    visited[value] = true

    -- table / array header
    local is_array, length = is_array_like(value)
    local header = is_array and ("array[" .. length .. "]") or "table"

    if opts.show_type ~= false then
        print(pad .. COLOR.table .. header .. " {" .. COLOR.reset)
    else
        print(pad .. COLOR.table .. "{" .. COLOR.reset)
    end

    -- arrays: assume homogeneous, print one representative element
    if is_array then
        local v = value[1]
        if v ~= nil then
            print_shape(v, level + 1, visited, opts, false)
        end
    else
        -- maps: print keys with value types / sub-shapes
        local keys = sorted_keys(value)
        local ignore_keys = opts.ignore_keys

        for i, k in ipairs(keys) do
            if not (ignore_keys and ignore_keys[k]) then
                local is_last = (i == #keys)

                local key_repr
                if type(k) == "string" then
                    key_repr = COLOR.key .. k .. COLOR.reset
                else
                    key_repr = "[" .. COLOR.key .. tostring(k) .. COLOR.reset .. "]"
                end

                io.write(indent(level + 1) .. key_repr .. " = ")
                print_shape(value[k], level + 1, visited, opts, not is_last)
            end
        end
    end

    print(pad .. COLOR.table .. "}" .. COLOR.reset .. (trailing_comma and "," or ""))
end

return {
    print_shape = print_shape,
}
