# Repository layout

Where things live. Read this before creating a file or a directory; if nothing
fits, ask instead of adding a top-level directory.

| Path                            | Content                                        |
| ------------------------------- | ---------------------------------------------- |
| `.agents/instructions/`         | Agent instructions                             |
| `.agents/skills/`               | Agent skills                                   |
| `.claude/skills`                | Link to `.agents/skills/`, the only place Claude Code looks for skills |
| `.worktrees/`                   | Git worktrees, ignored by git                  |
| `.tries/`                       | The user's scratch files, ignored by git       |
| `.chezmoiroot`                  | Makes `home/` the chezmoi source state         |
| `home/`                         | Files applied to `$HOME`                       |
| `home/.chezmoi.toml.tmpl`       | Template of the per-machine chezmoi config     |
| `home/.chezmoidata/packages.yaml` | Packages added to the base install, common and per host |
| `home/.chezmoiscripts/`         | Scripts run by `chezmoi apply`                 |
| `home/.chezmoiexternal.toml`    | Third-party Omarchy plugins and themes         |
| `home/.chezmoiremove`           | Stock files removed on purpose                 |
| `install/omarchy-base.packages` | Packages of the Omarchy installer, for reference |
| `AGENTS.md`                     | Entry point of the agent instructions          |
| `README.md`                     | Presentation and daily use                     |

A new directory or a new kind of file updates this page in the same change.
