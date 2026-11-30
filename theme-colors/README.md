# Neovim theme colors (nvim-minimal `:Theme`)

Generated from a running Neovim: each theme applied by `lua/user/theme.lua`, then its
Sonokai palette and highlight groups read back. Full data, including all ~2,000
highlight groups per theme and the matching kitty palette, is in `nvim-theme-colors.json`.

All three use Sonokai's default style and `termguicolors`, so these hex values are exactly
what Neovim draws. Themes 1 and 3 use Vim's muted 256-color palette (xterm values) with
Sonokai's white text; theme 2 is Sonokai's own true colors.

| # | Theme | Background | Text | Kitty palette (Vim `:Theme`) |
|---|---|---|---|---|
| 1 | `sonokai` | `#262626` | `#e2e2e3` | `sonokai-256` |
| 2 | `sonokai-truecolor` | `#2c2e34` | `#e2e2e3` | `sonokai` |
| 3 | `sonokai-medium` | `#2c2e34` | `#e2e2e3` | `sonokai-256-medium` |

## 1. `sonokai`

Vim 256-color palette, white text, dark background (#262626)

### Palette

| Name | Hex |
|---|---|
| bg0 | `#262626` |
| bg1 | `#303030` |
| bg2 | `#303030` |
| bg3 | `#3a3a3a` |
| bg4 | `#3a3a3a` |
| bg_blue | `#00005f` |
| bg_dim | `#080808` |
| bg_green | `#005f00` |
| bg_purple | `#5f0087` |
| bg_red | `#5f0000` |
| bg_yellow | `#875f00` |
| black | `#080808` |
| blue | `#87afd7` |
| fg | `#e2e2e3` |
| filled_blue | `#87afd7` |
| filled_green | `#87af5f` |
| filled_red | `#ff5f5f` |
| green | `#87af5f` |
| grey | `#949494` |
| grey_dim | `#585858` |
| none | `NONE` |
| orange | `#ffaf5f` |
| purple | `#d787d7` |
| red | `#ff5f5f` |
| yellow | `#d7af5f` |

### Main highlight groups

| Group | fg | bg | attributes |
|---|---|---|---|
| Constant | `#ffaf5f` | `-` | - |
| Identifier | `#ffaf5f` | `-` | - |
| Function | `#87af5f` | `-` | - |
| Statement | `#ff5f5f` | `-` | - |
| Conditional | `#ff5f5f` | `-` | - |
| Operator | `#ff5f5f` | `-` | - |
| Type | `#87afd7` | `-` | - |
| PreProc | `#ff5f5f` | `-` | - |
| LineNr | `#585858` | `-` | - |
| CursorLine | `-` | `#303030` | - |
| Normal | `#e2e2e3` | `#262626` | - |
| Keyword | `#ff5f5f` | `-` | - |
| Search | `#262626` | `#87af5f` | - |
| Comment | `#949494` | `-` | italic |
| TabLine | `#e2e2e3` | `#3a3a3a` | - |
| Pmenu | `#e2e2e3` | `#303030` | - |
| PmenuSel | `#262626` | `#87afd7` | - |
| DiagnosticHint | `#d787d7` | `-` | - |
| Special | `#d787d7` | `-` | - |
| DiagnosticInfo | `#87afd7` | `-` | - |
| NormalFloat | `#e2e2e3` | `#303030` | - |
| DiagnosticError | `#ff5f5f` | `-` | - |
| TabLineSel | `#e2e2e3` | `#080808` | - |
| StatusLineNC | `#949494` | `#303030` | - |
| StatusLine | `#e2e2e3` | `#3a3a3a` | - |
| Visual | `-` | `#3a3a3a` | - |
| CursorLineNr | `#e2e2e3` | `-` | - |
| Number | `#d787d7` | `-` | - |
| DiagnosticWarn | `#d7af5f` | `-` | - |
| String | `#d7af5f` | `-` | - |

### Kitty palette

```
background #262626
foreground #e2e2e3
cursor #e2e2e3
cursor_text_color #262626
selection_background #303030
selection_foreground #e2e2e3
active_tab_background #303030
active_tab_foreground #e2e2e3
inactive_tab_background #262626
inactive_tab_foreground #949494
active_border_color #87afd7
inactive_border_color #3a3a3a
color0 #080808
color1 #ff5f5f
color2 #87af5f
color3 #d7af5f
color4 #87afd7
color5 #d787d7
color6 #ffaf5f
color7 #e2e2e3
color8 #949494
color9 #ff5f5f
color10 #87af5f
color11 #d7af5f
color12 #87afd7
color13 #d787d7
color14 #ffaf5f
color15 #e2e2e3
color121 #87ffaf
color250 #e2e2e3
```

## 2. `sonokai-truecolor`

exact hex colors from sonokai (termguicolors on)

### Palette

| Name | Hex |
|---|---|
| bg0 | `#2c2e34` |
| bg1 | `#33353f` |
| bg2 | `#363944` |
| bg3 | `#3b3e48` |
| bg4 | `#414550` |
| bg_blue | `#354157` |
| bg_dim | `#222327` |
| bg_green | `#394634` |
| bg_purple | `#434055` |
| bg_red | `#55393d` |
| bg_yellow | `#4e432f` |
| black | `#181819` |
| blue | `#76cce0` |
| fg | `#e2e2e3` |
| filled_blue | `#85d3f2` |
| filled_green | `#a7df78` |
| filled_red | `#ff6077` |
| green | `#9ed072` |
| grey | `#7f8490` |
| grey_dim | `#595f6f` |
| none | `NONE` |
| orange | `#f39660` |
| purple | `#b39df3` |
| red | `#fc5d7c` |
| yellow | `#e7c664` |

### Main highlight groups

| Group | fg | bg | attributes |
|---|---|---|---|
| Constant | `#f39660` | `-` | - |
| Identifier | `#f39660` | `-` | - |
| Function | `#9ed072` | `-` | - |
| Statement | `#fc5d7c` | `-` | - |
| Conditional | `#fc5d7c` | `-` | - |
| Operator | `#fc5d7c` | `-` | - |
| Type | `#76cce0` | `-` | - |
| PreProc | `#fc5d7c` | `-` | - |
| LineNr | `#595f6f` | `-` | - |
| CursorLine | `-` | `#33353f` | - |
| Normal | `#e2e2e3` | `#2c2e34` | - |
| Keyword | `#fc5d7c` | `-` | - |
| Search | `#2c2e34` | `#a7df78` | - |
| Comment | `#7f8490` | `-` | italic |
| TabLine | `#e2e2e3` | `#414550` | - |
| Pmenu | `#e2e2e3` | `#363944` | - |
| PmenuSel | `#2c2e34` | `#85d3f2` | - |
| DiagnosticHint | `#b39df3` | `-` | - |
| Special | `#b39df3` | `-` | - |
| DiagnosticInfo | `#76cce0` | `-` | - |
| NormalFloat | `#e2e2e3` | `#363944` | - |
| DiagnosticError | `#fc5d7c` | `-` | - |
| TabLineSel | `#e2e2e3` | `#181819` | - |
| StatusLineNC | `#7f8490` | `#33353f` | - |
| StatusLine | `#e2e2e3` | `#3b3e48` | - |
| Visual | `-` | `#414550` | - |
| CursorLineNr | `#e2e2e3` | `-` | - |
| Number | `#b39df3` | `-` | - |
| DiagnosticWarn | `#e7c664` | `-` | - |
| String | `#e7c664` | `-` | - |

### Kitty palette

```
background #2c2e34
foreground #e2e2e3
cursor #e2e2e3
cursor_text_color #2c2e34
selection_background #363944
selection_foreground #e2e2e3
active_tab_background #33353f
active_tab_foreground #e2e2e3
inactive_tab_background #2c2e34
inactive_tab_foreground #7f8490
active_border_color #76cce0
inactive_border_color #414550
color0 #181819
color1 #fc5d7c
color2 #9ed072
color3 #e7c664
color4 #76cce0
color5 #b39df3
color6 #f39660
color7 #e2e2e3
color8 #7f8490
color9 #fc5d7c
color10 #9ed072
color11 #e7c664
color12 #76cce0
color13 #b39df3
color14 #f39660
color15 #e2e2e3
color121 #87ffaf
```

## 3. `sonokai-medium`

Vim 256-color palette, white text, Sonokai's own background (#2c2e34)

### Palette

| Name | Hex |
|---|---|
| bg0 | `#2c2e34` |
| bg1 | `#303030` |
| bg2 | `#303030` |
| bg3 | `#3a3a3a` |
| bg4 | `#3a3a3a` |
| bg_blue | `#00005f` |
| bg_dim | `#080808` |
| bg_green | `#005f00` |
| bg_purple | `#5f0087` |
| bg_red | `#5f0000` |
| bg_yellow | `#875f00` |
| black | `#080808` |
| blue | `#87afd7` |
| fg | `#e2e2e3` |
| filled_blue | `#87afd7` |
| filled_green | `#87af5f` |
| filled_red | `#ff5f5f` |
| green | `#87af5f` |
| grey | `#949494` |
| grey_dim | `#585858` |
| none | `NONE` |
| orange | `#ffaf5f` |
| purple | `#d787d7` |
| red | `#ff5f5f` |
| yellow | `#d7af5f` |

### Main highlight groups

| Group | fg | bg | attributes |
|---|---|---|---|
| Constant | `#ffaf5f` | `-` | - |
| Identifier | `#ffaf5f` | `-` | - |
| Function | `#87af5f` | `-` | - |
| Statement | `#ff5f5f` | `-` | - |
| Conditional | `#ff5f5f` | `-` | - |
| Operator | `#ff5f5f` | `-` | - |
| Type | `#87afd7` | `-` | - |
| PreProc | `#ff5f5f` | `-` | - |
| LineNr | `#585858` | `-` | - |
| CursorLine | `-` | `#303030` | - |
| Normal | `#e2e2e3` | `#2c2e34` | - |
| Keyword | `#ff5f5f` | `-` | - |
| Search | `#2c2e34` | `#87af5f` | - |
| Comment | `#949494` | `-` | italic |
| TabLine | `#e2e2e3` | `#3a3a3a` | - |
| Pmenu | `#e2e2e3` | `#303030` | - |
| PmenuSel | `#2c2e34` | `#87afd7` | - |
| DiagnosticHint | `#d787d7` | `-` | - |
| Special | `#d787d7` | `-` | - |
| DiagnosticInfo | `#87afd7` | `-` | - |
| NormalFloat | `#e2e2e3` | `#303030` | - |
| DiagnosticError | `#ff5f5f` | `-` | - |
| TabLineSel | `#e2e2e3` | `#080808` | - |
| StatusLineNC | `#949494` | `#303030` | - |
| StatusLine | `#e2e2e3` | `#3a3a3a` | - |
| Visual | `-` | `#3a3a3a` | - |
| CursorLineNr | `#e2e2e3` | `-` | - |
| Number | `#d787d7` | `-` | - |
| DiagnosticWarn | `#d7af5f` | `-` | - |
| String | `#d7af5f` | `-` | - |

### Kitty palette

```
background #2c2e34
foreground #e2e2e3
cursor #e2e2e3
cursor_text_color #2c2e34
selection_background #303030
selection_foreground #e2e2e3
active_tab_background #303030
active_tab_foreground #e2e2e3
inactive_tab_background #2c2e34
inactive_tab_foreground #949494
active_border_color #87afd7
inactive_border_color #3a3a3a
color0 #080808
color1 #ff5f5f
color2 #87af5f
color3 #d7af5f
color4 #87afd7
color5 #d787d7
color6 #ffaf5f
color7 #e2e2e3
color8 #949494
color9 #ff5f5f
color10 #87af5f
color11 #d7af5f
color12 #87afd7
color13 #d787d7
color14 #ffaf5f
color15 #e2e2e3
color121 #87ffaf
color250 #e2e2e3
```
