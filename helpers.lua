-- inspector/helpers.lua

----------------------------------------------------------------
--- Shared helper utilities
----------------------------------------------------------------

local COLOR = require("inspector.color")

local function indent(level)
    return string.rep("  ", level)
end

local function is_array_like(tbl)
    local count = 0
    local max = 0

    for k in pairs(tbl) do
        if type(k) ~= "number" or k <= 0 or math.floor(k) ~= k then
            return false, 0
        end
        count = count + 1
        if k > max then max = k end
    end

    return count == max, count
end

local function colorize(value, value_type)
    local c = COLOR[value_type] or COLOR.reset
    return c .. tostring(value) .. COLOR.reset
end

local function sorted_keys(tbl)
    local scalar_keys      = {}
    local array_table_keys = {}
    local map_table_keys   = {}

    for k, v in pairs(tbl) do
        if type(v) ~= "table" then
            scalar_keys[#scalar_keys + 1] = k
        else
            local is_array = is_array_like(v)
            if is_array then
                array_table_keys[#array_table_keys + 1] = k
            else
                map_table_keys[#map_table_keys + 1] = k
            end
        end
    end

    local function key_cmp(a, b)
        local ta, tb = type(a), type(b)

        -- numeric keys before string keys
        if ta ~= tb then
            if ta == "number" then return true end
            if tb == "number" then return false end
            return ta < tb
        end

        -- BOTH numeric → numeric compare (this is the fix)
        if ta == "number" then
            return a < b
        end

        -- BOTH non-numeric → stable string compare
        return tostring(a) < tostring(b)
    end

    table.sort(scalar_keys, key_cmp)
    table.sort(array_table_keys, key_cmp)
    table.sort(map_table_keys, key_cmp)

    -- final order:
    -- 1. scalars
    -- 2. array-like tables
    -- 3. map-like tables
    local out = {}

    for _, k in ipairs(scalar_keys) do
        out[#out + 1] = k
    end
    for _, k in ipairs(array_table_keys) do
        out[#out + 1] = k
    end
    for _, k in ipairs(map_table_keys) do
        out[#out + 1] = k
    end

    return out
end

return {
    indent        = indent,
    is_array_like = is_array_like,
    colorize      = colorize,
    sorted_keys   = sorted_keys,
}
