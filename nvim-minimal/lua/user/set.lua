-- Block cursor in every mode, never blinking (blinkon0).
vim.opt.guicursor = "a:block-blinkon0"

vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4

vim.opt.showmode = false

vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.wrap = false

vim.opt.smartindent = true

vim.opt.swapfile = false
vim.opt.backup = false

vim.opt.hlsearch = true
vim.opt.incsearch = true

-- Both Sonokai variants supply explicit RGB values.
vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.backspace = "indent,eol,start"

vim.opt.cursorline = true

vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25

vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"

-- :grep runs rg and fills the quickfix list. Without nvim's default -uu, so it
-- skips .gitignored files and hidden dirs (node_modules, .venv, .claude/worktrees).
vim.opt.grepprg = "rg --vimgrep --smart-case"
vim.opt.grepformat = "%f:%l:%c:%m"

-- Open the quickfix window whenever :grep (or :vimgrep, :make, ...) fills it,
-- instead of leaving the results hidden until :copen.
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
	group = vim.api.nvim_create_augroup("OpenQuickfixAfterGrep", { clear = true }),
	pattern = "[^l]*",
	callback = function()
		vim.cmd("redraw! | cwindow")
	end,
})

-- :Cfilter / :Lfilter ship with nvim but are off until loaded. :Cfilter pat
-- keeps matching quickfix entries, :Cfilter! pat drops them (each makes a new
-- list, so :colder gets the unfiltered one back).
vim.cmd.packadd("cfilter")
