-- Rex configuration (linked to ~/.config/rex/init.lua by `make dotfiles`).
-- Bind keys with rex.bind and remove default bindings with rex.unbind.
-- Check with `rex config check`; apply with `rex config reload`.
-- Reference: https://www.superlogical.com/rex/docs

-- Imported from Ghostty (config/ghostty/config).
rex.bind("cmd+h", "pane.focus.left")
rex.bind("shift+cmd+h", "pane.split.left")

-- General picker for shell scripts:
--   rex do pick --args '{"title":..,"items":[..],"multiple":false}' --json
-- prints the chosen id (a list of ids with multiple), or null when cancelled
-- or timed out. Items are strings or { id = .., subtitle = .. } tables.
-- Used by _pick in functions_gcp.
rex.action({
	name = "pick",
	title = "Pick from List…",
	args = { title = "string", items = "array", multiple = "boolean?" },
	run = function(ctx, args)
		local id = rex.ui.pick({ title = args.title, items = args.items, multiple = args.multiple })
		return id
	end,
})

-- New session that asks for its name first (instead of a random label such
-- as quiet-meadow). Bound to cmd+n (replaces session.new) and alt+cmd+n
-- (replaces session.new.on_host).
rex.action({
	name = "session_new_named",
	title = "New Named Session…",
	run = function(ctx, args)
		local name = rex.ui.input({ title = "New session", placeholder = "session name", confirm = "Create session" })
		if name == nil then return end -- cancelled or timed out
		name = name:match("^%s*(.-)%s*$")
		local res, err = rex.call("session.create", {
			label = name ~= "" and name or nil, -- empty: server picks a name
			initial_windows = { { layout = { block = { flavor = "com.superlogical.terminal.shell" } } } },
		})
		if not res then error(err) end
		rex.client.queue("session.select", { session_id = res.session_id }) -- switch the app to it
	end,
})
rex.bind("cmd+n", "session_new_named")
rex.bind("alt+cmd+n", "session_new_named")
