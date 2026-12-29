# chezmoi

Rules for `home/`. Documentation: <https://www.chezmoi.io>.

## What to track

- Only files that differ from stock Omarchy, so its updates keep working. The
  references are `/etc/skel` and `/usr/share/omarchy/config`.
- Not the files an app generates or rewrites all the time: state, caches,
  sessions, logs.
- An Omarchy plugin or theme is an entry in `.chezmoiexternal.toml`, not a
  copy.
- A package goes in `packages.common`, or in `packages.hosts.<hostname>` when
  it depends on the hardware.

## Templates

Name, email, phone and home directory are `{{ .name }}`, `{{ .email }}`,
`{{ .phone }}` and `{{ .chezmoi.homeDir }}`. `chezmoi init` reads the first three
from a Bitwarden identity, or asks for them when `bw` is missing. Make a file a template only when it needs one:
`chezmoi re-add` skips templates.

## Secrets

Use the Bitwarden functions, with the item id:

```
{{ (bitwarden "item" "<item-id>").login.password }}
{{ bitwardenAttachment "<file>" "<item-id>" }}
```

## Applying

`chezmoi apply` writes to the user's live `$HOME`: show `chezmoi diff` and get
the user's agreement first.
