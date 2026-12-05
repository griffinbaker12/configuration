#!/usr/bin/env python3
"""Match the terminal and tmux to the theme selected with Vim's :Theme command."""

import argparse
import importlib.util
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
BACKGROUNDS = {
    'gruvbox-hard': '#1d2021',
    'gruvbox-medium': '#282828',
    'gruvbox-medium-ghostty': '#282c34',
    'gruvbox-soft': '#32302f',
}
PEACHPUFF_BACKGROUNDS = {
    'peachpuff': '#202020',
    'peachpuff-ghostty': '#282c34',
    'peachpuff-terminal': '#1e1e1e',
}
SONOKAI_BACKGROUNDS = {
    'sonokai-256-default-bg': '#2c2e34',
    'sonokai-256-ghostty': '#282c34',
    'sonokai-256-terminal': '#1e1e1e',
}
SONOKAI_THEMES = ('sonokai', 'sonokai-256', *SONOKAI_BACKGROUNDS)
MAN7_BACKGROUNDS = {
    'man7': '#ffffff',
    'man7-paper': '#faf8f4',
    'man7-cool': '#f4f6f8',
}
# Tokyo Night's own Kitty palettes (tokyonight.nvim extras/kitty/*.conf),
# picked from Neovim's :Theme.
TOKYONIGHT_THEMES = {
    'tokyonight-storm': {
        'background': '#24283b', 'foreground': '#c0caf5', 'cursor': '#c0caf5', 'cursor_text_color': '#24283b',
        'selection_background': '#2e3c64', 'selection_foreground': '#c0caf5', 'active_tab_background': '#7aa2f7', 'active_tab_foreground': '#1f2335',
        'inactive_tab_background': '#292e42', 'inactive_tab_foreground': '#545c7e', 'active_border_color': '#7aa2f7', 'inactive_border_color': '#292e42',
        'color0': '#1d202f', 'color1': '#f7768e', 'color2': '#9ece6a', 'color3': '#e0af68',
        'color4': '#7aa2f7', 'color5': '#bb9af7', 'color6': '#7dcfff', 'color7': '#a9b1d6',
        'color8': '#414868', 'color9': '#ff899d', 'color10': '#9fe044', 'color11': '#faba4a',
        'color12': '#8db0ff', 'color13': '#c7a9ff', 'color14': '#a4daff', 'color15': '#c0caf5',
        'color16': '#ff9e64', 'color17': '#db4b4b',
    },
    'tokyonight-night': {
        'background': '#1a1b26', 'foreground': '#c0caf5', 'cursor': '#c0caf5', 'cursor_text_color': '#1a1b26',
        'selection_background': '#283457', 'selection_foreground': '#c0caf5', 'active_tab_background': '#7aa2f7', 'active_tab_foreground': '#16161e',
        'inactive_tab_background': '#292e42', 'inactive_tab_foreground': '#545c7e', 'active_border_color': '#7aa2f7', 'inactive_border_color': '#292e42',
        'color0': '#15161e', 'color1': '#f7768e', 'color2': '#9ece6a', 'color3': '#e0af68',
        'color4': '#7aa2f7', 'color5': '#bb9af7', 'color6': '#7dcfff', 'color7': '#a9b1d6',
        'color8': '#414868', 'color9': '#ff899d', 'color10': '#9fe044', 'color11': '#faba4a',
        'color12': '#8db0ff', 'color13': '#c7a9ff', 'color14': '#a4daff', 'color15': '#c0caf5',
        'color16': '#ff9e64', 'color17': '#db4b4b',
    },
    'tokyonight-moon': {
        'background': '#222436', 'foreground': '#c8d3f5', 'cursor': '#c8d3f5', 'cursor_text_color': '#222436',
        'selection_background': '#2d3f76', 'selection_foreground': '#c8d3f5', 'active_tab_background': '#82aaff', 'active_tab_foreground': '#1e2030',
        'inactive_tab_background': '#2f334d', 'inactive_tab_foreground': '#545c7e', 'active_border_color': '#82aaff', 'inactive_border_color': '#2f334d',
        'color0': '#1b1d2b', 'color1': '#ff757f', 'color2': '#c3e88d', 'color3': '#ffc777',
        'color4': '#82aaff', 'color5': '#c099ff', 'color6': '#86e1fc', 'color7': '#828bb8',
        'color8': '#444a73', 'color9': '#ff8d94', 'color10': '#c7fb6d', 'color11': '#ffd8ab',
        'color12': '#9ab8ff', 'color13': '#caabff', 'color14': '#b2ebff', 'color15': '#c8d3f5',
        'color16': '#ff966c', 'color17': '#c53b53',
    },
    'tokyonight-day': {
        'background': '#e1e2e7', 'foreground': '#3760bf', 'cursor': '#3760bf', 'cursor_text_color': '#e1e2e7',
        'selection_background': '#b7c1e3', 'selection_foreground': '#3760bf', 'active_tab_background': '#2e7de9', 'active_tab_foreground': '#d0d5e3',
        'inactive_tab_background': '#c4c8da', 'inactive_tab_foreground': '#8990b3', 'active_border_color': '#2e7de9', 'inactive_border_color': '#c4c8da',
        'color0': '#b4b5b9', 'color1': '#f52a65', 'color2': '#587539', 'color3': '#8c6c3e',
        'color4': '#2e7de9', 'color5': '#9854f1', 'color6': '#007197', 'color7': '#6172b0',
        'color8': '#a1a6c5', 'color9': '#ff4774', 'color10': '#5c8524', 'color11': '#a27629',
        'color12': '#358aff', 'color13': '#a463ff', 'color14': '#007ea8', 'color15': '#3760bf',
        'color16': '#b15c00', 'color17': '#c64343',
    },
}
THEMES = (*PEACHPUFF_BACKGROUNDS, *BACKGROUNDS, *SONOKAI_THEMES, *MAN7_BACKGROUNDS,
          *TOKYONIGHT_THEMES)



