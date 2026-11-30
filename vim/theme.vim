" Theme commands; terminal integration lives in bin/vim_theme.py.
let s:root = fnamemodify(resolve(expand('<sfile>:p')), ':h:h')
let s:sonokai_themes = ['sonokai', 'sonokai-256', 'sonokai-256-default-bg', 'sonokai-256-ghostty', 'sonokai-256-terminal']
let s:man7_themes = ['man7', 'man7-paper', 'man7-cool']
let s:man7_backgrounds = {'man7': '#ffffff', 'man7-paper': '#faf8f4', 'man7-cool': '#f4f6f8'}
let s:themes = ['peachpuff', 'peachpuff-ghostty', 'peachpuff-terminal', 'gruvbox-hard', 'gruvbox-medium', 'gruvbox-medium-ghostty', 'gruvbox-soft'] + s:sonokai_themes + s:man7_themes
let s:peachpuff_backgrounds = {'peachpuff': '#202020', 'peachpuff-ghostty': '#282c34', 'peachpuff-terminal': '#1e1e1e'}
let s:state_file = get(g:, 'stock_vim_theme_state_file', s:root . '/vim/theme.txt')

function! StockVimThemeComplete(lead, line, pos) abort
  return filter(copy(s:themes), 'stridx(v:val, a:lead) == 0')
endfunction

function! s:SyncWarning(channel, message) abort
  if !empty(a:message)
    echohl WarningMsg
    echomsg 'Theme sync: ' . a:message
    echohl None
  endif
endfunction

function! StockVimThemeSync() abort
  if !exists('g:stock_vim_theme') || !get(g:, 'stock_vim_theme_sync', 1) || !executable('python3')
    return
  endif
  if exists('g:stock_vim_theme_job') && job_status(g:stock_vim_theme_job) ==# 'run'
    call job_stop(g:stock_vim_theme_job)
  endif
  " Keep a reference so the background job survives this function returning.
  let g:stock_vim_theme_job = job_start(
        \ ['python3', s:root . '/bin/vim_theme.py', g:stock_vim_theme],
        \ {'err_cb': function('s:SyncWarning'), 'out_io': 'null'})
endfunction

let s:fonts = ['JetBrains Mono', 'Berkeley Mono', 'Menlo', 'SF Mono']
let s:kitty_conf = expand('~/.config/kitty/kitty.conf')

function! s:UsesBerkeley() abort
  return filereadable(s:kitty_conf)
        \ && match(readfile(s:kitty_conf), '^font_family\s\+Berkeley[ -]\?Mono') >= 0
endfunction

function! s:ApplyCommentFont() abort
  let s:berkeley_comments = s:UsesBerkeley()
  if !s:berkeley_comments
    return
  endif
  let l:comment = hlget('Comment', v:true)
  for l:style in ['cterm', 'gui']
    if has_key(get(l:comment[0], l:style, {}), 'italic')
      call remove(l:comment[0][l:style], 'italic')
    endif
  endfor
  call hlset(l:comment)
endfunction

function! StockVimFontComplete(lead, line, pos) abort
  return filter(copy(s:fonts), 'stridx(tolower(v:val), tolower(a:lead)) == 0')
endfunction

function! StockVimFontSelect(name) abort
  if empty(a:name)
    let l:choice = inputlist(['Kitty font:'] + map(copy(s:fonts), 'printf("%d. %s", v:key + 1, v:val)'))
    if l:choice < 1 || l:choice > len(s:fonts)
      return
    endif
    let l:name = s:fonts[l:choice - 1]
  else
    let l:index = index(s:fonts, a:name, 0, v:true)
    if l:index < 0
      echoerr 'Choose ' . join(s:fonts, ', ')
      return
    endif
    let l:name = s:fonts[l:index]
  endif
  let l:command = ['nvim', '--headless', '-u', 'NONE', '-i', 'NONE',
        \ '--cmd', 'set runtimepath^=~/.config/nvim',
        \ '--cmd', 'let g:kitty_font_choice = ' . string(l:name),
        \ '+lua if not require("user.font").apply(vim.g.kitty_font_choice) then vim.cmd("cquit") end',
        \ '+qa']
  let l:output = system(join(map(l:command, 'shellescape(v:val)'), ' '))
  if v:shell_error
    echoerr trim(l:output)
    return
  endif
  call StockVimThemeRestore()
  echomsg 'Font: Kitty now uses ' . l:name
endfunction

