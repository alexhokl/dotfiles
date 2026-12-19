-- Rex configuration (linked to ~/.config/rex/init.lua by `make dotfiles`).
-- Bind keys with rex.bind and remove default bindings with rex.unbind.
-- Check with `rex config check`; apply with `rex config reload`.
-- Reference: https://www.superlogical.com/rex/docs

-- Imported from Ghostty (config/ghostty/config).
rex.bind("cmd+h", "pane.focus.left")
rex.bind("shift+cmd+h", "pane.split.left")

-- General picker for shell scripts: `rex do pick --args '{"title":..,"items":[..]}' --json`
-- prints the chosen id, or null when cancelled or timed out.
-- Used by _pick in functions_gcp.
rex.action({
	name = "pick",
	title = "Pick from List…",
	args = { title = "string", items = "array" },
	run = function(ctx, args)
		local id = rex.ui.pick({ title = args.title, items = args.items })
		return id
	end,
})
