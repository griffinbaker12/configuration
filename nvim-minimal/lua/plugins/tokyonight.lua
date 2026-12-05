-- Tokyo Night, used by the tokyonight-* entries in :Theme (lua/user/theme.lua).
-- Loaded only when one of them is picked.
return {
	"folke/tokyonight.nvim",
	lazy = true,
	opts = {
		-- Comments are the only italic text: tokyonight also italicizes
		-- keywords by default, and some groups (e.g. markdown, LSP hints) are
		-- italic regardless of `styles`, so strip italic from everything else.
		styles = {
			comments = { italic = true },
			keywords = { italic = false },
			functions = {},
			variables = {},
		},
		on_highlights = function(hl)
			for name, spec in pairs(hl) do
				if type(spec) == "table" and spec.italic and not name:lower():find("comment") then
					spec.italic = nil
				end
			end
		end,
	},
}