def sonokai_palette(indexed=False):
    # Sonokai's default style: RGB values and its upstream 256-color fallbacks.
    entries = {
        'black': ('#181819', 232), 'bg0': ('#2c2e34', 235),
        'bg1': ('#33353f', 236), 'bg2': ('#363944', 236),
        'bg4': ('#414550', 237), 'fg': ('#e2e2e3', 250),
        'red': ('#fc5d7c', 203), 'green': ('#9ed072', 107),
        'yellow': ('#e7c664', 179), 'blue': ('#76cce0', 110),
        'purple': ('#b39df3', 176), 'orange': ('#f39660', 215),
        'grey': ('#7f8490', 246),
    }

    def color(name):
        rgb, index = entries[name]
        if not indexed:
            return rgb
        if index >= 232:
            level = 8 + 10 * (index - 232)
            return '#' + f'{level:02x}' * 3
        index -= 16
        levels = (0, 95, 135, 175, 215, 255)
        return '#' + ''.join(f'{levels[channel]:02x}' for channel in
                            (index // 36, index // 6 % 6, index % 6))

    ansi = ['black', 'red', 'green', 'yellow', 'blue', 'purple', 'orange', 'fg',
            'grey', 'red', 'green', 'yellow', 'blue', 'purple', 'orange', 'fg']
    background = color('bg0')
    return {
        'background': background, 'foreground': color('fg'),
        'cursor': color('fg'), 'cursor_text_color': background,
        'selection_background': color('bg2'), 'selection_foreground': color('fg'),
        'active_tab_background': color('bg1'), 'active_tab_foreground': color('fg'),
        'inactive_tab_background': background, 'inactive_tab_foreground': color('grey'),
        'active_border_color': color('blue'), 'inactive_border_color': color('bg4'),
        **{f'color{i}': color(name) for i, name in enumerate(ansi)},
        'color121': '#87ffaf',
    }


def palette(theme):
    if theme in TOKYONIGHT_THEMES:
        # color121: restore the stock 256-color value after switching from Peachpuff.
        return {**TOKYONIGHT_THEMES[theme], 'color121': '#87ffaf'}
    if theme in MAN7_BACKGROUNDS:
        background = MAN7_BACKGROUNDS[theme]
        foreground = '#181818'
        ansi = [
            '#181818', '#90200f', '#315a42', '#492307',
            '#003cf5', '#793c6b', '#216873', '#e8e8e8',
            '#686868', '#a93221', '#39734b', '#8a551c',
            '#2854df', '#9b5186', '#2b7986', '#ffffff',
        ]
        return {
            'background': background, 'foreground': foreground,
            'cursor': foreground, 'cursor_text_color': background,
            'selection_background': '#dce5ff', 'selection_foreground': foreground,
            'active_tab_background': '#e8e8e8', 'active_tab_foreground': foreground,
            'inactive_tab_background': background, 'inactive_tab_foreground': '#686868',
            'active_border_color': '#003cf5', 'inactive_border_color': '#d3d3d3',
            **{f'color{i}': value for i, value in enumerate(ansi)},
            'color121': '#87ffaf',
        }
    if theme in SONOKAI_THEMES:
        # Sonokai's styles share the same upstream indexed palette.
        colors = sonokai_palette(indexed=theme != 'sonokai')
        if theme in SONOKAI_BACKGROUNDS:
            for key in ('background', 'cursor_text_color', 'inactive_tab_background'):
                colors[key] = SONOKAI_BACKGROUNDS[theme]
        return colors
    if theme == 'gruvbox-medium-ghostty':
        colors = palette('gruvbox-medium')
        for key in ('background', 'cursor_text_color', 'inactive_tab_background'):
            colors[key] = BACKGROUNDS[theme]
        return colors
    if theme in PEACHPUFF_BACKGROUNDS:
        # This is the existing dark Terminal.app / stock-Vim palette.
        source = (ROOT / 'kitty/themes/vim-classic.conf').read_text()
        colors = dict(re.findall(r'^(\w+)\s+(#[0-9a-fA-F]{6})\s*$', source, re.M))
        colors['background'] = PEACHPUFF_BACKGROUNDS[theme]
        return colors
    colors = [
        BACKGROUNDS[theme], '#cc241d', '#98971a', '#d79921',
        '#458588', '#b16286', '#689d6a', '#a89984',
        '#928374', '#fb4934', '#b8bb26', '#fabd2f',
        '#83a598', '#d3869b', '#8ec07c', '#ebdbb2',
    ]
    return {
        'background': BACKGROUNDS[theme], 'foreground': '#ebdbb2',
        'cursor': '#ebdbb2', 'cursor_text_color': BACKGROUNDS[theme],
        'selection_background': '#504945', 'selection_foreground': '#ebdbb2',
        'active_tab_background': '#3c3836', 'active_tab_foreground': '#ebdbb2',
        'inactive_tab_background': BACKGROUNDS[theme], 'inactive_tab_foreground': '#928374',
        'active_border_color': '#83a598', 'inactive_border_color': '#504945',
        **{f'color{i}': color for i, color in enumerate(colors)},
        # Restore the stock 256-color value after switching from Peachpuff.
        'color121': '#87ffaf',
    }


def kitty_config(colors):
    return '# Managed by Vim :Theme (bin/vim_theme.py).\n' + ''.join(
        f'{key} {value}\n' for key, value in colors.items()
    )


def ghostty_config(colors):
    names = {
        'background': 'background', 'foreground': 'foreground',
        'selection_background': 'selection-background',
        'selection_foreground': 'selection-foreground',
    }
    lines = ['# Managed by Vim :Theme; do not edit this generated palette.']
    lines += [f'{target} = {colors[source]}' for source, target in names.items()]
    lines += [f"cursor-color = {colors['cursor']}", f"cursor-text = {colors['cursor_text_color']}"]
    lines += [f'palette = {key[5:]}={value}' for key, value in colors.items()
              if key.startswith('color') and key[5:].isdigit()]
    return '\n'.join(lines) + '\n'


def reload_ghostty_config():
    # Ghostty handles SIGUSR2 as a config reload. Only notify on palette changes,
    # never for every new shell/window. No Apple Events permissions are needed.
    result = subprocess.run(
        ['pkill', '-USR2', '-u', str(os.getuid()), '-x', 'ghostty'],
        capture_output=True, text=True, timeout=3,
    )
    if result.returncode not in (0, 1):
        print('Ghostty config reload: ' + result.stderr.strip(), file=sys.stderr)


def saved_theme():
    state = ROOT / 'vim/theme.txt'
    name = state.read_text().strip() if state.exists() else ''
    return name if name in THEMES else 'sonokai-256'


def outer_tty():
    if os.environ.get('TMUX'):
        command = ['tmux', 'display-message', '-p']
        if os.environ.get('TMUX_PANE'):
            command += ['-t', os.environ['TMUX_PANE']]
        result = subprocess.run(command + ['#{client_tty} #{client_termname}'], capture_output=True, text=True, timeout=3)
        tty, _, term = result.stdout.strip().partition(' ')
        return (tty, term) if re.fullmatch(r'/dev/tty[\w/.-]+', tty) else None
    # /dev/tty is an alias, not the tab's actual TTY name on macOS.
    result = subprocess.run(['ps', '-p', str(os.getpid()), '-o', 'tty='], capture_output=True, text=True, timeout=3)
    name = result.stdout.strip()
    if not name or name in ('?', '??'):
        return None
    tty = name if name.startswith('/dev/') else '/dev/' + name
    return (tty, os.environ.get('TERM', '')) if re.fullmatch(r'/dev/(?:tty[\w.-]+|pts/\d+)', tty) else None


def apple_color(color):
    return '{' + ', '.join(str(int(color[i:i + 2], 16) * 257) for i in (1, 3, 5)) + '}'


def terminal_script(colors):
    # Target the actual outer TTY, never whichever tab happens to be frontmost.
    return f'''on run argv
  set targetTTY to item 1 of argv
  tell application "Terminal"
    repeat with w in windows
      repeat with t in tabs of w
        if tty of t is targetTTY then
          set background color of t to {apple_color(colors['background'])}
          set normal text color of t to {apple_color(colors['foreground'])}
          set cursor color of t to {apple_color(colors['cursor'])}
          return "updated"
        end if
      end repeat
    end repeat
  end tell
  return "not-found"
end run
'''


def osc_colors(colors):
    # OSC changes just colors; this needs no Kitty remote-control permissions.
    escape = '\x1b]'
    sequence = ''.join(
        f'{escape}{code};{colors[key]}\x07'
        for code, key in [(10, 'foreground'), (11, 'background')]
    )
    sequence += ''.join(
        f'{escape}4;{key[5:]};{value}\x07'
        for key, value in colors.items() if key.startswith('color')
    )
    sequence += f"{escape}12;{colors['cursor']}\x07"
    return sequence.encode('ascii')


def sync_terminal(colors, kitty_only=False):
    terminal = outer_tty()
    if terminal is None:
        return False
    tty, term = terminal
    program = os.environ.get('TERM_PROGRAM') if not os.environ.get('TMUX') else None
    is_kitty = term == 'xterm-kitty' or program == 'kitty'
    if kitty_only and not is_kitty:
        return False
    is_ghostty_or_kitty = is_kitty or term == 'xterm-ghostty' or program == 'ghostty'
    if sys.platform == 'darwin' and not is_ghostty_or_kitty:
        running = subprocess.run(['pgrep', '-u', str(os.getuid()), '-x', 'Terminal'], capture_output=True)
        if running.returncode == 0:
            result = subprocess.run(
                ['osascript', '-e', terminal_script(colors), tty],
                capture_output=True, text=True, timeout=15,
            )
            if result.returncode == 0 and result.stdout.strip() == 'updated':
                return True
            if result.returncode and os.environ.get('TERM_PROGRAM') == 'Apple_Terminal':
                if '-1743' in result.stderr:
                    raise RuntimeError('macOS denied Terminal control. Allow it in System Settings > Privacy & Security > Automation, then run :ThemeSync.')
                raise RuntimeError(result.stderr.strip())
    # Write to the OUTER terminal, bypassing tmux's escape-sequence filtering.
    with open(tty, 'wb', buffering=0) as stream:
        stream.write(osc_colors(colors))
    return True


def reload_kitty_config():
    # The OSC codes in sync_terminal only recolor the current window; SIGUSR1
    # makes every kitty window (and tabs opened later) reread kitty.conf.
    # Found via ps: macOS lists kitty as .../kitty.app/Contents/MacOS/kitty,
    # which `pkill -x kitty` does not match.
    result = subprocess.run(['ps', '-axo', 'pid=,comm=', '-U', str(os.getuid())],
                            capture_output=True, text=True, timeout=3)
    for line in result.stdout.splitlines():
        pid, _, command = line.strip().partition(' ')
        if command.strip().endswith('/kitty'):
            os.kill(int(pid), signal.SIGUSR1)


def write_if_changed(path, text):
    if path.exists() and path.read_text() == text:
        return False
    path.write_text(text)
    return True


def apply(theme, terminal=True, kitty_only=False):
    colors = palette(theme)
    target = ROOT / 'kitty/themes' / f'vim-{theme}.conf'
    kitty_changed = write_if_changed(target, kitty_config(colors))
    kitty_changed |= write_if_changed(
        ROOT / 'kitty/catppuccin.conf',
        '# Shared terminal palette; selected by Vim :Theme.\n'
        f'include themes/{target.name}\n',
    )
    # Only on a real change, so Vim's sync on every startup doesn't reload kitty.
    if kitty_changed:
        reload_kitty_config()
    if kitty_only:
        # Recolor the current kitty window now; tmux below updates either way.
        if terminal:
            sync_terminal(colors, kitty_only=True)
    else:
        ghostty_target = ROOT / 'ghostty/vim-theme.conf'
        ghostty_target.parent.mkdir(parents=True, exist_ok=True)
        ghostty_palette = ghostty_config(colors)
        if not ghostty_target.exists() or ghostty_target.read_text() != ghostty_palette:
            ghostty_target.write_text(ghostty_palette)
            reload_ghostty_config()
    # Reuse the existing tmux palette generator, preserving its no-server behavior.
    spec = importlib.util.spec_from_file_location('tmux_theme', ROOT / 'bin/tmux_theme.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    if shutil.which('tmux'):
        result = subprocess.run(['tmux', 'source-file', '-'], input=module.theme_config(), text=True, capture_output=True, timeout=3)
        if result.returncode and not any(s in result.stderr for s in ('no server running', 'No such file or directory')):
            print(result.stderr.strip(), file=sys.stderr)
    if terminal and not kitty_only:
        sync_terminal(colors)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('theme', nargs='?', choices=THEMES)
    parser.add_argument('--print', action='store_true', help='Print the palette without changing anything')
    parser.add_argument('--kitty-only', action='store_true', help='Update Kitty and its tmux status bar')
    args = parser.parse_args()
    theme = args.theme or saved_theme()
    if args.print:
        print(kitty_config(palette(theme)), end='')
        return
    try:
        apply(theme, kitty_only=args.kitty_only)
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as exc:
        print(f'Terminal colors could not be updated: {exc}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
