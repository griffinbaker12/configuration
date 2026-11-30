" Go tools for stock Vim. Keep one gopls client: yegappan/lsp.
function! s:GoFormat() abort
  if !LspServerReady()
    echohl WarningMsg
    echom 'Go: gopls is not ready; formatting skipped'
    echohl None
    return
  endif
  let l:server = lsp#lsp#Server()
  let l:view = winsaveview()
  try
    " :LspOrganizeImports is asynchronous. Use the same server's synchronous
    " action method so its edits reach the buffer BEFORE BufWritePre returns.
    call l:server.textdocDidChange(bufnr())
    silent call l:server.codeAction(expand('%:p'), 1, line('$'), 'only:source.organizeImports#1')
    call l:server.textdocDidChange(bufnr())
    LspFormat
  finally
    call winrestview(l:view)
  endtry
endfunction

" Saves must not wait for workspace analysis or package/import discovery.
" Keep full import organization on the explicit :GoFormat / Space mp command.
function! s:GoFormatOnSave() abort
  if !get(g:, 'go_format_on_save', 1) || !LspServerReady()
    return
  endif
  let l:server = lsp#lsp#Server()
  if empty(l:server) || get(l:server, 'name', '') !=# 'gopls'
    return
  endif
  call l:server.textdocDidChange(bufnr())
  let l:reply = l:server.rpc('textDocument/formatting', {
        \ 'textDocument': {'uri': lsp#util#LspFileToUri(expand('%:p'))},
        \ 'options': {'tabSize': &l:tabstop, 'insertSpaces': v:false}},
        \ {'timeout': 50, 'handleError': v:false})
  let l:edits = get(l:reply, 'result', [])
  " A busy/unready server or incomplete Go syntax must not prevent saving.
  " A late formatting reply is not applied after the file has been written.
  if type(l:edits) != v:t_list || empty(l:edits)
    return
  endif
  let l:view = winsaveview()
  try
    if l:server.needOffsetEncoding
      for l:edit in l:edits
        call l:server.decodeRange(bufnr(), l:edit.range)
      endfor
    endif
    call lsp#textedit#ApplyTextEdits(bufnr(), l:edits)
  finally
    call winrestview(l:view)
  endtry
endfunction

function! s:GoRoot() abort
  if &buftype ==# 'quickfix'
    let l:context = getqflist({'context': 0}).context
    if type(l:context) == v:t_dict && has_key(l:context, 'go_root')
      return l:context.go_root
    endif
  endif
  let l:start = empty(expand('%:p')) ? getcwd() : expand('%:p:h')
  let l:mod = findfile('go.mod', l:start . ';')
  return empty(l:mod) ? l:start : fnamemodify(l:mod, ':p:h')
endfunction

function! s:GoOutput(state, channel, message) abort
  call add(a:state.lines, a:message)
endfunction

function! s:GoFinished(state) abort
  " A process may exit before its last output callback. Wait for both.
  if !a:state.closed || !has_key(a:state, 'status')
    return
  endif
  let l:efm = '%DEntering directory %f,%E%f:%l:%c: %m,%E%\s%#%f:%l: %m,%G%m'
  call setqflist([], 'r', {'id': a:state.qfid, 'title': a:state.title,
        \ 'lines': ['Entering directory ' . a:state.root] + a:state.lines,
        \ 'efm': l:efm})
  echom a:state.title . ' finished (exit ' . a:state.status . '); :copen for output'
  if a:state.status != 0 && getqflist({'id': 0}).id == a:state.qfid
    copen
  endif
  if a:state.status == 0 && !empty(a:state.coverage)
    call job_start(['go', 'tool', 'cover', '-html=' . a:state.coverage],
          \ {'cwd': a:state.root, 'out_io': 'null', 'err_io': 'null'})
  endif
endfunction

function! s:GoClosed(state, channel) abort
  let a:state.closed = 1
  call s:GoFinished(a:state)
endfunction

function! s:GoExited(state, job, status) abort
  let a:state.status = a:status
  call s:GoFinished(a:state)
endfunction

function! s:GoRun(tool, args, coverage) abort
  if exists('s:go_job') && job_status(s:go_job) ==# 'run'
    echoerr 'Go: a check is already running'
    return
  endif
  " Save this buffer first, including the format/import hook. Do not save
  " unrelated buffers; Go commands operate on the files currently on disk.
  update
  let l:args = empty(a:args) ? ['./...'] : copy(a:args)
  let l:cmd = copy(a:tool)
  let l:coverage = a:coverage ? tempname() . '.cover' : ''
  if a:coverage
    call add(l:cmd, '-coverprofile=' . l:coverage)
  endif
  call extend(l:cmd, l:args)
  let l:title = join(l:cmd, ' ')
  let l:root = s:GoRoot()
  call setqflist([], ' ', {'title': l:title, 'items': [], 'context': {'go_root': l:root}})
  let l:state = {'root': l:root, 'title': l:title, 'lines': [],
        \ 'qfid': getqflist({'id': 0}).id, 'coverage': l:coverage, 'closed': 0}
  let s:go_job = job_start(l:cmd, {'cwd': l:state.root, 'in_io': 'null',
        \ 'out_mode': 'nl', 'err_io': 'out',
        \ 'out_cb': function('<SID>GoOutput', [l:state]),
        \ 'close_cb': function('<SID>GoClosed', [l:state]),
        \ 'exit_cb': function('<SID>GoExited', [l:state])})
  if job_status(s:go_job) ==# 'fail'
    echoerr 'Go: could not start ' . l:cmd[0]
    return
  endif
  echom 'Running ' . l:title
endfunction

command! GoFormat call <SID>GoFormat()
command! -nargs=* GoTest call <SID>GoRun(['go', 'test'], [<f-args>], 0)
command! -nargs=* GoTestRace call <SID>GoRun(['go', 'test', '-race'], [<f-args>], 0)
command! -nargs=* GoVet call <SID>GoRun(['go', 'vet'], [<f-args>], 0)
command! -nargs=* GoCoverage call <SID>GoRun(['go', 'test'], [<f-args>], 1)
command! -nargs=* GoVulncheck call <SID>GoRun(['govulncheck'], [<f-args>], 0)

function! s:GoBufferSetup() abort
  setlocal noexpandtab tabstop=2 shiftwidth=0 softtabstop=0
  nnoremap <buffer> <silent> <leader>mp :GoFormat<CR>
  nnoremap <buffer> <silent> <leader>gt :GoTest<CR>
  nnoremap <buffer> <silent> <leader>gr :GoTestRace<CR>
  nnoremap <buffer> <silent> <leader>gv :GoVet<CR>
  nnoremap <buffer> <silent> <leader>gc :GoCoverage<CR>
endfunction

augroup StockVimGo
  autocmd!
  autocmd FileType go call <SID>GoBufferSetup()
  autocmd User LspAttached if &filetype ==# 'go' | call <SID>GoBufferSetup() | endif
  autocmd BufWritePre *.go if &filetype ==# 'go' && &modifiable && &buftype ==# '' | call <SID>GoFormatOnSave() | endif
augroup END
if &filetype ==# 'go'
  call s:GoBufferSetup()
endif
