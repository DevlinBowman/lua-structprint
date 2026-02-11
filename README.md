# lua-inspector

A dependency-free, ANSI-colorized Lua inspector for interactive debugging and data inspection

## Overview

lua-inspector pretty-prints arbitrary Lua values (tables, arrays, scalars) with:

    -    Stable key ordering
    -    Cycle detection
    -    Array detection (array[n])
    -    Optional shape-only structural view
    -    Optional call-site tracing
    -    ANSI color output
    -    Zero external dependencies


## Features

### Stable Key Ordering

Keys are sorted deterministically:
    1.    Scalar fields
    2.    Array-like tables
    3.    Map-like tables

Numeric keys are ordered numerically.
String keys are ordered lexicographically.

### Cycle Detection

Self-referencing tables are safely handled as:
```
<cycle>
```
to prevent infinit recursion

## Options

### Shape-Only Mode

Inspect structure without values:

```lua
Inspect.print(data, { shape_only = true })
```
Example:


```lua
table {
    users = array[10] {
        table {
            id = number,
            name = string
            }
        }
    }
```
Intended for validating schemas or understanding unknown data.

### Caller Context (Optional)

Prints execution context.

Use:

```lua
Inspect.print(value, { show_caller = true })
```

Output:

```lua
-- inspect @ main.lua:test:13 << main.lua::1
```

Uses Lua's debug.getinfo (best-effort names).

### Ignore Noisy Keys

Suppress large or irrelevant fields:

```lua
Inspect.print(state, {
ignore_keys = { "debug", "_cache" }
})
```

Use:

```lua
ignore_keys = "debug"
ignore_keys = { "debug", "_raw" }
ignore_keys = { debug = true, _raw = true }
```

Expect:
    -    Exact key match (==)
    -    Applies at all nesting levels
    -    Only suppresses table keys

## Installation

### Option 1 - Local Lua Path

Place at:

```sh
~/.local/share/lua/inspector/
```

Ensure ~/.local/share/lua is in LUA_PATH.

Then anywhere in your source code:

```
local Inspect = require("inspector")
```

### Option 2 - Drop into Project

Copy the inspector/ directory into your project and require it locally.

Usage

Basic:

``` lua
local Inspect = require("inspector")

Inspect.print(value)
```

With options:

```lua
Inspect.print(value, {
    ignore_keys = { "debug" },
    show_type   = true,
    show_caller = true,
    shape_only  = false,
})
```

## API

```lua
Inspect.print(value, opts)
```

Prints a formatted, colorized representation of value to stdout.

opts (all optional)

Option         Type                                 Default
ignore_keys    string | string[] | set-table        nil
show_type      boolean                              true
show_caller    boolean                              false
caller_depth   number                               3
shape_only     boolean                              false

Output uses ANSI escape codes. Rendering depends on terminal/editor support.

Design Goals
    -    No dependencies
    -    Safe for REPL debugging
    -    Deterministic output
    -    Clear structural introspection
    -    Suitable for large nested tables
    -    No logging framework assumptions

This module is intended for interactive inspection - not structured logging.
Think "printf catchall"


Script Responsibility:

printer.lua - recursive value rendering
shape.lua - structure-only rendering
ignore.lua - ignore key normalization
caller.lua - debug call chain inspection
helpers.lua - sorting and structural helpers
color.lua - ANSI color definitions

Notes
    -    Requires Lua with debug.getinfo for caller tracing.
    -    Safe to use in Neovim.
    -    Works without any third-party libraries.
