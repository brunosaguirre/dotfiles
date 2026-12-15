# dotfiles (CachyOS / eva01)

GNU Stow repo for this machine's hand-edited configs. One package per app; package
contents mirror the target path exactly, so `stow` only creates symlinks.

- `~/Projects/sysadmin/dotfiles` — this repo (git, branch `main`)
- Config packages land in `~/.config/` via `--target=$HOME/.config`
- Home packages (`git`, `bash`, `npmrc`) land in `~` via `--target=$HOME`
- Install: `sudo pacman -S stow` (stow 2.4.1)

## Daily use

```bash
./sync.sh up      # (re)link everything — run after editing or adding a package
./sync.sh down    # remove links; real files come back from the repo
./sync.sh status  # link count + git state
git add -A && git commit -m "..."   # record config edits (edit files in place, they are the links)
```

Editing `~/.config/fish/config.fish` edits the repo file directly — no copy step.

## Packages

| package | target | notes |
|---|---|---|
| niri, zellij, tmux, starship, btop, fastfetch, helix, yt-dlp, opencode | `~/.config` | plain config |
| ghostty, fish, nvim | `~/.config` | whole app dir |
| kde | `~/.config` | kglobalshortcutsrc, kwinrc, kwinrulesrc, mimeapps.list, pavucontrol.ini |
| git, bash, npmrc | `~` | `.gitconfig`, `.bashrc`, `.bash_profile`, `.npmrc` |

## Deliberately NOT stowed

Runtime state that apps rewrite, caches, and secrets stay out of the repo:
`fish_variables`, `opencode/service.json`, `*.bak-*`, KDE plasma applet state
(`plasma-org.kde.plasma.desktop-appletsrc`), browser profiles, `.ssh`, `.hermes`.
`nvim/.gitignore` is in the repo but not linked (stow's built-in ignore list skips it).

## Secrets

This repo is public. No credential ever goes in it.

- API keys live in `~/.config/fish/secrets.fish` (mode 600, outside the stow tree,
  gitignored). `config.fish` sources it when present.
- `fish/secrets.fish.example` is the tracked placeholder twin — copy it to
  `~/.config/fish/secrets.fish` on a new machine.
- `opencode/opencode.json` references `{env:ALIBABA_MAAS_API_KEY}` instead of a literal key.
- Before any push that touches new files, run the check:
  `git grep -IicE 'AIzaSy[0-9A-Za-z_-]{20,}|sk-or-v1-[A-Za-z0-9]{20,}|pplx-[A-Za-z0-9]{10,}|nvapi-[A-Za-z0-9_-]{20,}'`
  — it must print nothing.

## Adding a package

```bash
mkdir -p <pkg>/ && rsync -a ~/.config/<app> <pkg>/    # build the tree
git add -A && git commit -m "add <pkg>"
stow --dir=. --target="$HOME/.config" --adopt -n <pkg>   # dry run, expect no warnings
stow --dir=. --target="$HOME/.config" --adopt <pkg>      # adopt + link
```
Add the name to `CONFIG_PKGS` (or `HOME_PKGS`) in `sync.sh`.

## Related

`~/Projects/sysadmin/nixos-config/dotfiles/` is a separate flat copy used by the
NixOS/home-manager pilot (not a git repo, not stow-structured). Do not merge the two;
this repo is the live one for eva01.
