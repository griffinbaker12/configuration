" Make Go tools available even when Vim was opened from an older shell.
let s:go_paths = filter(['/opt/homebrew/opt/go/bin', expand('~/go/bin')], 'isdirectory(v:val)')
let $PATH = join(s:go_paths + [$PATH], ':')

" Reuse the language servers already installed for Neovim by Mason.
let s:mason_bin = expand('~/.local/share/nvim/mason/bin')
if isdirectory(s:mason_bin) && index(split($PATH, ':'), s:mason_bin) < 0
  let $PATH .= ':' . s:mason_bin
endif

" Keep completion quiet and allow semantic highlighting for selected servers.
let g:lsp_options = {
      \ 'autoComplete': v:false,
      \ 'omniComplete': v:false,
      \ 'showSignature': v:false,
      \ 'semanticHighlight': v:true,
      \ 'semanticHighlightDelay': 200,
      \ 'showInlayHints': v:false,
      \ 'autoHighlightDiags': v:true,
      \ 'highlightDiagInline': v:true,
      \ 'showDiagWithSign': v:true,
      \ 'diagSignErrorText': '✘ ',
      \ 'diagSignWarningText': '∆ ',
      \ 'showDiagWithVirtualText': v:false,
      \ 'showDiagInPopup': v:true,
      \ 'popupBorder': v:true,
      \ 'popupHighlightHover': 'StockVimLspHover',
      \ 'popupHighlightDiag': 'StockVimLspDiag',
      \ 'useQuickfixForLocations': v:true,
      \ }

let s:js_types = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact']
let s:js_roots = ['package.json', 'tsconfig.json', 'jsconfig.json', '.git/']
let s:servers = [
      \ {'name': 'rust-analyzer', 'path': 'rust-analyzer', 'args': [], 'filetype': ['rust'],
      \  'rootSearch': ['Cargo.toml', '.git/'],
      \  'workspaceConfig': {'rust-analyzer': {'check': {'command': 'clippy'}}}},
      \ {'name': 'clangd', 'path': 'clangd', 'args': ['--background-index', '--header-insertion=never', '--fallback-style=LLVM', '--clang-tidy'],
      \  'filetype': ['c', 'cpp', 'objc', 'objcpp'], 'rootSearch': ['compile_commands.json', 'compile_flags.txt', '.git/']},
      \ {'name': 'pyright', 'path': 'pyright-langserver', 'args': ['--stdio'], 'filetype': ['python'],
      \  'rootSearch': ['pyproject.toml', 'pyrightconfig.json', 'setup.py', '.git/'],
      \  'workspaceConfig': {'python': {'analysis': {'diagnosticSeverityOverrides': {'reportUnboundVariable': 'none', 'reportInvalidVariableName': 'none'}}}}},
      \ {'name': 'ruff', 'path': 'ruff', 'args': ['server'], 'filetype': ['python'],
      \  'rootSearch': ['pyproject.toml', 'ruff.toml', '.ruff.toml', '.git/'], 'features': {'hover': v:false}},
      \ {'name': 'gopls', 'path': executable(expand('~/go/bin/gopls')) ? expand('~/go/bin/gopls') : 'gopls', 'args': [], 'filetype': ['go', 'gomod', 'gowork'],
      \  'rootSearch': ['go.work', 'go.mod', '.git/'], 'workspaceConfig': {'gopls': {'staticcheck': v:true}}},
      \ {'name': 'lua_ls', 'path': 'lua-language-server', 'args': [], 'filetype': ['lua'], 'rootSearch': ['.luarc.json', '.luarc.jsonc', '.git/'],
      \  'workspaceConfig': {'Lua': {'diagnostics': {'globals': ['vim']}, 'workspace': {'checkThirdParty': v:false}, 'telemetry': {'enable': v:false}}}},
      \ {'name': 'ts_ls', 'path': 'typescript-language-server', 'args': ['--stdio'], 'filetype': s:js_types,
      \  'rootSearch': s:js_roots, 'runUnlessSearch': ['deno.json', 'deno.jsonc']},
      \ {'name': 'denols', 'path': 'deno', 'args': ['lsp'], 'filetype': s:js_types,
      \  'rootSearch': ['deno.json', 'deno.jsonc'], 'runIfSearch': ['deno.json', 'deno.jsonc'],
      \  'initializationOptions': {'enable': v:true, 'lint': v:true}},
      \ {'name': 'eslint', 'path': 'vscode-eslint-language-server', 'args': ['--stdio'], 'filetype': s:js_types,
      \  'rootSearch': s:js_roots, 'runIfSearch': ['eslint.config.*', '.eslintrc*']},
      \ {'name': 'html', 'path': 'vscode-html-language-server', 'args': ['--stdio'], 'filetype': ['html'], 'rootSearch': s:js_roots},
      \ {'name': 'cssls', 'path': 'vscode-css-language-server', 'args': ['--stdio'], 'filetype': ['css', 'scss', 'less'], 'rootSearch': s:js_roots},
      \ {'name': 'tailwindcss', 'path': 'tailwindcss-language-server', 'args': ['--stdio'],
      \  'filetype': s:js_types + ['html', 'css', 'svelte'], 'rootSearch': s:js_roots,
      \  'runIfSearch': ['tailwind.config.*', 'postcss.config.*']},
      \ {'name': 'svelte', 'path': 'svelteserver', 'args': ['--stdio'], 'filetype': ['svelte'], 'rootSearch': s:js_roots},
      \ {'name': 'yamlls', 'path': 'yaml-language-server', 'args': ['--stdio'], 'filetype': ['yaml'], 'rootSearch': ['.git/']},
      \ {'name': 'prismals', 'path': 'prisma-language-server', 'args': ['--stdio'], 'filetype': ['prisma'], 'rootSearch': ['package.json', 'schema.prisma', '.git/']},
      \ {'name': 'helm_ls', 'path': 'helm_ls', 'args': ['serve'], 'filetype': ['helm'], 'rootSearch': ['Chart.yaml'],
      \  'workspaceConfig': {'helm-ls': {'yamlls': {'enabled': v:false}}}},
      \ ]

