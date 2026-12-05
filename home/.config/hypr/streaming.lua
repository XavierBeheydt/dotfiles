-- Copyright (c) 2026 Xavier Beheydt <xavier.beheydt@gmail.com>

-----------------------------------------------
---- STREAMING (virtual "stream" output) ----
-----------------------------------------------

-- The output itself is created on demand by `hypr-stream up`
-- (hyprctl output create headless stream); these rules only describe it
-- for when it appears. See docs/game-streaming.md.

-- Default mode: Steam Deck LCD native. `hypr-stream up|mode` overrides it.
-- Placed far off to the right so the cursor can't wander onto it and no
-- real monitor's layout is affected.
hl.monitor({
    output   = "stream",
    mode     = "1280x800@60",
    position = "10000x0",
    scale    = 1.0,
})

-- Named workspace living on the virtual output: send windows there with
-- the usual move binds, or `hyprctl dispatch 'hl.dsp.window.move({ workspace = "name:stream" })'`.
hl.workspace_rule({
    workspace = "name:stream",
    monitor   = "stream",
    default   = true,
})
