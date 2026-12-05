# Game streaming (workstation -> Steam Deck / TV / iPad)

Goal: play the workstation's games from a Steam Deck, a TV or an iPad at the
client's own resolution and aspect ratio, even though the real monitors are
a 32:9 ultrawide and a portrait 4K, and even with the monitors off.

## Current approach: Steam in a headless gamescope (`steam-stream`)

Steam Remote Play on Wayland captures through PipeWire and asks which
screen to share. With the 32:9 + portrait desktop, that gave a squashed
image and games straddling both monitors (tried with a headless Hyprland
output and `steam -pipewire`; dropped).

What works: run Steam itself inside a headless gamescope of the client's
size. Remote Play then streams one fullscreen Big Picture session at exactly
that resolution, launcher animations and games included.

```bash
steam-stream start            # deck (1280x800), the default
steam-stream start tv         # 1920x1080;  also tv4k, ipad, tv@120, WxH[@HZ]
steam-stream start deck -- --mangoapp   # extra gamescope args after "--"
steam-stream status
steam-stream stop
```

- `start` shuts desktop Steam down (there is only one Steam instance), then
  runs `gamescope --backend headless -W w -H h -w w -h h -e -- steam -gamepadui`
  as a transient user unit named `steam-stream`.
- Desktop Steam is relaunched automatically when the session ends: `stop`,
  or quitting Steam from the client.
- Then connect from the Deck as usual (Steam on the Deck lists the PC under
  Remote Play).

Requires `gamescope` (in `pkg.list`).

### Performance tuning during a session

`start` also tunes the workstation, `stop` / session end undoes it:

- **Scheduler:** `scxctl switch -s scx_lavd -m gaming` (falls back to
  `scxctl start` when no sched_ext scheduler is running). On session end,
  `scxctl restore` puts back the default scheduler from scx_loader's
  configuration. Needs `scx-scheds` + `scx-tools` (both in `pkg.list`). Pick
  another scheduler with `STEAM_STREAM_SCX_SCHED=scx_bpfland`, disable with
  `STEAM_STREAM_SCX_SCHED=`.
- **CPU power profile:** the gamescope process is wrapped in
  `powerprofilesctl launch -p performance`, so power-profiles-daemon holds
  the `performance` profile only while it runs and reverts by itself, with
  no state to save. Skipped when the driver doesn't offer `performance`
  (`powerprofilesctl list`). Disable with `STEAM_STREAM_PERF=0`.
- **Not done: NVIDIA performance mode.** PowerMizer goes through
  `nvidia-settings`, which needs an X display and is unreliable under
  Wayland; `nvidia-smi -lgc` needs root. Worth testing by hand first.

Neither tool is verified live yet: `scxctl` exit codes when switching with no
scheduler running, and the `scx_lavd` name on the installed `scx-scheds`
(`scxctl list`).

### Where things run

While a session is up, the whole Steam client runs **inside** gamescope:
Big Picture, and every game it launches (they are child processes of that
Steam). Nothing appears on the real monitors, and nothing from the normal
desktop is streamed. Desktop apps (browser, terminal...) keep running on the
desktop, just not visible to the client. Desktop Steam is a different
process that is only brought back after the session ends.

### The switch is manual for now

