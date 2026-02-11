----------------------------------------------------------------
-- inspector.lua
--
-- Full-content, colorized, dependency-free Lua inspector.
--
-- PURPOSE
--   Pretty-prints arbitrary Lua values (tables, primitives) with:
--     - stable key ordering
--     - cycle detection
--     - ANSI colorization
--
--   Intended for debugging / inspection only.
--
-- PUBLIC API
--   Inspect.print(value [, opts])
--
-- OPTIONS (ALL OPTIONAL)
--   opts.ignore_keys
--     Suppress printing of specific table keys that are known to be
--     noisy or excessively large (e.g. "debug", "_raw", "cache").
--
--     Accepted forms:
--       - string
--           ignore_keys = "debug"
--
--       - list
--           ignore_keys = { "debug", "_internal" }
--
--       - set
--           ignore_keys = { debug = true, _internal = true }
--
--     Semantics:
--       - Keys are matched by equality (==)
--       - Ignored keys are skipped silently
--       - Ignoring is shallow by key name but applies at all depths
--
--   All options are opt-in.
--   Default behavior is unchanged if opts is nil or empty.
--
-- EXAMPLES
--   Inspect.print(state)
--   Inspect.print(state, { ignore_keys = "debug" })
--   Inspect.print(state, { ignore_keys = { "debug", "_raw" } })
--
----------------------------------------------------------------
---
----------------------------------------------------------------
-- INSTALL / DISCOVERY NOTES
--
-- This module is installed locally at:
--   ~/.local/share/lua/inspector/init.lua
--
-- Runtime discovery:
--   The directory ~/.local/share/lua is added to LUA_PATH, so
--   `require("inspector")` works in any Lua runtime (lua, nvim, love).
--
-- LSP discovery:
--   Neovim's lua-language-server is told about this path via
--   `Lua.workspace.library = { [~/.local/share/lua] = true }`,
--   enabling diagnostics, completion, and jump-to-definition.
----------------------------------------------------------------

local Inspect               = {}

local Ignore                = require("inspector.ignore")
local Caller                = require("inspector.caller")
local Printer               = require("inspector.printer")
local Shape                 = require("inspector.shape")

local print_shape           = Shape.print_shape
local normalize_ignore_keys = Ignore.normalize_ignore_keys
local get_call_chain        = Caller.get_call_chain
local print_call_chain      = Caller.print_call_chain
local print_value           = Printer.print_value

----------------------------------------------------------------
-- PUBLIC API
----------------------------------------------------------------

--- Pretty-print any Lua value for inspection/debugging.
---
--- This function prints a fully expanded, colorized representation
--- of the given value to stdout. It is intended for interactive
--- debugging (REPL, Neovim, terminal output), not structured logging.
---
--- @param value any
---   The value to inspect. Typically a table, but may be any Lua type.
---
--- @param opts table|nil
---   Optional configuration table controlling print behavior.
---
---   Supported fields:
---
---   opts.ignore_keys : string | string[] | table<string, boolean>
---     Keys to suppress when printing tables.
---     This is useful for omitting large, noisy, or uninformative fields
---     (e.g. caches, raw buffers, debug state).
---
---     Accepted forms:
---       "debug"
---       { "debug", "_raw", "_internal" }
---       { debug = true, _raw = true }
---
---     Semantics:
---       - Key matching is exact (==)
---       - Ignoring applies at all nesting levels
---       - Only affects table keys, not values
---
---   opts.show_type : boolean (default: true)
---     Controls whether table headers include explicit type labels.
---
---     When true (default):
---       table {
---         key = value
---       }
---
---     When false:
---       {
---         key = value
---       }
---
---     This is useful when the structure is already obvious and you
---     want more compact output (e.g. deeply nested data).
---
---     ---   opts.show_caller : boolean (default: false)
---     When true, prints a single-line execution context banner
---     above the inspected value, showing where `Inspect.print`
---     was invoked from.
---
---     The banner is purely informational and does not affect
---     inspection behavior or output structure.
---
---     Format:
---       -- inspect @ <file>:<function>:<line> << <caller> << ...
---
---     Behavior:
---       - Captures a bounded call chain using Lua's debug API
---       - Displays file name (directory paths are stripped),
---         function name (best-effort), and line number
---       - The first entry represents the execution site where
---         `Inspect.print` was called
---       - Subsequent entries represent caller frames, ordered
---         outward from the execution site
---
---     Notes:
---       - Function names are best-effort and may appear as
---         "<local>" or "<chunk>" for anonymous functions or
---         top-level code, depending on Lua debug metadata
---       - The call chain is truncated to a small fixed depth
---         to keep output readable
---       - This option is intended for interactive debugging
---         and tracing, not for structured logging
---
---     Example output:
---       -- inspect @ read_file.lua:line_iterator:115
---         << main.lua:test:13
---         << main.lua:nest:21
---
--- @return nil
---
--- @usage
---   local Inspector = require("inspector")
---
---   Inspector.print(state)
---
---   Inspector.print(state, {
---     ignore_keys = { "debug", "_cache" },
---   })
---
--- @note
---   Output is written directly via print/io.write and includes
---   ANSI color codes. Consumers (terminal, Neovim, etc.) are
---   responsible for rendering or stripping ANSI as desired.
function Inspect.print(value, opts)
    if value == nil then
        return
    end

    opts = opts or {}
    opts.ignore_keys = normalize_ignore_keys(opts.ignore_keys)

    if opts.show_caller then
        local chain = get_call_chain(3, opts.caller_depth or 3)
        print_call_chain(chain)
    end

    if opts.shape_only then
        print_shape(value, 0, {}, opts, false)
        print("")
        return
    end

    print_value(value, 0, {}, opts, false, false)
    print("")
end

return Inspect
