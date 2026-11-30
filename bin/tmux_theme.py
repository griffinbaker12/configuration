#!/usr/bin/env python3
"""Apply tmux colors from the same palette selected for Kitty and Neovim."""

import argparse
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent


def theme_config():
    selection = (ROOT / "kitty/catppuccin.conf").read_text()
    include = re.search(r"^include (themes/[^\s]+\.conf)$", selection, re.MULTILINE)
    if include is None:
        raise ValueError("No theme selected in kitty/catppuccin.conf")
    palette = dict(re.findall(
        r"^(\w+)\s+(#[0-9a-fA-F]{6})\s*$",
        (ROOT / "kitty" / include[1]).read_text(),
        re.MULTILINE,
    ))
    bg, fg = palette["background"], palette["foreground"]
    muted, accent, border = palette["color8"], palette["color4"], palette["color0"]
    return "\n".join([
        f'set -g status-style "bg={bg},fg={fg}"',
        'set -g status-left "[#S] "',
        f'set -g status-right-style "bg={bg},fg={fg}"',
        'set -g status-right-length 12',
        'set -g status-right " %l:%M %p "',
        f'setw -g window-status-style "bg={bg},fg={muted}"',
        f'setw -g window-status-current-style "bg={bg},fg={fg}"',
        f'setw -g window-status-current-format "#[bg={bg},fg={fg}] #I #W #[fg={accent}]#F "',
        f'setw -g window-status-format "#[bg={bg},fg={muted}] #I #W #[fg={accent}]#F "',
        f'set -g pane-border-style "fg={border}"',
        f'set -g pane-active-border-style "fg={accent}"',
        f'set -g message-style "bg={bg},fg={fg}"',
        f'setw -g mode-style "bg={accent},fg={bg}"',
        "",
    ])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--print", action="store_true", help="Print configuration without applying")
    args = parser.parse_args()
    config = theme_config()
    if args.print:
        print(config, end="")
        return
    result = subprocess.run(
        ["tmux", "source-file", "-"], input=config, text=True, capture_output=True,
    )
    if result.returncode:
        # The saved palette still applies when a tmux server is started later.
        if "no server running" in result.stderr or "No such file or directory" in result.stderr:
            return
        sys.exit(result.stderr.strip() or "Could not apply tmux theme")


if __name__ == "__main__":
    main()
