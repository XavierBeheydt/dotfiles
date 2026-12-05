# Game streaming (workstation -> Steam Deck / TV / iPad)

Goal: play the workstation's games, or use a spare "extra screen", from a
Steam Deck, a TV or an iPad, at the client's own resolution and aspect
ratio -- even though the real monitors are a 32:9 ultrawide and a portrait
4K. Works with the real monitors off.

Status: **first iteration, not yet tested on hardware.** Steam Remote Play
(native Steam, PipeWire capture) on a Hyprland headless output. A more
dynamic setup (Sunshine + Moonlight, per-client resolution) is the planned
follow-up, see [Next](#next).

## How it works

- `hypr-stream up [mode]` creates a headless Hyprland output named `stream`
  (`hyprctl output create headless stream`) and sets its resolution. It
  lives far off to the right (`10000x0`) so the cursor never reaches it.
- `hypr/streaming.lua` holds the static part: default mode and a named
  workspace `stream` pinned to that output.
- Steam Remote Play captures through the xdg-desktop-portal ScreenCast
  portal (PipeWire) and asks which screen to share on every launch, with no
  way to remember the choice. `xdph-picker` (set as
  `screencopy:custom_picker_binary` in `hypr/xdph.conf`) answers that
  prompt with the `stream` output while it exists, and delegates to the
  stock `hyprland-share-picker` otherwise.
- `hypr-stream down` removes the output and restores the normal picker.

## Usage

```bash
hypr-stream up deck       # 1280x800@60; also: tv, tv4k, ipad, or WxH[@HZ]
hypr-stream mode 1920x1080@60
hypr-stream status
hypr-stream down
```

Then, on the workstation:

1. Start Steam with PipeWire capture: `steam -pipewire` (the
   `-pipewire-dma-buf` variant is faster but breaks more often).
2. Steam > Settings > Remote Play: enable it.
3. Move the game / Big Picture to workspace `stream` (e.g. the move binds,
   or `hyprctl dispatch 'hl.dsp.window.move({ workspace = "name:stream" })'`).

On the Steam Deck, the PC shows up in the library's device list; pick it and
start the game.

Caveat: while `hypr-stream up` is active, **every** screencast (OBS,
browser, Discord...) is answered with the `stream` output. Use
`hypr-stream up --no-pick` to keep the normal picker.

## Testing against the live config

Repo files are copies, not symlinks, and the live `~/.config/hypr` is newer
than the repo, so do **not** overwrite it with the repo's `hyprland.lua`.
Copy only the new files, then wire them in by hand:

```bash
repo=<path to your dotfiles checkout>   # branch claude/project-thread-2mfhn9
install -Dm755 "$repo"/home/.local/bin/{hypr-stream,xdph-picker} -t ~/.local/bin
install -Dm644 "$repo"/home/.config/hypr/streaming.lua -t ~/.config/hypr
install -Dm644 "$repo"/home/.config/hypr/xdph.conf -t ~/.config/hypr   # skip if you already have one
echo 'require("hypr.streaming")' >> ~/.config/hypr/hyprland.lua        # or add it next to require("hypr.monitors")
systemctl --user restart xdg-desktop-portal-hyprland
hyprctl reload
```

## Untested assumptions (verify first)

- `hyprctl eval 'hl.monitor({...})'` applies a monitor rule at runtime on
  the installed Hyprland (Lua config). If not, fall back to the Lua config
  reload or `hyprctl keyword monitor`.
- xdph resolves `custom_picker_binary = xdph-picker` through the service's
  `PATH` (no absolute path on purpose, the home directory differs per
  machine), and the
  `[SELECTION]r/screen:<name>` reply (layout taken from xdph's
  `ScreencopyShared.cpp`) is enough for Steam to start capturing.
- NVIDIA (RTX 4090): PipeWire capture of a headless output; try
  `-pipewire` first, then `-pipewire-dma-buf`.
- Behaviour with the physical monitors in DPMS off / suspended (see
  `hypridle.conf`: sleep after 10 min would also kill the stream).

## Next

Dynamic per-client setup: Sunshine with `capture = wlr` on the same
headless output, `SUNSHINE_CLIENT_WIDTH/HEIGHT/FPS` in a `global_prep_cmd`
hook calling `hypr-stream up|mode|down`, Moonlight on the Deck and iPad.
Known risks: Sunshine reads `output_name` once at startup, and a Hyprland
freeze at the end of a `wlr` capture session was reported
([forum](https://forum.hypr.land/t/terminating-a-sunshine-session-makes-hyprland-temporarily-unresponsive/169)).
