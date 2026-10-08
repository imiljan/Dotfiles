-- Key bindings, migrated from tmux (prefix ctrl+a)

rex.bind("ctrl+a>r", "client.config.reload")

-- Repeat mode: resize panes with arrows until enter/escape
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

-- Splits and tabs
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>z", "pane.zoom") -- toggle zoom on focused pane
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>[", "pane.copy_mode.enter")

-- Sessions
rex.bind("ctrl+a>shift+4", "session.rename")
rex.bind("ctrl+a>shift+l", "session_last") -- back to previous session

-- Tab switching (like tmux prefix+n)
for i = 1, 9 do
	rex.bind("ctrl+a>" .. i, "session_tab_goto", { index = i })
end

-- Resize
rex.bind("ctrl+a>left", "pane.resize", { amount = 10, direction = "left" })
rex.bind("ctrl+a>right", "pane.resize", { amount = 10, direction = "right" })
rex.bind("ctrl+a>up", "pane.resize", { amount = 10, direction = "up" })
rex.bind("ctrl+a>down", "pane.resize", { amount = 10, direction = "down" })

rex.bind("repeat/left", "pane.resize", { amount = 10, direction = "left" })
rex.bind("repeat/right", "pane.resize", { amount = 10, direction = "right" })
rex.bind("repeat/up", "pane.resize", { amount = 10, direction = "up" })
rex.bind("repeat/down", "pane.resize", { amount = 10, direction = "down" })

-- Focus (vim directions)
-- rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
-- rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
-- rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
-- rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

-- Pickers
rex.bind("ctrl+f", "sessionizer")
rex.bind("ctrl+a>w", "session.switch") -- same as cmd+k (session picker)
