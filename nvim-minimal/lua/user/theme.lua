-- :Theme -- pick a colorscheme variant; the choice is saved and used on every
-- start. No argument opens a picker; :Theme sonokai-truecolor switches directly.
--
-- To add a variant, add an entry to M.themes:
--   name          what you type / pick
--   description   shown next to the name in the picker
--   colorscheme   passed to :colorscheme
--   termguicolors enables RGB output for the selected palette
--   globals       vim.g values set before loading, e.g. { sonokai_style = "atlantis" }
--   background    "light" for light themes (default "dark")
--   kitty_palette palette name in bin/vim_theme.py, synced to Kitty and tmux
local M = {}

M.themes = {
	{
		name = "sonokai",
		indexed = true,
		kitty_palette = "sonokai-256",
		description = "Vim 256-color palette, rendered with exact RGB values",
		colorscheme = "sonokai",
		termguicolors = true,
		globals = { sonokai_style = "default" },
	},
	{
		name = "sonokai-256-default-bg",
		kitty_palette = "sonokai-256-default-bg",
		indexed = true,
		default_background = true,
		description = "Muted 256-color palette with Sonokai's default background",
		colorscheme = "sonokai",
		termguicolors = true,
		globals = { sonokai_style = "default" },
	},
	{
		name = "sonokai-truecolor",
		kitty_palette = "sonokai",
		description = "exact hex colors from sonokai (termguicolors on)",
		colorscheme = "sonokai",
		termguicolors = true,
		globals = { sonokai_style = "default" },
	},
	-- Tokyo Night (lua/plugins/tokyonight.lua); italic comments only.
	{
		name = "tokyonight-storm",
		kitty_palette = "tokyonight-storm",
		description = "Tokyo Night, storm (blue-grey background)",
		colorscheme = "tokyonight-storm",
		termguicolors = true,
	},
	{
		name = "tokyonight-night",
		kitty_palette = "tokyonight-night",
		description = "Tokyo Night, night (darkest background)",
		colorscheme = "tokyonight-night",
		termguicolors = true,
	},
	{
		name = "tokyonight-moon",
		kitty_palette = "tokyonight-moon",
		description = "Tokyo Night, moon (softer, more purple)",
		colorscheme = "tokyonight-moon",
		termguicolors = true,
	},
	{
		name = "tokyonight-day",
		kitty_palette = "tokyonight-day",
		description = "Tokyo Night, day (light)",
		colorscheme = "tokyonight-day",
		termguicolors = true,
		background = "light",
	},
}

local state_file = vim.fn.stdpath("state") .. "/theme"

local config_dir = vim.uv.fs_realpath(vim.fn.stdpath("config"))
local dotfiles = config_dir and vim.fs.dirname(config_dir)
if not dotfiles or vim.fn.filereadable(dotfiles .. "/bin/vim_theme.py") == 0 then
	dotfiles = vim.fn.expand("~/dotfiles")
end
-- Share Vim's theme names, which are also the terminal palette names.
local shared_state_file = vim.g.stock_vim_theme_state_file or dotfiles .. "/vim/theme.txt"

local function find(name)
	for _, theme in ipairs(M.themes) do
		if theme.name:lower() == name:lower() then
			return theme
		end
	end
end

local function read_choice(path)
	local ok, lines = pcall(vim.fn.readfile, path, "", 1)
	return ok and lines[1] or nil
end

local function saved()
	local shared = read_choice(shared_state_file)
	for _, theme in ipairs(M.themes) do
		if theme.kitty_palette == shared then
			return theme
		end
	end
	-- Keep the last Neovim choice if Vim is using a Vim-only theme.
	local previous = read_choice(state_file)
	return previous and find(previous) or M.themes[1]
end