function! StockVimThemeApply(name, save) abort
  let l:name = a:name ==# 'gruvbox' ? 'gruvbox-medium' : a:name
  if index(s:themes, l:name) < 0
    echoerr 'Choose ' . join(s:themes, ', ')
    return
  endif
  let g:stock_vim_theme = l:name
  if has_key(s:peachpuff_backgrounds, l:name)
    " Preserve the old stock-Vim colors on a dark terminal, not GUI PeachPuff.
    set notermguicolors
    colorscheme peachpuff
    let l:background = s:peachpuff_backgrounds[l:name]
    execute 'highlight Normal ctermfg=NONE ctermbg=NONE guifg=#ffffff guibg=' . l:background
    highlight Comment ctermfg=green
  elseif has_key(s:man7_backgrounds, l:name)
    execute 'source ' . fnameescape(s:root . '/vim/man7.vim')
    for l:group in ['Normal', 'LineNr', 'VertSplit', 'TabLineSel']
      execute 'highlight ' . l:group . ' guibg=' . s:man7_backgrounds[l:name]
    endfor
  elseif index(s:sonokai_themes, l:name) >= 0
    set background=dark
    let &termguicolors = l:name ==# 'sonokai'
    let g:sonokai_style = 'default'
    let g:sonokai_transparent_background = 1
    colorscheme sonokai
    highlight Normal ctermbg=NONE guibg=NONE
  else
    let g:gruvbox_contrast_dark = l:name ==# 'gruvbox-medium-ghostty' ? 'medium' : substitute(l:name, '^gruvbox-', '', '')
    set background=dark
    if exists('+termguicolors')
      " Terminal.app uses indexed colors; Kitty supports true color through tmux.
      let &termguicolors = $TERM_PROGRAM !=# 'Apple_Terminal'
    endif
    colorscheme gruvbox
    " Keep comments italic in every Gruvbox contrast variant.
    highlight Comment cterm=italic gui=italic
    " Let the synced terminal paint margins and editor cells identically.
    highlight Normal ctermbg=NONE guibg=NONE
  endif
  if &tabline ==# '%!StockVimThemeTabline()'
    set tabline&
  endif
  " Use one continuous thin divider, with the terminal background showing through.
  let &fillchars = join(filter(split(&fillchars, ','), 'v:val !~# "^vert:"') + ['vert:│'], ',')
  if get(g:, 'colors_name', '') ==# 'gruvbox'
    " Gruvbox's muted background-tone foreground; this group has no background.
    highlight! link VertSplit GruvboxBg3
  elseif get(g:, 'colors_name', '') ==# 'sonokai'
    let l:palette = sonokai#get_palette(g:sonokai_style, {})
    call sonokai#highlight('TabLineSel', l:palette.fg, l:palette.black)
  elseif has_key(s:peachpuff_backgrounds, l:name)
    " Follow the selected Peachpuff terminal palette's muted ANSI gray.
    highlight VertSplit cterm=NONE ctermfg=8 ctermbg=NONE gui=NONE guifg=NONE guibg=NONE
  endif
  call s:ApplyCommentFont()
  if a:save
    let l:pending = s:state_file . '.' . getpid() . '.tmp'
    try
      if writefile([l:name], l:pending) != 0 || rename(l:pending, s:state_file) != 0
        throw 'Theme: could not save ' . s:state_file
      endif
    finally
      if filereadable(l:pending)
        call delete(l:pending)
      endif
    endtry
    call StockVimThemeSync()
    echomsg 'Theme: ' . l:name
  endif
  redrawstatus
endfunction

function! StockVimThemeRestore() abort
  let l:name = filereadable(s:state_file) ? get(readfile(s:state_file), 0, '') : ''
  if index(s:themes, l:name) < 0
    let l:name = 'sonokai-256'
  endif
  " On first launch, allow :PlugInstall before the theme is available.
  if index(s:sonokai_themes, l:name) >= 0 && empty(globpath(&runtimepath, 'colors/sonokai.vim'))
    return
  endif
  call StockVimThemeApply(l:name, 0)
endfunction

function! StockVimThemeSelect(name) abort
  let l:name = a:name
  if empty(l:name)
    let l:choice = inputlist(['Theme:'] + map(copy(s:themes), 'printf("%d. %s", v:key + 1, v:val)'))
    if l:choice < 1 || l:choice > len(s:themes)
      return
    endif
    let l:name = s:themes[l:choice - 1]
  endif
  call StockVimThemeApply(l:name, 1)
endfunction

function! StockVimThemeNext() abort
  let l:index = index(s:themes, get(g:, 'stock_vim_theme', 'sonokai-256'))
  call StockVimThemeApply(s:themes[(l:index + 1) % len(s:themes)], 1)
endfunction

command! -nargs=? -complete=customlist,StockVimThemeComplete Theme call StockVimThemeSelect(<q-args>)
command! -nargs=* -complete=customlist,StockVimFontComplete Font call StockVimFontSelect(<q-args>)
command! ThemeNext call StockVimThemeNext()
command! ThemeSync call StockVimThemeSync()
augroup StockVimTheme
  autocmd!
  autocmd VimEnter * call StockVimThemeSync()
  autocmd ColorScheme * call <SID>ApplyCommentFont()
  autocmd FocusGained * if s:UsesBerkeley() != s:berkeley_comments | call StockVimThemeRestore() | endif
augroup END
call StockVimThemeRestore()
if v:vim_did_enter
  call StockVimThemeSync()
endif
