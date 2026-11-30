" Match the Neovim tab labels: the active file in each tab, plus enough
" parent directories to distinguish duplicate basenames.
function! s:TabFile(tabnr) abort
  let l:bufnr = tabpagebuflist(a:tabnr)[tabpagewinnr(a:tabnr) - 1]
  let l:name = bufname(l:bufnr)
  if empty(l:name)
    return {'bufnr': l:bufnr, 'parts': ['[No Name]'], 'depth': 1}
  endif
  let l:directory = l:name =~# '/$' || getbufvar(l:bufnr, '&filetype') ==# 'vimexplorer'
  let l:path = fnamemodify(substitute(l:name, '^\a\+://', '', ''), ':p')
  let l:parts = split(l:path, '/')
  if empty(l:parts)
    let l:parts = ['/']
  elseif l:directory
    let l:parts[-1] .= '/'
  endif
  return {'bufnr': l:bufnr, 'parts': l:parts, 'depth': 1}
endfunction

function! StockVimTabline() abort
  let l:tabs = map(range(1, tabpagenr('$')), 's:TabFile(v:val)')
  while 1
    let l:counts = {}
    for l:tab in l:tabs
      let l:tab.label = join(l:tab.parts[-l:tab.depth :], '/')
      let l:counts[l:tab.label] = get(l:counts, l:tab.label, 0) + 1
    endfor
    let l:grew = 0
    for l:tab in l:tabs
      if l:counts[l:tab.label] > 1 && l:tab.depth < len(l:tab.parts)
        let l:tab.depth += 1
        let l:grew = 1
      endif
    endfor
    if !l:grew
      break
    endif
  endwhile

  let l:out = []
  let l:current = tabpagenr()
  for l:i in range(len(l:tabs))
    let l:tab = l:tabs[l:i]
    let l:text = substitute(l:tab.label, '%', '%%', 'g')
    if getbufvar(l:tab.bufnr, '&modified')
      let l:text .= ' +'
    endif
    let l:highlight = l:i + 1 == l:current ? 'TabLineSel' : 'TabLine'
    call add(l:out, printf('%%#%s#%%%dT %s ', l:highlight, l:i + 1, l:text))
  endfor
  return join(l:out, '') . '%#TabLineFill#%T'
endfunction

set tabline=%!StockVimTabline()