let g:lsp_servers = []
for s:server in s:servers
  " Prefer Mason's actual server over PATH shims (notably rustup's rust-analyzer).
  if executable(s:mason_bin . '/' . s:server.path)
    let s:server.path = s:mason_bin . '/' . s:server.path
  endif
  if executable(s:server.path)
    let s:server.path = exepath(s:server.path)
    let s:server.omnicompl = v:false
    let s:server.features = extend(get(s:server, 'features', {}),
          \ {'completion': v:false, 'semanticTokens': s:server.name ==# 'clangd'})
    " Match Neovim's warning/error filter.
    let s:server.processDiagHandler = {diags -> filter(diags, 'get(v:val, "severity", 1) <= 2')}
    call add(g:lsp_servers, s:server)
  endif
endfor

" Preserve the plugin's scrolling/Escape handling; K or q closes documentation.
function! s:HoverPopupFilter(original, winid, key) abort
  if a:key ==# 'K' || a:key ==# 'q'
    call popup_close(a:winid)
    return 1
  endif
  return call(a:original, [a:winid, a:key])
endfunction

" Close only our LSP popups; otherwise q keeps its normal macro-recording role.
function! s:PopupCloseOrRecord() abort
  for l:winid in popup_list()
    if index(['StockVimLspHover', 'StockVimLspDiag'], get(popup_getoptions(l:winid), 'highlight', '')) >= 0
      return "\<Cmd>call popup_close(" . l:winid . ")\<CR>"
    endif
  endfor
  return 'q'
endfunction

" Hover replies arrive asynchronously; configure only the popup we requested.
function! s:WatchHoverPopup(context, timer) abort
  if a:context !=# [win_getid(), bufnr(), line('.'), col('.')]
    call timer_stop(a:timer)
    return
  endif
  for l:winid in popup_list()
    let l:opts = popup_getoptions(l:winid)
    if get(l:opts, 'highlight', '') ==# 'StockVimLspHover'
      call popup_setoptions(l:winid, {'filter': function('<SID>HoverPopupFilter', [l:opts.filter])})
      call timer_stop(a:timer)
      return
    endif
  endfor
endfunction

function! s:ToggleLspPopup(kind) abort
  if exists('s:hover_timer')
    call timer_stop(s:hover_timer)
  endif
  let l:target = a:kind ==# 'hover' ? 'StockVimLspHover' : 'StockVimLspDiag'
  let l:was_open = 0
  for l:winid in popup_list()
    let l:group = get(popup_getoptions(l:winid), 'highlight', '')
    if index(['StockVimLspHover', 'StockVimLspDiag'], l:group) >= 0
      let l:was_open = l:was_open || l:group ==# l:target
      call popup_close(l:winid)
    endif
  endfor
  if l:was_open
    return
  endif
  if a:kind ==# 'hover'
    LspHover
    let l:context = [win_getid(), bufnr(), line('.'), col('.')]
    let s:hover_timer = timer_start(20, function('<SID>WatchHoverPopup', [l:context]), {'repeat': 100})
  else
    LspDiag current
  endif
endfunction

" Fuzzy-search diagnostics already reported for loaded files.
function! s:DiagnosticJump(items, selected) abort
  let l:index = str2nr(a:selected) - 1
  if l:index < 0 || l:index >= len(a:items)
    return
  endif
  let l:item = a:items[l:index]
  execute 'buffer' l:item.bufnr
  call cursor(l:item.lnum, l:item.col)
  normal! zvzz
endfunction

function! StockVimDiagnostics() abort
  let l:items = []
  let l:rows = []
  for l:buf in getbufinfo({'bufloaded': 1})
    for l:diag in lsp#diag#GetDiagsForBuf(l:buf.bufnr)
      let l:severity = get(l:diag, 'severity', 1)
      if l:severity > 2
        continue
      endif
      let l:pos = l:diag.range.start
      let l:item = {'bufnr': l:buf.bufnr, 'lnum': l:pos.line + 1,
            \ 'col': lsp#util#GetLineByteFromPos(l:buf.bufnr, l:pos) + 1}
      call add(l:items, l:item)
      call add(l:rows, printf("%d\t%s:%d:%d  %s  %s", len(l:items),
            \ fnamemodify(l:buf.name, ':~:.'), l:item.lnum, l:item.col,
            \ l:severity == 1 ? 'Error' : 'Warning',
            \ substitute(l:diag.message, '[\r\n\t]\+', ' ', 'g')))
    endfor
  endfor
  if empty(l:items)
    echo 'No errors or warnings reported for loaded files.'
    return
  endif
  call fzf#run(fzf#wrap('diagnostics', {
        \ 'source': l:rows,
        \ 'sink': function('<SID>DiagnosticJump', [l:items]),
        \ 'options': ['--no-multi', '--delimiter=\t', '--with-nth=2..',
        \             '--prompt=Diagnostics> ', '--layout=reverse']}, 0))
