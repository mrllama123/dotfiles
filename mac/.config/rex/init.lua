-- Migrated from Zellij keybinds with clear-defaults=true.
-- Zellij's normal mode is represented by no active Rex mode.

rex.mode("locked", { exclusive = true })
rex.mode("pane", { exclusive = true })
rex.mode("tab", { exclusive = true })
rex.mode("resize", { exclusive = true })
rex.mode("move", { exclusive = true })
rex.mode("scroll", { exclusive = true })
rex.mode("search", { exclusive = true })
rex.mode("session", { exclusive = true })
-- rex.mode("tmux", { exclusive = true })

rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

local function bind_in(modes, key, action, args)
  rex.bind(key, action, args)
  for _, mode in ipairs(modes) do
    rex.bind(mode .. "/" .. key, action, args)
  end
end

local function bind_modes(modes, key, action, args)
  for _, mode in ipairs(modes) do
    rex.bind(mode .. "/" .. key, action, args)
  end
end

local all_modes = { "locked", "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }
local unlocked_modes = { "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }
local no_scroll_modes = { "locked", "pane", "tab", "resize", "move", "search", "session", "tmux" }

-- Enter key modes (shared_except bindings); Rex's normal mode has no name.
rex.bind("ctrl+g", "client.mode.enter", { name = "locked" })
-- bind_modes(unlocked_modes, "ctrl+g", "client.mode.enter", { name = "locked" })
rex.bind("locked/ctrl+g", "client.mode.exit_all")

rex.bind("ctrl+h", "client.mode.enter", { name = "move" })
-- bind_modes({ "pane", "tab", "resize", "scroll", "search", "session", "tmux" }, "ctrl+h", "client.mode.enter", { name = "move" })
rex.bind("move/ctrl+h", "client.mode.exit_all")

rex.bind("ctrl+o", "client.mode.enter", { name = "session" })
bind_modes({ "pane", "tab", "resize", "move", "scroll", "search", "tmux" }, "ctrl+o", "client.mode.enter", { name = "session" })
rex.bind("session/ctrl+o", "client.mode.exit_all")

rex.bind("ctrl+s", "client.mode.enter", { name = "scroll" })
-- bind_modes({ "pane", "tab", "resize", "move", "search", "session", "tmux" }, "ctrl+s", "client.mode.enter", { name = "scroll" })
rex.bind("scroll/ctrl+s", "client.mode.exit_all")

-- rex.bind("ctrl+b", "client.mode.enter", { name = "tmux" })
-- bind_modes({ "pane", "tab", "resize", "move", "session" }, "ctrl+b", "client.mode.enter", { name = "tmux" })

rex.bind("ctrl+t", "client.mode.enter", { name = "tab" })
-- bind_modes({ "pane", "resize", "move", "scroll", "search", "session", "tmux" }, "ctrl+t", "client.mode.enter", { name = "tab" })
rex.bind("tab/ctrl+t", "client.mode.exit_all")

rex.bind("ctrl+p", "client.mode.enter", { name = "pane" })
-- bind_modes({ "tab", "resize", "move", "scroll", "search", "session", "tmux" }, "ctrl+p", "client.mode.enter", { name = "pane" })
rex.bind("pane/ctrl+p", "client.mode.exit_all")

rex.bind("ctrl+n", "client.mode.enter", { name = "resize" })
-- bind_modes({ "pane", "tab", "move", "scroll", "search", "session", "tmux" }, "ctrl+n", "client.mode.enter", { name = "resize" })
rex.bind("resize/ctrl+n", "client.mode.exit_all")

-- Zellij shared mode navigation: MoveFocusOrTab maps to pane.focus; Rex does not
-- switch tabs when focus reaches an edge.
local directions = {
  { key = "left", direction = "left" },
  { key = "down", direction = "down" },
  { key = "up", direction = "up" },
  { key = "right", direction = "right" },
  { key = "h", direction = "left" },
  { key = "j", direction = "down" },
  { key = "k", direction = "up" },
  { key = "l", direction = "right" },
}
for _, item in ipairs(directions) do
  bind_in(no_scroll_modes, "alt+" .. item.key, "pane.focus", { direction = item.direction })
end

-- Zellij shared pane resizing without an explicit direction.
-- Its Increase/Decrease actions have no direction and are intentionally not mapped.

-- locked mode
rex.bind("locked/alt+n", "pane.split.auto")

-- pane mode
for _, item in ipairs({
  { key = "left", direction = "left" },
  { key = "down", direction = "down" },
  { key = "up", direction = "up" },
  { key = "right", direction = "right" },
  { key = "h", direction = "left" },
  { key = "j", direction = "down" },
  { key = "k", direction = "up" },
  { key = "l", direction = "right" },
}) do
  rex.bind("pane/" .. item.key, "pane.focus", { direction = item.direction })
end
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })

-- tab mode
rex.bind("tab/left", "client.tab.previous")
rex.bind("tab/up", "client.tab.previous")
rex.bind("tab/down", "client.tab.next")
rex.bind("tab/right", "client.tab.next")
rex.bind("tab/h", "client.tab.previous")
rex.bind("tab/k", "client.tab.previous")
rex.bind("tab/j", "client.tab.next")
rex.bind("tab/l", "client.tab.next")
for index = 1, 9 do
  rex.bind("tab/" .. index, "then_normal", { action = "client.tab.goto", args = { index = index } })
end
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })

-- resize mode: only directional increases have a direct Rex equivalent.
for _, item in ipairs({
  { key = "left", direction = "left" },
  { key = "down", direction = "down" },
  { key = "up", direction = "up" },
  { key = "right", direction = "right" },
  { key = "h", direction = "left" },
  { key = "j", direction = "down" },
  { key = "k", direction = "up" },
  { key = "l", direction = "right" },
}) do
  rex.bind("resize/" .. item.key, "pane.resize", { direction = item.direction })
end

-- move mode
for _, item in ipairs({
  { key = "left", direction = "left" },
  { key = "down", direction = "down" },
  { key = "up", direction = "up" },
  { key = "right", direction = "right" },
  { key = "h", direction = "left" },
  { key = "j", direction = "down" },
  { key = "k", direction = "up" },
  { key = "l", direction = "right" },
}) do
  rex.bind("move/" .. item.key, "pane.move", { direction = item.direction })
end

-- scroll mode: directional focus bindings whose Zellij actions are represented by pane.focus.
for _, item in ipairs(directions) do
  rex.bind("scroll/alt+" .. item.key, "then_normal", { action = "pane.focus", args = { direction = item.direction } })
end

-- Session and search modes contain no additional directly equivalent operations.

-- Shared bindings also applied in every mode, including locked and scroll.
for _, mode in ipairs(all_modes) do
  rex.bind(mode .. "/alt+i", "client.tab.move", { direction = "backward" })
  rex.bind(mode .. "/alt+o", "client.tab.move", { direction = "forward" })
end
rex.bind("alt+i", "client.tab.move", { direction = "backward" })
rex.bind("alt+o", "client.tab.move", { direction = "forward" })

-- Shared pane/tmux close action returns to normal mode.
rex.bind("pane/x", "then_normal", { action = "pane.close" })
-- rex.bind("tmux/x", "then_normal", { action = "pane.close" })

-- Shared mode exit keys.
for _, mode in ipairs({ "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }) do
  rex.bind(mode .. "/enter", "client.mode.exit_all")
  rex.bind(mode .. "/esc", "client.mode.exit_all")
end

-- tmux mode
-- for _, item in ipairs({
--   { key = "left", direction = "left" },
--   { key = "down", direction = "down" },
--   { key = "up", direction = "up" },
--   { key = "right", direction = "right" },
--   { key = "h", direction = "left" },
--   { key = "j", direction = "down" },
--   { key = "k", direction = "up" },
--   { key = "l", direction = "right" },
-- }) do
--   rex.bind("tmux/" .. item.key, "then_normal", { action = "pane.focus", args = { direction = item.direction } })
-- end
-- rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
-- rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
-- rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
-- rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
-- rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
-- rex.bind("tmux/o", "pane.focus_next")
-- rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })
-- rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })
