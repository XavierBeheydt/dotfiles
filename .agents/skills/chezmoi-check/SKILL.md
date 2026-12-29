---
name: chezmoi-check
description: Check a change to the chezmoi source state without touching $HOME. Use before committing a change under home/, or to test a branch.
---

# Check the source state

Run from the root of the worktree. Nothing here writes to `$HOME`.

## 1. Compare with the machine

```sh
chezmoi --source . diff --exclude scripts
```

Only the intended differences appear; none after saving a local change.

## 2. Apply on a copy of a stock install

```sh
T=$(mktemp -d)
cp -a /etc/skel/.bash* /etc/skel/.config "$T/"
chezmoi --source . --destination "$T" --persistent-state "$T/.state.boltdb" \
  apply --force --exclude scripts,externals
```

It ends without an error, and the changed files in `$T` are the expected ones.
Remove `$T` afterwards.

## 3. Check the scripts

```sh
for f in home/.chezmoiscripts/*.tmpl; do
  chezmoi --source . execute-template < "$f" | bash -n
done
```

## 4. Look for personal data and secrets

```sh
git grep -nIiE "/home/|$(git config user.email)|private key|(token|secret|password|api_?key)[\"' ]*[:=]" -- home | grep -v Copyright
```

Every hit must be explained or removed.
