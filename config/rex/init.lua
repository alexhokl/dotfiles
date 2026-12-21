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

-- New sessions that ask for their name first (instead of a random label such
-- as quiet-meadow). cmd+n replaces session.new; alt+cmd+n replaces
-- session.new.on_host and asks for the host first.

-- Asks for a name, creates the session with a shell on server srv (rex or
-- rex.server(label)) and switches the app to it.
local function new_named_session(srv, where)
	local name = rex.ui.input({
		title = "New session" .. (where and (" on " .. where) or ""),
		placeholder = "session name",
		confirm = "Create session",
	})
	if name == nil then return end -- cancelled or timed out
	name = name:match("^%s*(.-)%s*$")
	local res, err = srv.call("session.create", {
		label = name ~= "" and name or nil, -- empty: server picks a name
		initial_windows = { { layout = { block = { flavor = "com.superlogical.terminal.shell" } } } },
	})
	if not res then error(err) end
	-- The app attaches to a new session a moment after it is created, and
	-- ignores session.select until then. Config actions have no rex.sleep, so
	-- poll with the sleep command, for at most 3 seconds.
	local app
	for _ = 1, 30 do
		local r = srv.session.list_clients({ session_id = res.session_id })
		if r and r.clients and #r.clients > 0 then
			app = r.clients[1].client_id
			break
		end
		rex.exec({ "sleep", "0.1" })
	end
	if srv == rex then
		rex.client.queue("session.select", { session_id = res.session_id }) -- switch the app to it
	elseif app then
		-- The app looks up a session on the server that asks it, so a session
		-- on another host has to be selected through that host.
		local ok, perr = srv.call("client.perform", {
			client_id = app,
			action = "session.select",
			args = { session_id = res.session_id },
		})
		if not ok and perr then error(perr) end
	end
end

rex.action({
	name = "session_new_named",
	title = "New Named Session…",
	run = function(ctx, args)
		new_named_session(rex)
	end,
})

rex.action({
	name = "session_new_named_on_host",
	title = "New Named Session on Host…",
	run = function(ctx, args)
		local items = { { id = "@local", title = "This Mac" } }
		for _, label in ipairs(rex.servers()) do
			table.insert(items, { id = label, title = label })
		end
		local host = rex.ui.pick({ title = "New session on host", items = items })
		if host == nil then return end
		if host == "@local" then
			new_named_session(rex)
		else
			new_named_session(rex.server(host), host)
		end
	end,
})

rex.bind("cmd+n", "session_new_named")
rex.bind("alt+cmd+n", "session_new_named_on_host")
