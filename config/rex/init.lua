-- Rex configuration (linked to ~/.config/rex/init.lua by `make dotfiles`).
-- Bind keys with rex.bind and remove default bindings with rex.unbind.
-- Check with `rex config check`; apply with `rex config reload`.
-- Reference: https://www.superlogical.com/rex/docs

-- Imported from Ghostty (config/ghostty/config).
rex.bind("cmd+h", "pane.focus.left")
rex.bind("shift+cmd+h", "pane.split.left")
rex.bind("ctrl+cmd+h", "pane.move.left") -- swap with the pane on the left
rex.bind("ctrl+cmd+l", "pane.move.right") -- swap with the pane on the right
rex.bind("ctrl+cmd+k", "pane.move.up") -- swap with the pane above
rex.bind("ctrl+cmd+j", "pane.move.down") -- swap with the pane below
rex.bind("ctrl+cmd+t", "pane.move_to_tab") -- choose the tab to move the pane to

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
-- as quiet-meadow). cmd+n (default session.new) and alt+cmd+n (default
-- session.new.on_host) both ask for the host first, then the name.
-- session_new_named (this Mac only) has no key.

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

rex.bind("cmd+n", "session_new_named_on_host")
rex.bind("alt+cmd+n", "session_new_named_on_host")

-- New tabs that ask for their name first. cmd+t replaces client.tab.new.

-- file:///Users/a/b%20c -> /Users/a/b c (OSC 7 reports a URL; others a path).
local function pwd_to_path(pwd)
	if pwd == nil or pwd == "" then return nil end
	local path = pwd:match("^file://[^/]*(/.*)$") or pwd
	return (path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

rex.action({
	name = "tab_new_named",
	title = "New Named Tab…",
	run = function(ctx, args)
		if not ctx.session_id then error("no session to open the tab in") end
		local name = rex.ui.input({
			title = "New tab",
			placeholder = "tab name",
			confirm = "Create tab",
		})
		if name == nil then return end -- cancelled or timed out
		name = name:match("^%s*(.-)%s*$")
		-- Start in the focused pane's directory: the one its shell reported
		-- (OSC 7), else that of its foreground process (bash reports none).
		local cwd
		if ctx.block_id then
			local target = { session_id = ctx.session_id, block_id = ctx.block_id, args = {} }
			local r = rex.call("com.superlogical.terminal.pwd", target)
			cwd = r and pwd_to_path(r.pwd)
			if not cwd then
				local p = rex.call("com.superlogical.terminal.process", target)
				cwd = p and p.foreground and p.foreground.cwd
			end
		end
		local res, err = rex.call("session.new_window", {
			session_id = ctx.session_id,
			focus = true,
			window_label = name ~= "" and name or nil, -- empty: default label
			layout = { block = {
				flavor = "com.superlogical.terminal.shell",
				options = cwd and { cwd = cwd } or nil,
			} },
		})
		if not res then error(err) end
		-- The server makes the window active, but the app keeps showing its
		-- current tab until asked to show the new one. It ignores the request
		-- until it has received the new window, a moment after it is created,
		-- and there is no event to wait for, so wait 0.3 seconds first.
		rex.exec({ "sleep", "0.3" })
		rex.client.queue("session.select", {
			session_id = ctx.session_id,
			window_id = res.window_id,
		})
	end,
})

rex.bind("cmd+t", "tab_new_named")
