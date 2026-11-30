#!/usr/bin/env bash
# Regenerate theme-colors/README.md and theme-colors/nvim-theme-colors.json.
#
#   theme-colors/regenerate.sh [ref]      (default: origin/vim-neovim-config)
#
# Builds the exports from a clean, detached checkout of <ref>: Neovim runs with
# only that checkout's nvim-minimal config and its lockfile-pinned plugins, in
# throwaway config/data/state/cache folders, so nothing from your own checkout
# or installed setup leaks in. Each theme is applied with lua/user/theme.lua
# (apply only; never :Theme, which would recolor kitty and tmux) and its colors
# are read back. Kitty palettes come from <ref>'s bin/vim_theme.py --print.
#
# The expected colors below are checked before anything is written; if a check
# fails, the exports are left as they were.
set -euo pipefail

ref=${1:-origin/vim-neovim-config}
repo=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
out=$repo/theme-colors
tmp=$(mktemp -d)
cleanup() {
	git -C "$repo" worktree remove --force "$tmp/src" 2>/dev/null || true
	rm -rf "$tmp"
}
trap cleanup EXIT

git -C "$repo" fetch -q origin 2>/dev/null || echo "warning: git fetch failed; using the local copy of $ref" >&2
git -C "$repo" worktree add -q --detach "$tmp/src" "$ref"
rev=$(git -C "$tmp/src" rev-parse --short HEAD)
echo "building from $ref at $rev"

mkdir -p "$tmp/config" "$tmp/data" "$tmp/state" "$tmp/cache"
ln -s "$tmp/src/nvim-minimal" "$tmp/config/nvim-export"
export NVIM_APPNAME=nvim-export XDG_CONFIG_HOME="$tmp/config" XDG_DATA_HOME="$tmp/data" \
	XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"

# Install the plugins at the lockfile's commits. lazy.nvim bootstraps itself at
# its latest release, so pin it to the lockfile too.
nvim --headless "+Lazy! restore" +qa >"$tmp/lazy.log" 2>&1
lock=$tmp/src/nvim-minimal/lazy-lock.json
git -C "$tmp/src" show "HEAD:nvim-minimal/lazy-lock.json" >"$tmp/lock.json"
pin=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["lazy.nvim"]["commit"])' "$tmp/lock.json")
git -C "$tmp/data/nvim-export/lazy-minimal/lazy.nvim" checkout -q "$pin"
cp "$tmp/lock.json" "$lock"

cat >"$tmp/dump.lua" <<'LUA'
local mod = require("user.theme")
local apply
for i = 1, debug.getinfo(mod.load, "u").nups do
	local name, fn = debug.getupvalue(mod.load, i)
	if name == "apply" then apply = fn end
end
assert(apply, "lua/user/theme.lua: local apply() not found")
local function hex(n) return n and string.format("#%06x", n) or nil end
local function resolved(name)
	local h = vim.api.nvim_get_hl(0, { name = name, link = false })
	local r = { fg = hex(h.fg), bg = hex(h.bg), sp = hex(h.sp) }
	for _, a in ipairs({ "bold", "italic", "underline", "undercurl", "reverse", "strikethrough" }) do
		if h[a] then r[a] = true end
	end
	return r
end
local out = {}
for i, th in ipairs(mod.themes) do
	apply(th)
	local palette = {}
	for name, pair in pairs(vim.fn["sonokai#get_palette"]("default", vim.g.sonokai_colors_override)) do
		palette[name] = pair[1]
	end
	local groups = {}
	for name, h in pairs(vim.api.nvim_get_hl(0, {})) do
		groups[name] = h.link and { link = h.link } or resolved(name)
	end
	out[i] = { name = th.name, description = th.description, termguicolors = th.termguicolors,
		kitty_palette_name = th.kitty_palette, palette = palette, groups = groups }
end
vim.fn.writefile({ vim.json.encode(out) }, os.getenv("OUT"))
vim.cmd("qa!")
LUA
OUT="$tmp/raw.json" nvim --headless -c "luafile $tmp/dump.lua" >"$tmp/dump.log" 2>&1
[ -s "$tmp/raw.json" ] || { echo "Neovim produced no colors; see $tmp/dump.log" >&2; cat "$tmp/dump.log" >&2; exit 1; }

python3 - "$tmp" "$out" "$ref" "$rev" <<'PY'
import json, subprocess, sys

tmp, out, ref, rev = sys.argv[1:5]
CORE = ["Normal", "NormalFloat", "Comment", "String", "Number", "Constant", "Identifier", "Function",
        "Keyword", "Statement", "Conditional", "Operator", "Type", "Special", "PreProc", "LineNr",
        "CursorLine", "CursorLineNr", "Visual", "Search", "StatusLine", "StatusLineNC", "TabLine",
        "TabLineSel", "Pmenu", "PmenuSel", "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo",
        "DiagnosticHint"]
ATTRS = ("bold", "italic", "underline", "undercurl", "reverse", "strikethrough")

def group(h):
    # vim.json.encode writes an empty Lua table (a cleared group) as [].
    if not isinstance(h, dict):
        return {}
    if "link" in h:
        return {"link": h["link"]}
    g = {k: h[k] for k in ("fg", "bg", "sp") if h.get(k)}
    g.update({a: True for a in ATTRS if h.get(a)})
    return g