endfunction
command! Diagnostics call StockVimDiagnostics()
nnoremap <silent> <leader>pd :Diagnostics<CR>

function! s:LspKeymaps() abort
  nnoremap <buffer> <silent> gd :LspGotoDefinition<CR>
  nnoremap <buffer> <silent> gD :LspGotoDeclaration<CR>
  nnoremap <buffer> <silent> gi :LspGotoImpl<CR>
  nnoremap <buffer> <silent> gy :LspGotoTypeDef<CR>
  nnoremap <buffer> <silent> gR :LspShowReferences<CR>
  nnoremap <buffer> <silent> K :call <SID>ToggleLspPopup('hover')<CR>
  nnoremap <buffer> <silent> <leader>ld :call <SID>ToggleLspPopup('diag')<CR>
  nnoremap <buffer> <silent> <expr> q <SID>PopupCloseOrRecord()
  if maparg('<leader>k', 'n') ==# ':LspDiag current<CR>'
    nunmap <buffer> <leader>k
  endif
  nnoremap <buffer> <silent> [d :LspDiag prevWrap<CR>
  nnoremap <buffer> <silent> ]d :LspDiag nextWrap<CR>
  nnoremap <buffer> <silent> <leader>rn :LspRename<CR>
  nnoremap <buffer> <silent> <leader>ca :LspCodeAction<CR>
  xnoremap <buffer> <silent> <leader>ca :LspCodeAction<CR>
  nnoremap <buffer> <silent> <leader>bd :LspDiag show<CR>
  nnoremap <buffer> <silent> <leader>mp :LspFormat<CR>
endfunction

function! s:LspAppearance() abort
  " Keep the sign gutter the same background as the code, without colored blocks.
  highlight! link SignColumn Normal
  highlight LineNr ctermbg=NONE guibg=NONE
  " Keep popups dark and coordinate them with the selected theme.
  if get(g:, 'colors_name', '') ==# 'gruvbox'
    highlight StockVimLspHover cterm=NONE ctermfg=223 ctermbg=237 gui=NONE guifg=#ebdbb2 guibg=#3c3836
    highlight LspPopupBorder cterm=NONE ctermfg=245 ctermbg=237 gui=NONE guifg=#928374 guibg=#3c3836
  elseif get(g:, 'colors_name', '') ==# 'sonokai'
    let l:palette = sonokai#get_palette(get(g:, 'sonokai_style', 'default'), {})
    call sonokai#highlight('StockVimLspHover', l:palette.fg, l:palette.bg2)
    call sonokai#highlight('LspPopupBorder', l:palette.grey, l:palette.bg2)
  else
    highlight StockVimLspHover cterm=NONE ctermfg=252 ctermbg=234 gui=NONE guifg=#dddddd guibg=#202020
    highlight LspPopupBorder cterm=NONE ctermfg=240 ctermbg=234 gui=NONE guifg=#666666 guibg=#202020
  endif
  highlight! link StockVimLspDiag StockVimLspHover
  if get(g:, 'colors_name', '') ==# 'gruvbox'
    highlight! link LspDiagSignErrorText GruvboxRed
    highlight! link LspDiagSignWarningText GruvboxYellow
  elseif get(g:, 'colors_name', '') ==# 'sonokai'
    highlight! link LspDiagSignErrorText Red
    highlight! link LspDiagSignWarningText Yellow
  else
    highlight! link LspDiagSignErrorText Constant
    highlight! link LspDiagSignWarningText Statement
  endif
  highlight LspDiagInlineError cterm=underline ctermfg=NONE ctermbg=NONE gui=undercurl guifg=NONE guibg=NONE guisp=Red
  highlight LspDiagInlineWarning cterm=underline ctermfg=NONE ctermbg=NONE gui=undercurl guifg=NONE guibg=NONE guisp=Yellow
  " Update existing sign definitions too when reloading an already-running Vim.
  for [l:severity, l:text] in [['Error', g:lsp_options.diagSignErrorText], ['Warning', g:lsp_options.diagSignWarningText]]
    call sign_define('LspDiag' . l:severity, {'text': l:text, 'texthl': 'LspDiagSign' . l:severity . 'Text', 'linehl': 'LspDiagLine'})
  endfor
endfunction

" Use the LSP client's counts, including all attached servers, for this buffer.
function! StockVimDiagnosticCounts() abort
  if !exists('*lsp#lsp#ErrorCount')
    return ''
  endif
  let l:counts = lsp#lsp#ErrorCount()
  if l:counts.Error == 0 && l:counts.Warn == 0
    return ''
  endif
  return printf('E:%d W:%d', l:counts.Error, l:counts.Warn)
endfunction

" Reserve just Vim's normal two-character sign column to avoid text shifting.
set signcolumn=yes
augroup StockVimLsp
  autocmd!
  autocmd ColorScheme * call <SID>LspAppearance()
  autocmd User LspAttached call <SID>LspKeymaps()
  " Reuse the LSP client's debounced semantic refresh while typing.
  autocmd TextChangedI,TextChangedP *
        \ if exists('#LSPBufferAutocmds#TextChanged#<buffer>')
        \ | doautocmd <nomodeline> LSPBufferAutocmds TextChanged
        \ | endif
  autocmd User LspDiagsUpdated redrawstatus
  autocmd BufRead,BufNewFile *.yaml.tpl,*.yml.tpl,*/templates/*.yaml,*/templates/*.yml setfiletype helm
augroup END
call s:LspAppearance()

" Load immediately so :source ~/.vimrc also works in an existing Vim session.
if !exists('*LspOptionsSet')
  runtime plugin/lsp.vim
endif
if exists('*LspOptionsSet')
  call LspOptionsSet(g:lsp_options)
  call LspAddServer(g:lsp_servers)
  if LspServerReady()
    call s:LspKeymaps()
  endif
endif
