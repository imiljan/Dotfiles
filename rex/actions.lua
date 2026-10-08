-- Custom actions, bound to keys in keymaps.lua

-- Sessionizer picker (replaces tmux-sessionizer ctrl+f): floating fzf pane, closes on exit
rex.action({
	name = "sessionizer",
	title = "Sessionizer",
	run = function(ctx, args)
		local _, err = rex.session.new_layer({
			bounds = { x = 0.2, y = 0.15, w = 0.6, h = 0.7 },
			focus = true,
			layout = rex.layout.block({
				flavor = "com.superlogical.terminal.shell",
				-- Rex runs commands through the login environment, but not the
				-- interactive startup files where .zshrc adds ~/.local/bin.
				options = {
					command = { "/bin/zsh", "-ic", "exec rex-sessionizer" },
					shell = "none",
				},
			}),
		})
		if err ~= nil then
			error(err, 0)
		end
	end,
})

-- Jump to tab N within the current session only (like tmux prefix+N).
-- Selects the session's N-th window directly, so it works with both the Top
-- and Right toolbar layouts. Do nothing if tab N doesn't exist here.
rex.action({
	name = "session_tab_goto",
	title = "Go to Tab in Session",
	run = function(ctx, args)
		local sid, cid, index = ctx.session_id, ctx.client_id, args.index
		if sid == nil or cid == nil then
			return
		end

		local w = (rex.call("session.view", { session_id = sid }).windows or {})[index]
		if w == nil then
			return
		end

		rex.call("client.perform", {
			client_id = cid,
			action = "session.select",
			args = { session_id = sid, window_id = w.window_id },
			origin = "key",
		})
	end,
})

-- Go back to the previous session (like tmux prefix+L). Steps back through
-- focus history to the last pane outside this session, then shows that session.
rex.action({
	name = "session_last",
	title = "Last Session",
	run = function(ctx)
		local sid, cid = ctx.session_id, ctx.client_id
		if sid == nil or cid == nil then
			return
		end

		local r = rex.call("focus_history.reverse", { not_session_id = sid })
		if not (r and r.reversed) then
			return
		end

		rex.call("client.perform", {
			client_id = cid,
			action = "session.select",
			args = { session_id = r.session_id },
			origin = "key",
		})
	end,
})