local function apply(theme)
	for key, value in pairs(theme.globals or {}) do
		vim.g[key] = value
	end
	local overrides = {}
	if theme.indexed then
		-- Resolve Sonokai's xterm indices here so Kitty palette overrides cannot recolor them.
		local levels = { 0, 95, 135, 175, 215, 255 }
		for name, pair in pairs(vim.fn["sonokai#get_palette"]("default", vim.empty_dict())) do
			local index = tonumber(pair[2])
			if index and index >= 16 and (name ~= "bg0" or not theme.default_background) then
				local rgb
				if index >= 232 then
					local grey = 8 + 10 * (index - 232)
					rgb = string.format("#%02x%02x%02x", grey, grey, grey)
				else
					local n = index - 16
					rgb = string.format("#%02x%02x%02x", levels[1 + math.floor(n / 36)],
						levels[1 + math.floor(n / 6) % 6], levels[1 + n % 6])
				end
				overrides[name] = { rgb, pair[2] }
			end
		end
	end
	vim.g.sonokai_colors_override = next(overrides) and overrides or vim.empty_dict()
	vim.o.termguicolors = theme.termguicolors
	-- tokyonight-day switches to light; set it back for every other theme.
	vim.o.background = theme.background or "dark"
	vim.cmd.colorscheme(theme.colorscheme)
	M.current = theme.name
end

local function sync_kitty(theme)
	local script = dotfiles .. "/bin/vim_theme.py"
	local ok, result = pcall(function()
		return vim.system({ "python3", script, "--kitty-only", theme.kitty_palette }, { text = true }):wait()
	end)
	if not ok or result.code ~= 0 then
		local detail = ok and vim.trim(result.stderr or "") or tostring(result)
		vim.notify("Kitty theme could not be updated: " .. detail, vim.log.levels.WARN)
	end
end

-- Called from the colorscheme plugin on startup and by :ResetConfig.
function M.load(sync)
	local theme = saved()
	apply(theme)
	if sync then
		sync_kitty(theme)
	end
end

local function switch(theme)
	apply(theme)
	local pending = shared_state_file .. "." .. vim.fn.getpid() .. ".tmp"
	local ok, err = pcall(function()
		vim.fn.mkdir(vim.fs.dirname(shared_state_file), "p")
		assert(vim.fn.writefile({ theme.kitty_palette }, pending) == 0, "could not write theme")
		assert(vim.uv.fs_rename(pending, shared_state_file))
	end)
	if not ok then
		vim.uv.fs_unlink(pending)
		vim.notify("Could not share theme with Vim: " .. tostring(err), vim.log.levels.WARN)
	end
	vim.fn.mkdir(vim.fs.dirname(state_file), "p")
	vim.fn.writefile({ theme.name }, state_file)
	sync_kitty(theme)
	vim.notify("Theme: " .. theme.name)
end

function M.setup()
	vim.api.nvim_create_autocmd("UIEnter", {
		group = vim.api.nvim_create_augroup("UserThemeSync", { clear = true }),
		once = true,
		callback = function()
			vim.schedule(function()
				local theme = M.current and find(M.current)
				if theme then
					sync_kitty(theme)
				end
			end)
		end,
	})
	vim.api.nvim_create_user_command("Theme", function(opts)
		local arg = vim.trim(opts.args)
		if arg == "" then
			vim.ui.select(M.themes, {
				prompt = "Theme",
				format_item = function(theme)
					local mark = theme.name == M.current and "  (current)" or ""
					return theme.name .. "  " .. theme.description .. mark
				end,
			}, function(choice)
				if choice then
					switch(choice)
				end
			end)
			return
		end
		local theme = find(arg)
		if not theme then
			local names = vim.tbl_map(function(t)
				return t.name
			end, M.themes)
			return vim.notify("Theme: pick one of " .. table.concat(names, ", "), vim.log.levels.ERROR)
		end
		switch(theme)
	end, {
		nargs = "?",
		desc = "Switch colorscheme variant",
		complete = function(lead)
			local names = {}
			for _, theme in ipairs(M.themes) do
				if theme.name:lower():find(lead:lower(), 1, true) == 1 then
					table.insert(names, theme.name)
				end
			end
			return names
		end,
	})
end

return M