themes = []
for number, t in enumerate(json.load(open(f"{tmp}/raw.json")), 1):
    printed = subprocess.run(["python3", f"{tmp}/src/bin/vim_theme.py", t["kitty_palette_name"], "--print"],
                             capture_output=True, text=True, check=True).stdout
    kitty = dict(line.split(None, 1) for line in printed.splitlines() if line and not line.startswith("#"))
    # nvim-web-devicons' DevIcon* groups are file-icon colors, the same in every theme;
    # one of them (DevIconBSPWM) is defined twice and flips between runs, so leave them out.
    groups = {name: group(t["groups"][name]) for name in sorted(t["groups"]) if not name.startswith("DevIcon")}
    themes.append({
        "picker_number": number,
        "name": t["name"],
        "description": t["description"],
        "termguicolors": t["termguicolors"],
        "kitty_palette_name": t["kitty_palette_name"],
        "palette": dict(sorted(t["palette"].items())),
        "core_groups": {name: groups[name] for name in CORE if name in groups},
        "kitty_palette": kitty,
        "all_groups": groups,
    })

# Expected colors. Nothing is written unless every check passes.
by = {t["name"]: t for t in themes}
checks = []
def check(label, got, want):
    checks.append((label, got, want))
for name, bg in (("sonokai", "#262626"), ("sonokai-256-default-bg", "#2c2e34")):
    core, kitty = by[name]["core_groups"], by[name]["kitty_palette"]
    check(f"{name} Normal bg", core["Normal"].get("bg"), bg)
    check(f"{name} Normal fg", core["Normal"].get("fg"), "#bcbcbc")
    check(f"{name} Type fg", core["Type"].get("fg"), "#87afd7")
    check(f"{name} Function fg", core["Function"].get("fg"), "#87af5f")
    check(f"{name} kitty background", kitty.get("background"), bg)
    check(f"{name} kitty foreground", kitty.get("foreground"), "#bcbcbc")
    check(f"{name} kitty cursor", kitty.get("cursor"), "#bcbcbc")
    check(f"{name} kitty has no color250", "color250" in kitty, False)
check("sonokai-truecolor Normal fg", by["sonokai-truecolor"]["core_groups"]["Normal"].get("fg"), "#e2e2e3")
check("sonokai-truecolor kitty foreground", by["sonokai-truecolor"]["kitty_palette"].get("foreground"), "#e2e2e3")
failed = [c for c in checks if c[1] != c[2]]
for label, got, want in checks:
    print(("FAIL" if (label, got, want) in failed else "PASS"), f"{label}: {got}" + (f" (want {want})" if (label, got, want) in failed else ""))
if failed:
    sys.exit(f"{len(failed)} check(s) failed; exports left unchanged")

json.dump({
    "generated_from": f"clean checkout of {ref} at {rev}",
    "method": "Neovim with only that checkout's nvim-minimal config and its pinned plugins; each theme applied by "
              "lua/user/theme.lua and its colors read back. Kitty palettes from bin/vim_theme.py --print. "
              "nvim-web-devicons' DevIcon* file-icon groups are left out (theme-independent). "
              "Regenerate with theme-colors/regenerate.sh.",
    "themes": themes,
}, open(f"{out}/nvim-theme-colors.json", "w"), indent=2)
open(f"{out}/nvim-theme-colors.json", "a").write("\n")

L = ["# Neovim theme colors (nvim-minimal `:Theme`)", "",
     f"Generated from a clean checkout of `{ref}` at `{rev}`: Neovim ran with only that",
     "checkout's `nvim-minimal` config and its pinned plugins, applied each theme with",
     "`lua/user/theme.lua`, and read the colors back. Kitty palettes come from",
     "`bin/vim_theme.py <palette> --print`. Every highlight group per theme is in",
     "`nvim-theme-colors.json`, except nvim-web-devicons' `DevIcon*` file-icon groups, which",
     "are the same in every theme. Regenerate both with `theme-colors/regenerate.sh`.", "",
     "`sonokai` and `sonokai-256-default-bg` use Vim's muted 256-color palette (xterm values);",
     "they differ only in background. `sonokai-truecolor` is Sonokai's own true colors.", "",
     "| # | Theme | Background | Text | Type | Function | Comment | Kitty palette |",
     "|---|---|---|---|---|---|---|---|"]
for t in themes:
    c = t["core_groups"]
    L.append(f"| {t['picker_number']} | `{t['name']}` | `{c['Normal'].get('bg')}` | `{c['Normal'].get('fg')}` | "
             f"`{c['Type'].get('fg')}` | `{c['Function'].get('fg')}` | `{c['Comment'].get('fg')}` | `{t['kitty_palette_name']}` |")
L.append("")
for t in themes:
    L += [f"## {t['picker_number']}. `{t['name']}`", "", t["description"], "",
          "### Palette", "", "| Name | Hex |", "|---|---|"]
    L += [f"| {k} | `{v}` |" for k, v in t["palette"].items()]
    L += ["", "### Main highlight groups", "", "| Group | fg | bg | attributes |", "|---|---|---|---|"]
    for name, h in t["core_groups"].items():
        attrs = ", ".join(a for a in ATTRS if h.get(a))
        L.append(f"| {name} | `{h.get('fg') or '-'}` | `{h.get('bg') or '-'}` | {attrs or '-'} |")
    L += ["", f"### Kitty palette (`{t['kitty_palette_name']}`)", "", "```"]
    L += [f"{k} {v}" for k, v in t["kitty_palette"].items()] + ["```", ""]
open(f"{out}/README.md", "w").write("\n".join(L))
print(f"wrote {out}/README.md and {out}/nvim-theme-colors.json")
PY
