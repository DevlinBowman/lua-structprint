-- inspector/ignore.lua
--
----------------------------------------------------------------
-- ignore-key normalization
----------------------------------------------------------------

local function normalize_ignore_keys(ignore)
    if not ignore then
        return nil
    end

    -- single key: "debug"
    if type(ignore) ~= "table" then
        return { [ignore] = true }
    end

    -- list or set
    local set = {}
    for k, v in pairs(ignore) do
        if type(k) == "number" then
            set[v] = true
        elseif v then
            set[k] = true
        end
    end

    return set
end

return {
    normalize_ignore_keys = normalize_ignore_keys,
}
