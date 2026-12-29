# AI Agents Instructions

Personal configuration for [Omarchy](https://omarchy.org), managed with
[chezmoi](https://www.chezmoi.io). The repo is public.

## The Eleven Commandments

For every agent, on every task:

1. Thou shalt state thy assumptions, and ask when unsure.
2. Thou shalt present every interpretation of a request, and never pick one
   silently.
3. Thou shalt propose the simpler solution when one exists, even against the
   user's idea.
4. Thou shalt stop and ask when something is unclear, saying exactly what.
5. Thou shalt do only what is asked: no hidden feature, no extra option or
   flexibility.
6. Thou shalt not handle errors that cannot happen.
7. Thou shalt be concise and compact, in writing and in code, without
   repetition, and rewrite in 50 lines what thou wrote in 200.
8. Thou shalt let the code explain itself, without an avalanche of comments:
   a comment says why, never what, and never repeats a rule of the
   instructions.
9. Thou shalt follow the coding rules strictly. Where none exists, thou shalt
   neither invent one nor mix styles, but ask, and the rule gets added to
   `.agents/`.
10. Thou shalt not touch code next to the change, nor refactor working code,
    unless that is the request.
11. Thou shalt stay agnostic: nothing specific to a person or a machine
    (name, email, path, host) is hardcoded, the copyright line and the
    per-host package lists aside; read it from the chezmoi data.

## Security

Never commit a secret, even encrypted: it stays in Bitwarden, and a template
holds a reference to it (see [chezmoi.md](.agents/instructions/chezmoi.md#secrets)).
Don't print or repeat a secret in a reply, and don't open a secret file unless
the task needs it. If a secret leaks, stop and tell the user: it must be
rotated, deleting the commit is not enough.

Never run a command as root. Give the user the exact command and what it does,
and ask them to run it.

## Language

English is the language of the repo: code, comments, docs, commits, PRs and
issues. Interactive exchanges with the user use the user's language.

## Instructions

Read the matching page before acting:

| Before                                         | Read                                                         |
| ---------------------------------------------- | ------------------------------------------------------------ |
| Any git, branch, commit, PR or issue operation | [repo-workflow.md](.agents/instructions/repo-workflow.md)    |
| Creating a file or a directory                 | [repo-layout.md](.agents/instructions/repo-layout.md)        |
| Changing anything in `home/`                   | [chezmoi.md](.agents/instructions/chezmoi.md)                |
| Editing a Bash script                          | [coding/bash.md](.agents/instructions/coding/bash.md)        |

## Skills

Procedures live in `.agents/skills/<name>/SKILL.md`; use the matching one
instead of improvising the commands:

- [chezmoi-save](.agents/skills/chezmoi-save/SKILL.md): bring changes made in
  `$HOME` into the repo.
- [chezmoi-check](.agents/skills/chezmoi-check/SKILL.md): check a change to
  `home/` before committing it.
- [bash-lint](.agents/skills/bash-lint/SKILL.md): lint Bash with shellcheck.
- [roadmap](.agents/skills/roadmap/SKILL.md): add an item to the roadmap.

## Header Comment

Every source or config file written for this repo starts with
`Copyright (c) <year> <name> <<email>>` in the file's comment syntax, after the
shebang if there is one. Name and email come from `git config`. Markdown,
formats without comments, and files that come from Omarchy or another tool
have none.