`steam-stream start` has to run *before* the client connects: the Deck can
only reach whichever Steam is currently running, so it cannot trigger the
switch itself. Run it from a keybind or a terminal (or over SSH from the
Deck). Triggering it when a client connects needs a host that can run a
hook on connect: that is what Sunshine's `global_prep_cmd` does (see
[Next](#next)).

### Steam host options (Remote Play > Advanced Host Options)

- Enable hardware encoding: yes (NVENC).
- "Use NVFBC capture on NVIDIA GPU": leave **off** here. NvFBC is an X11
  capture path with no Wayland support (Sunshine's docs say the same for its
  `nvfbc` mode), and gamescope headless hands Steam its frames through
  PipeWire instead. Not benchmarked: if you want to be sure, toggle it
  once and compare the performance overlay.

## Known limitations

- Resolution is chosen at `start`, not negotiated per client.
- Desktop Steam is unavailable while a session runs.
- Input latency noticeably higher than Sunshine/Moonlight on Windows.
  Remote Play on Wayland copies frames via PipeWire; NVIDIA + gamescope
  headless is a fragile combination
  ([gamescope#1984](https://github.com/ValveSoftware/gamescope/issues/1984)).

### Latency tips for Remote Play (general advice, not benchmarked here)

- Host: Steam > Settings > Remote Play > Advanced Host Options: enable
  hardware encoding (NVENC).
- Client (Deck): Advanced Client Options: try hardware decoding (some Linux
  clients crashed with it, so test it), and show the performance
  information overlay to see encode / network / decode time.
- Network: PC on Ethernet, Deck on 5/6 GHz Wi-Fi close to the router (or
  wired through a USB adapter).
- Cap the bitrate (20-30 Mb/s is plenty at 1280x800) and the game at
  60 fps to leave GPU headroom for encoding.

## Sunshine + Moonlight test procedure

Why: Sunshine (NVENC, low-latency pipeline) felt clearly smoother than
Steam Remote Play on the same Wi-Fi 5 GHz network, so the network is not the
main suspect. Caveat: that comparison was on a Windows host; the Linux
capture path is different, so step 1 measures it before anything is built.
Each step isolates one question; stop at the first one that fails.

All Hyprland commands below use the Lua dispatch syntax and are **not yet
verified** on the installed version.

1. **Install and pair** (Sunshine alone, plain desktop stream):

   ```bash
   paru -S sunshine-bin        # AUR; check `sunshine --version` is recent
   sudo usermod -aG input "$USER"   # then log out/in
   systemctl --user enable --now sunshine
   # web UI: https://localhost:47990 (create the admin login on first visit)
   ```

   On the Deck (desktop mode > Discover): install **Moonlight**
   (`com.moonlight_stream.Moonlight`), add the PC, enter the PIN in the web
   UI > PIN. Moonlight settings: hardware decoding, HEVC or H.264 (not AV1:
   the Deck LCD likely has no hardware AV1 decode), bitrate 30-40 Mb/s, V-Sync
   and frame pacing off. Stream "Desktop". Look at
   `journalctl --user -u sunshine -f` for the encoder (`nvenc`) and the
   capture method. **Compare latency with Remote Play first**; the picture
   will be the squashed 32:9 desktop, that is expected at this step.

2. **Virtual output + `wlr` capture:**

   ```bash
   hyprctl output create headless stream
   hyprctl eval 'hl.monitor({ output = "stream", mode = "1280x800@60", position = "10000x0", scale = 1 })'
   # ~/.config/sunshine/sunshine.conf
   #   capture = wlr
   #   encoder = nvenc
   #   output_name = stream
   systemctl --user restart sunshine
   hyprctl dispatch 'hl.dsp.exec_cmd("[monitor stream] kitty")'
   ```

   Sunshine reads `output_name` once at startup, so the output must exist
   before it starts. The log should list `stream` among detected displays.
   Stream "Desktop": the Deck shows the virtual output with a terminal.
   Watch for the Hyprland freeze when ending the session (known issue with
   `wlr` capture, see below).

3. **Steam in gamescope on the virtual output** (nested, not headless: a
   headless gamescope is not a display Sunshine can capture):

   ```bash
   steam -shutdown
   hyprctl dispatch 'hl.dsp.exec_cmd("[monitor stream; fullscreen] gamescope -W 1280 -H 800 -w 1280 -h 800 -e -- steam -gamepadui")'
   ```

   Stream "Desktop" again: Big Picture should fill the Deck's screen. This
   is the same picture `steam-stream` produces for Remote Play, but
   carried by Sunshine.

4. **Automate** (only if 1-3 pass): a Sunshine app whose prep command
   creates the output and starts gamescope from the client's request, then
   tears everything down:

   ```json
   {
     "name": "Steam (gamescope)",
     "prep-cmd": [{
       "do": "steam-stream start ${SUNSHINE_CLIENT_WIDTH}x${SUNSHINE_CLIENT_HEIGHT}@${SUNSHINE_CLIENT_FPS}",
       "undo": "steam-stream stop"
     }]
   }
   ```

   This needs `steam-stream` to learn a nested backend (create the headless
   output at the requested size, run gamescope on it, point Sunshine's
   `output_name` at it). Not written yet.

## Next

Known risks for the Sunshine route: Sunshine reads `output_name` once at
startup; a Hyprland freeze at the end of `wlr` capture sessions was reported
([forum](https://forum.hypr.land/t/terminating-a-sunshine-session-makes-hyprland-temporarily-unresponsive/169)),
and the KMS workaround does not capture virtual outputs; `wlr` capture with
NVENC on NVIDIA is unconfirmed; Sunshine captures one output at a time.
