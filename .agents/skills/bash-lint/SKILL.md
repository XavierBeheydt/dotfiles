---
name: bash-lint
description: Lint Bash scripts with shellcheck. Use before committing a change to a Bash script or a shebang recipe.
---

# Bash lint

Run `shellcheck <file>` on each changed script. Config comes from the
project's `.shellcheckrc`; don't disable checks inline without a reason.
