# dotfiles

Personal configuration for [Omarchy](https://omarchy.org), managed with
[chezmoi](https://www.chezmoi.io). Only the files that differ from a stock
Omarchy install are tracked; Omarchy keeps ownership of the rest.

## New machine

```sh
omarchy pkg add chezmoi bitwarden-cli
export BW_SESSION=$(bw login --raw)
chezmoi init XavierBeheydt/dotfiles  # reads name, email and phone from Bitwarden
bw lock; unset BW_SESSION
chezmoi diff     # review
chezmoi apply    # also installs missing packages (sudo)
```

Without `bw`, on a server for example, `chezmoi init` asks for the name, email and
phone instead. After changing them in Bitwarden, run `chezmoi init` again.

The repo lives in `~/.local/share/chezmoi`, the default of chezmoi; `chezmoi cd`
opens a shell there.

## Daily use

| Goal | Command |
| --- | --- |
| Save a file changed in place | `chezmoi re-add ~/.config/foot/foot.ini` |
| Track a new file | `chezmoi add <file>` |
| Edit a templated file (`.tmpl`) | `chezmoi edit <file>`, then `chezmoi apply` |
| See what differs | `chezmoi status`, `chezmoi diff` |
| Get and apply remote changes | `chezmoi update` |

`re-add` skips templates: edit those in the repo.

## What changed since the install

One commit, `feat(omarchy): record the stock Omarchy 4.6.3 install`, holds
the untouched files from the installer. Compare any file with it:

```sh
stock=$(git log --format=%h --grep='record the stock Omarchy' | tail -1)
git diff "$stock" HEAD -- home/dot_config/hypr
```

To find new local changes to Omarchy's defaults:

```sh
LC_ALL=C diff -rq /usr/share/omarchy/config ~/.config | grep ^Files
```

## Secrets

This repo is public: secrets stay in Bitwarden, and templates only hold a
reference to them.

```sh
bw login    # once per machine
```

```
{{ (bitwarden "item" "<item-id>").login.password }}
{{ bitwardenAttachment "id_ed25519" "<item-id>" }}
```

chezmoi unlocks the vault by itself when it needs it: at `chezmoi init`, for the
identity, and when it creates `~/.config/task/taskrc`, for the sync of Taskwarrior.
To read that one again, delete the file, then run `chezmoi apply`.

## History

The previous Arch + Hyprland setup is in the `archive/pre-chezmoi` branch.
