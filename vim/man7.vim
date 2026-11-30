" Preview of the man7.org palette sampled from the rendered manual page.
unlet! g:colors_name
set background=light
if exists('+termguicolors')
  set termguicolors
endif
highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'man7'

highlight Normal       guifg=#181818 guibg=#ffffff ctermfg=234 ctermbg=231
highlight Comment      guifg=#686868 gui=italic ctermfg=242 cterm=italic
highlight Statement    guifg=#90200f gui=bold ctermfg=88 cterm=bold
highlight PreProc      guifg=#90200f ctermfg=88
highlight Type         guifg=#492307 gui=bold ctermfg=52 cterm=bold
highlight Constant     guifg=#492307 ctermfg=52
highlight Special      guifg=#492307 ctermfg=52
highlight Identifier   guifg=#181818 gui=NONE ctermfg=234 cterm=NONE
highlight Function     guifg=#003cf5 ctermfg=27
highlight Underlined   guifg=#003cf5 gui=underline ctermfg=27 cterm=underline
highlight Title        guifg=#90200f gui=bold ctermfg=88 cterm=bold
highlight Error        guifg=#90200f guibg=#fff0ed ctermfg=88 ctermbg=224
highlight Todo         guifg=#492307 guibg=#fff2e4 gui=bold ctermfg=52 ctermbg=230 cterm=bold

highlight LineNr       guifg=#767676 guibg=#ffffff ctermfg=243 ctermbg=231
highlight CursorLineNr guifg=#492307 guibg=#f4f4f4 gui=bold ctermfg=52 ctermbg=255 cterm=bold
highlight CursorLine   guibg=#f4f4f4 ctermbg=255
highlight NonText      guifg=#bcbcbc ctermfg=250
highlight VertSplit    guifg=#d3d3d3 guibg=#ffffff gui=NONE ctermfg=252 ctermbg=231 cterm=NONE
highlight Visual       guibg=#dce5ff ctermbg=189
highlight Search       guifg=#181818 guibg=#ffe2c6 ctermfg=234 ctermbg=223
highlight IncSearch    guifg=#000000 guibg=#ef9b48 gui=NONE ctermfg=16 ctermbg=215 cterm=NONE
highlight StatusLine   guifg=#181818 guibg=#e8e8e8 gui=bold ctermfg=234 ctermbg=254 cterm=bold
highlight StatusLineNC guifg=#686868 guibg=#f4f4f4 gui=NONE ctermfg=242 ctermbg=255 cterm=NONE
highlight TabLineSel   guifg=#90200f guibg=#ffffff gui=bold ctermfg=88 ctermbg=231 cterm=bold
highlight Pmenu        guifg=#181818 guibg=#f4f4f4 ctermfg=234 ctermbg=255
highlight PmenuSel     guifg=#ffffff guibg=#003cf5 ctermfg=231 ctermbg=27

highlight! link SignColumn Normal
highlight! link FoldColumn LineNr
highlight! link TabLine StatusLineNC
highlight! link TabLineFill StatusLineNC
highlight! link EndOfBuffer NonText
highlight! link ErrorMsg Error
