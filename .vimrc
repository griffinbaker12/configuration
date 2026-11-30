" Let Vim choose the regex engine; the old engine fails on unfinished Python f-strings.
set regexpengine=0
syntax on
let mapleader = " "
nnoremap <silent> <leader><leader> :source ~/.vimrc<CR>
let g:python_recommended_style = 0

" Plugins for stock Vim.
call plug#begin(expand('~/.vim/plugged'))
Plug 'mohvn/peachpuff-legacy'
Plug 'morhetz/gruvbox'
Plug 'sainnhe/sonokai'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'yegappan/lsp'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-surround'
let s:vimexplorer_dir = expand('~/fun/vimexplorer')
if isdirectory(s:vimexplorer_dir)
  let g:vimexplorer_show_hidden = 1
  call plug#(s:vimexplorer_dir)
endif
call plug#end()
execute 'source ' . fnameescape(fnamemodify(resolve(expand('<sfile>:p')), ':h') . '/vim/lsp.vim')
execute 'source ' . fnameescape(fnamemodify(resolve(expand('<sfile>:p')), ':h') . '/vim/go.vim')

" Git: mirror the Fugitive bindings from Neovim.
nnoremap <silent> <leader>gs :Git<CR>
nnoremap gu :diffget //2<CR>
nnoremap gh :diffget //3<CR>
augroup UserFugitiveConfig
  autocmd!
  autocmd FileType fugitive nnoremap <buffer> <silent> <leader>gp :Git push<CR>
  autocmd FileType fugitive nnoremap <buffer> <silent> <leader>gP :Git pull --rebase<CR>
  autocmd FileType fugitive nnoremap <buffer> <leader>gt :Git push -u origin<Space>
augroup END

" Fuzzy finding: files, open buffers, and project text (ripgrep).
let g:fzf_layout = { 'down': '~40%' }
let g:fzf_vim = { 'preview_window': [] }
nnoremap <silent> <leader>pf :Files<CR>
nnoremap <silent> <leader>pb :Buffers<CR>
nnoremap <leader>ps :Rg<Space>

"Use 24-bit (true-color) mode in Vim/Neovim when outside tmux.
"If you're using tmux version 2.2 or later, you can remove the outermost $TMUX check and use tmux's 24-bit color support
"(see < http://sunaku.github.io/tmux-24bit-color.html#usage > for more information.)
if (empty($TMUX) && getenv('TERM_PROGRAM') != 'Apple_Terminal')
  if (has("nvim"))
    "For Neovim 0.1.3 and 0.1.4 < https://github.com/neovim/neovim/pull/2198 >
    let $NVIM_TUI_ENABLE_TRUE_COLOR=1
  endif
  "For Neovim > 0.1.5 and Vim > patch 7.4.1799 < https://github.com/vim/vim/commit/61be73bb0f965a895bfb064ea3e55476ac175162 >
  "Based on Vim patch 7.4.1770 (`guicolors` option) < https://github.com/vim/vim/commit/8a633e3427b47286869aa4b96f2bfc1fe65b25cd >
  " < https://github.com/neovim/neovim/wiki/Following-HEAD#20160511 >
  if (has("termguicolors"))
    set termguicolors
  endif
endif

set backspace=indent,eol,start
set noswapfile
set mouse=a
set enc=utf-8
set rnu
set fenc=utf-8
set background=dark
set termencoding=utf-8
set nocompatible
set autoindent
set smartindent
set tabstop=2
set shiftwidth=2
set softtabstop=2
set expandtab
set ai
set number
set nowrap
set showmatch
set comments=sl:/*,mb:\ *,elx:\ */
set incsearch

" Move selected lines and keep them selected, matching the Neovim config.
xnoremap <silent> J :move '>+1<CR>gv=gv
xnoremap <silent> K :move '<-2<CR>gv=gv

" Keep the cursor centered after half-page scrolling and search jumps.
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv
inoremap jk <Esc>
if isdirectory(s:vimexplorer_dir)
  nnoremap <silent> - :VimExplorer<CR>
else
  nnoremap - :Ex<CR>
endif
set noruler
set hlsearch
set shortmess-=S

" Reset the terminal's saved colors after returning to the main screen for :!.
if &t_te =~# '1049l' && &t_te[-4:] !=# "\<Esc>[0m"
  let &t_te .= "\<Esc>[0m"
endif

filetype indent on

let g:netrw_banner = 0
let g:netrw_liststyle = 3

augroup PythonIndent
  autocmd!
  autocmd FileType python setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab nosmartindent
augroup END

" Use two-column indentation even when a filetype plugin recommends another width.
" Preserve each filetype's choice of real tabs versus spaces (Go, Makefiles, etc.).
augroup UserIndentWidth
  autocmd!
  autocmd FileType * setlocal tabstop=2 shiftwidth=2 softtabstop=2
augroup END

" Delete without replacing the yank/delete registers (matches Neovim).
nnoremap <leader>d "_d
xnoremap <leader>d "_d

nnoremap <leader>y "+y
nnoremap <leader>yY "+y$
vnoremap <Space>y "+y
nnoremap <silent> <leader>yA :<C-u>%yank +<CR>
function! s:MakeExecutable() abort
  let l:path = expand('%:p')
  if &buftype !=# '' || !filereadable(l:path)
    echoerr 'Save the file before making it executable.'
    return
  endif
  let l:buffer = bufnr()
  execute 'checktime ' . l:buffer
  let l:edited = &modified
  let l:contents = l:edited ? readblob(l:path) : 0
  let l:permissions = getfperm(l:path)
  let l:output = system('/bin/chmod +x ' . shellescape(l:path) . ' 2>&1')
  if v:shell_error
    echoerr trim(l:output)
    return
  endif
  if getfperm(l:path) !=# l:permissions
    " Refresh Vim's cached file mode without reloading unsaved edits.
    let l:unchanged = !l:edited || (filereadable(l:path) && readblob(l:path) == l:contents)
    if l:unchanged
      augroup StockVimChmod
        autocmd FileChangedShell <buffer> let v:fcs_choice = index(['mode', 'conflict'], v:fcs_reason) >= 0 ? '' : 'ask'
      augroup END
    endif
    try
      execute 'checktime ' . l:buffer
    finally
      if l:unchanged
        autocmd! StockVimChmod FileChangedShell <buffer>
      endif
    endtry
  endif
  echomsg 'Executable: ' . expand('%:t')
