return {
	"sainnhe/sonokai",
	lazy = false,
	priority = 1000,
	config = function()
		vim.o.background = "dark"
		vim.g.sonokai_better_performance = 1
		-- Active tab label: black background, light text (sonokai makes it pink).
		vim.api.nvim_create_autocmd("ColorScheme", {
			pattern = "sonokai",
			callback = function()
				local palette = vim.fn["sonokai#get_palette"]("default", vim.g.sonokai_colors_override)
				vim.api.nvim_set_hl(0, "TabLineSel", { ctermfg = 250, ctermbg = 232, fg = palette.fg[1], bg = palette.black[1] })
			end,
		})
		-- Loads the variant last picked with :Theme (sonokai, 256-color, by default).
		require("user.theme").load()
	end,
}
