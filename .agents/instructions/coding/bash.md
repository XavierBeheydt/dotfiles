# Bash style

Applies to every Bash script and sourced Bash file in the repo. Modeled on
Omarchy.

- Bash 5. Shebang `#!/bin/bash`, never `#!/usr/bin/env bash`. Sourced files
  (libraries, migrations) have no shebang.
- Two spaces for indentation, no tabs.
- `[[ ]]` for string and file tests, `(( ))` for numeric tests.
- In `[[ ]]`, don't quote variables, but do quote string literals:
  `[[ $branch == "dev" ]]`.
- Prefer `(( count < 50 ))` over `[[ $count -lt 50 ]]`.
- Quote every string and every expansion outside `[[ ]]`: `"$dir"`, never
  `$dir`. Use braces only when needed (`"${dir}_old"`, `"${arr[@]}"`,
  `"${var:-default}"`). Quote paths containing spaces instead of escaping
  them: `"$dir/Disk Usage.desktop"`, not `$dir/Disk\ Usage.desktop`.
- Blocks put the keyword on the opening line and the body on its own
  indented lines:

  ```bash
  if [[ -f $file ]]; then
    source "$file"
  fi

  for dir in "${dirs[@]}"; do
    mkdir -p "$dir"
  done
  ```

- One line when the condition and the action are both short. `&&` / `||` is
  fine as a ternary when the actions are simple and the first one cannot
  fail (otherwise `||` fires too):

  ```bash
  [[ -f $file ]] && source "$file"
  (( count > 0 )) && label="items" || label="none"
  ```

- Prefer a full `if`/`else` for two-path control flow that is not a short
  one-liner; don't rely on `exec` or `exit` in one branch to make the
  following statements unreachable.
