# Repository workflow

Branches, worktrees, commits, pull requests and tracking.
Read this before any git, branch, commit, PR or issue operation.

## Branches

- `main`: the default branch, protected. It changes only through pull requests.
  Never commit directly on it.
- `archive/pre-chezmoi`: the Arch + Hyprland dotfiles before chezmoi,
  read-only. Never commit to it, merge it or rebase it.
- Working branches: one per change, created from `origin/main`, named
  `<type>/<short-description>`, where `<type>` is a Conventional Commits type:
  `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`,
  `style` or `revert` (e.g. `feat/kitty-font`).

Never delete a branch, locally or on the remote, without asking the user first.

## Worktrees

All work happens in worktrees under `.worktrees/`, ignored by git, one per
branch and named after it:

```sh
NAME="feat/my-new-feature"
git fetch origin
git worktree add --no-track -b "$NAME" ".worktrees/$NAME" origin/main
```

Use these commands rather than the agent's own worktree tool, which may put
them elsewhere. Once the branch is merged and the user agrees, remove both:

```sh
git worktree remove ".worktrees/$NAME"
git branch -d "$NAME"
```

## Commits

- Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/):
  `type(scope): description`, with `!` before the colon or a `BREAKING CHANGE:`
  footer for a breaking change. The scope is the area touched (`hypr`,
  `omarchy`, `agents`...).
- One commit is one change, as small as it can be.
- An agent may co-sign its commits and PRs with its own name and model. If the
  user opposes it, don't.

## Pull requests

- One PR is one subject. It targets `main`, and its title follows Conventional
  Commits.
- It is merged by the user, with a merge commit: never a squash, which would
  lose the atomic commits, nor a rebase, which would change their hashes.
- Unfinished code worth keeping lives in a draft PR, with the findings in its
  description.

## Tracking

The plan lives in the GitHub issues and the
[Project board](https://github.com/users/XavierBeheydt/projects/16), not in a
file of the repository. Do not create issues ahead of the user's decisions:
propose them. The [roadmap](../skills/roadmap/SKILL.md) skill adds one.
