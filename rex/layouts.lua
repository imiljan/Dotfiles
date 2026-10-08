-- Temporary: tmux-style layout cycling (prefix+space).
-- To remove: delete this file and its require line in init.lua.

-- Cycle the focused tab through tmux's layouts (like tmux prefix+space):
-- even-horizontal, even-vertical, main-horizontal, main-vertical, tiled.
-- Panes keep their order; the layout is rebuilt by detaching every pane but
-- the first and placing them back one by one.
local layouts = { "even-horizontal", "even-vertical", "main-horizontal", "main-vertical", "tiled" }
local layout_index = {} -- window_id -> index into layouts of the last layout applied
local main_ratio = 0.6

local function collect_blocks(node, out)
	if node.block_id then
		out[#out + 1] = node.block_id
	elseif node.split then
		collect_blocks(node.split.before, out)
		collect_blocks(node.split.after, out)
	end
	return out
end

local function slice(list, from, to)
	local out = {}
	for i = from, math.min(to or #list, #list) do
		out[#out + 1] = list[i]
	end
	return out
end

-- Moves that split the space of blocks[1] (already placed) evenly among blocks.
local function chain(moves, blocks, direction)
	local n = #blocks
	for i = 2, n do
		moves[#moves + 1] = { blocks[i], blocks[i - 1], direction, 1 / (n - i + 2) }
	end
end

-- The moves that rebuild blocks into the named layout, given only blocks[1] is placed.
local function plan_layout(blocks, name)
	local moves = {}
	local rest = slice(blocks, 2)
	if name == "even-horizontal" then
		chain(moves, blocks, "horizontal")
	elseif name == "even-vertical" then
		chain(moves, blocks, "vertical")
	elseif name == "main-horizontal" then
		moves[1] = { blocks[2], blocks[1], "vertical", main_ratio }
		chain(moves, rest, "horizontal")
	elseif name == "main-vertical" then
		moves[1] = { blocks[2], blocks[1], "horizontal", main_ratio }
		chain(moves, rest, "vertical")
	elseif name == "tiled" then
		local cols = math.ceil(math.sqrt(#blocks))
		local leaders, rows = {}, {}
		for i = 1, #blocks, cols do
			leaders[#leaders + 1] = blocks[i]
			rows[#rows + 1] = slice(blocks, i, i + cols - 1)
		end
		chain(moves, leaders, "vertical")
		for _, row in ipairs(rows) do
			chain(moves, row, "horizontal")
		end
	end
	return moves
end

local function place(sid, block, anchor, direction, ratio)
	rex.call("session.move_block", {
		session_id = sid,
		block_id = block,
		anchor_block_id = anchor,
		direction = direction,
		ratio = ratio,
		side = "after",
	})
end

rex.action({
	name = "layout_next",
	title = "Next Layout",
	run = function(ctx)
		local sid = ctx.session_id
		if sid == nil then
			return
		end

		local view = rex.call("session.view", { session_id = sid })
		local window
		for _, w in ipairs(view.windows or {}) do
			if w.window_id == view.active_window_id then
				window = w
			end
		end
		if window == nil then
			return
		end

		local tiled
		for _, layer in ipairs(window.layers or {}) do
			if layer.kind == "tiled" then
				tiled = layer
			end
		end
		if tiled == nil or tiled.layout == nil then
			return
		end

		local blocks = collect_blocks(tiled.layout, {})
		if #blocks < 2 then
			return
		end

		local next_index = (layout_index[window.window_id] or 0) % #layouts + 1
		layout_index[window.window_id] = next_index

		local moves = plan_layout(blocks, layouts[next_index])

		for i = 2, #blocks do
			rex.call("session.detach_block", { session_id = sid, block_id = blocks[i] })
		end
		local placed = { [blocks[1]] = true }
		local ok, err = pcall(function()
			for _, m in ipairs(moves) do
				place(sid, m[1], m[2], m[3], m[4])
				placed[m[1]] = true
			end
		end)
		if not ok then
			-- Never leave panes detached: put any stragglers back beside the first pane.
			for i = 2, #blocks do
				if not placed[blocks[i]] then
					pcall(place, sid, blocks[i], blocks[1], "horizontal", 0.5)
				end
			end
			error(err, 0)
		end

		if window.focused_block_id then
			rex.call("session.focus_block", { session_id = sid, block_id = window.focused_block_id })
		end
		return layouts[next_index]
	end,
})

rex.bind("ctrl+a>space", "layout_next")
