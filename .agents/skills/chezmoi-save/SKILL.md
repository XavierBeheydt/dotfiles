---
name: chezmoi-save
description: Bring changes made in $HOME into the dotfiles repo with chezmoi. Use when the user changed a config file, plugin or package on the machine and wants it saved, or asks what is not saved yet.
---

# Save local changes

Read [chezmoi.md](../../instructions/chezmoi.md) first. Work in a worktree
(`$W` below), so every chezmoi command takes `--source "$W"`.

## 1. Find the changes

```sh
chezmoi --source "$W" status --exclude scripts                       # tracked files
LC_ALL=C diff -rq /usr/share/omarchy/config ~/.config | grep ^Files  # changed defaults
comm -13 <(git -C "$W" show 37fb64c:install/omarchy-base.packages | sort) <(pacman -Qqe)  # added packages
```

The last two also list what is already tracked: compare with
`chezmoi --source "$W" managed` and `packages.yaml`. Show the user what is new,
and ask what to keep when it is not obvious.

Commit `37fb64c` is the stock install. Its package list has `nvim` for `neovim`,
and not the NVIDIA drivers the installer adds for the graphics card: ignore
those.

## 2. Bring them in

| Change                     | Action                                                |
| -------------------------- | ----------------------------------------------------- |
| Tracked file               | `chezmoi --source "$W" re-add <file>`                 |
| Tracked template (`.tmpl`) | Edit it in `home/`                                    |
| New file                   | Check it holds no secret, then `chezmoi --source "$W" add <file>` |
| Plugin or theme            | Entry in `home/.chezmoiexternal.toml`                 |
| Package                    | Entry in `home/.chezmoidata/packages.yaml`            |
| Stock file deleted         | Entry in `home/.chezmoiremove`                        |

## 3. Check and commit

Run the [chezmoi-check](../chezmoi-check/SKILL.md) skill, then commit one
change at a time.