endfunction
nnoremap <silent> <leader>x :<C-u>call <SID>MakeExecutable()<CR>
nnoremap <space>cs :nohlsearch<CR>
noremap H ^
noremap L g_
nnoremap Y y$

" Briefly highlight yanked text using Vim's bundled package.
let g:hlyank_duration = 100
packadd hlyank

" Enable Vim's bundled comment toggles (gcc and visual gc).
packadd comment

" Split windows (Space is the leader).
set splitright splitbelow
nnoremap <silent> <leader>sv :vsplit<CR>
nnoremap <silent> <leader>sh :split<CR>
nnoremap <silent> <leader>se <C-w>=
nnoremap <silent> <leader>sx :close<CR>
nnoremap <silent> <leader>sr <C-w>L
nnoremap <silent> <leader>sb <C-w>J

" what is this???
" Toggle the current split's size, keeping a separate saved layout per tab.
function! s:ToggleSplitZoom() abort
  let l:windows = gettabinfo(tabpagenr())[0].windows
  if exists('t:split_zoom_restore') && get(t:, 'split_zoom_windows', []) == l:windows
    execute t:split_zoom_restore
    unlet t:split_zoom_restore t:split_zoom_windows
  else
    let t:split_zoom_restore = winrestcmd()
    let t:split_zoom_windows = l:windows
    wincmd _
    wincmd |
  endif
endfunction
nnoremap <silent> <leader>mm :call <SID>ToggleSplitZoom()<CR>

" Tabs: open, next, previous, close, and open the current buffer in a new tab.
nnoremap <silent> <leader>to :tabnew<CR>
nnoremap <silent> <leader>tn :tabnext<CR>
nnoremap <silent> <leader>tp :tabprevious<CR>
nnoremap <silent> <leader>tx :tabclose<CR>
nnoremap <silent> <leader>tf :tab split<CR>

" Keep Escape responsive while recognizing terminal Option-key sequences.
set ttimeout
set ttimeoutlen=10

" Option/Alt + hjkl moves between Vim splits, then tmux panes at the edge.
let s:tmux_directions = {'h': 'L', 'j': 'D', 'k': 'U', 'l': 'R'}

function! s:NavigateSplit(direction) abort
  if winnr(a:direction) != winnr()
    execute 'wincmd ' . a:direction
  elseif !empty($TMUX) && !empty($TMUX_PANE)
    let l:pane = shellescape($TMUX_PANE)
    let l:zoomed = trim(system('tmux display-message -p -t ' . l:pane . ' "#{window_zoomed_flag}"'))
    if v:shell_error == 0 && l:zoomed ==# '0'
      call system('tmux select-pane -t ' . l:pane . ' -' . s:tmux_directions[a:direction])
    endif
  endif
endfunction

" Terminal.app: Settings > Profiles > Keyboard > Use Option as Meta key.
if !has('gui_running') && !has('nvim')
  for s:key in ['h', 'j', 'k', 'l']
    execute "set <M-" . s:key . ">=\e" . s:key
  endfor
endif
nnoremap <silent> <M-h> :<C-u>call <SID>NavigateSplit('h')<CR>
nnoremap <silent> <M-j> :<C-u>call <SID>NavigateSplit('j')<CR>
nnoremap <silent> <M-k> :<C-u>call <SID>NavigateSplit('k')<CR>
nnoremap <silent> <M-l> :<C-u>call <SID>NavigateSplit('l')<CR>

" US Mac keyboard fallback when Terminal's Option-as-Meta setting is off.
nnoremap <silent> ˙ :<C-u>call <SID>NavigateSplit('h')<CR>
nnoremap <silent> ∆ :<C-u>call <SID>NavigateSplit('j')<CR>
nnoremap <silent> ˚ :<C-u>call <SID>NavigateSplit('k')<CR>
nnoremap <silent> ¬ :<C-u>call <SID>NavigateSplit('l')<CR>

" :Theme selects and saves Peachpuff or a Gruvbox contrast variant.
execute 'source ' . fnameescape(fnamemodify(resolve(expand('<sfile>:p')), ':h') . '/vim/theme.vim')

" Use the status-line colors for the native Vim window toolbar.
augroup StockVimWindowBar
  autocmd!
  autocmd ColorScheme * highlight! link ToolbarLine StatusLine
  autocmd ColorScheme * highlight! link ToolbarButton StatusLine
augroup END
highlight! link ToolbarLine StatusLine
highlight! link ToolbarButton StatusLine

" Match Neovim's tab labels, including duplicate filenames.
execute 'source ' . fnameescape(fnamemodify(resolve(expand('<sfile>:p')), ':h') . '/vim/tabline.vim')

" Show the current file's diagnostics even when only one window is open.
set laststatus=2
let &statusline = '%f %h%m%r%=%{StockVimDiagnosticCounts()} '

" Repaint after Terminal.app zoom or a tmux pane resize; keep long lines clipped.
augroup StockVimResize
  autocmd!
  autocmd VimResized * redraw!
augroup END
