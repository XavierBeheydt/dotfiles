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

## Lighter host: Moonshine + Moonlight (test procedure)

Remote Play showed inconsistent input latency, and Sunshine (which felt
smoother on a Windows host) is heavier than wanted. [Moonshine](https://github.com/hgaiser/moonshine)
is a Rust, Moonlight-compatible Linux host: every stream runs in its own
compositor (no monitor needed, the desktop is untouched), with gamescope for
Steam integration, Vulkan Video encoding (NVIDIA RTX supported), gamepads
through uinput, Opus audio. One client at a time.

Not yet verified on this workstation: minimum NVIDIA driver for Vulkan
Video, how the stream resolution maps to the compositor size, exact unit
behaviour. Each step isolates one question.

1. **Install** (Arch AUR, built from source), then input access and re-login
   (commands use `doas`):

   ```bash
   paru -S moonshine
   doas usermod -aG input "$USER"
   getent group moonshine && doas usermod -aG moonshine "$USER"   # blocks sleep during a stream
   ```

2. **Check the GPU** (first thing to read if anything fails):

   ```bash
   moonshine healthcheck
   ```

3. **Start the service** (needs lingering to run apps when logged out):

   ```bash
   doas loginctl enable-linger "$USER"
   doas systemctl enable --now moonshine@"$USER"
   journalctl -u moonshine@"$USER" -f                 # host
   journalctl --user -u moonshine-session.service -f  # per-stream session
   ```

   Config: `~/.config/moonshine/config.toml` (created on first start).
   Control panel: `http://localhost:47990` (this machine only by default).

4. **Close desktop Steam** (only one Steam instance per user, otherwise
   Moonshine's `steam://` launch lands on the desktop):

   ```bash
   steam -shutdown
   ```

   Scanners auto-detect installed apps; if no Steam entry shows up, add one:

   ```toml
   [[application]]
   title = "Steam"
   command = ["/usr/bin/steam", "steam://open/bigpicture"]
   steam_integration = true
   ```

5. **Pair and stream** from the Deck (desktop mode > Discover > Moonlight,
   version 6 or later): add the PC by IP, enter the PIN on the control
   panel's Clients page, then launch "Steam". Moonlight settings: 1280x800,
   60 fps, HEVC or H.264 (not AV1, likely no hardware decode on the Deck LCD),
   hardware decoding, bitrate 30 Mb/s, V-Sync off, "show performance stats".

6. **Report**: `moonshine healthcheck` output, resolution/aspect of Big
   Picture on the Deck, latency feel vs Remote Play (Moonlight stats show
   network and decode times), and the journal if the session did not start.

Follow-ups once it works: a `pre_command` to shut down desktop Steam and to
apply the scheduler/power tuning (see `steam-stream`), and per-client
resolution (Moonshine exposes `MOONSHINE_CLIENT_WIDTH/HEIGHT/FRAMERATE` to
launched apps, which fits a gamescope wrapper).

## Notes on other routes

- Sunshine + Moonlight: same client side; the Linux host captures through
  `wlr`/KMS, reads `output_name` once at startup, and a Hyprland freeze at
  the end of `wlr` capture sessions was reported
  ([forum](https://forum.hypr.land/t/terminating-a-sunshine-session-makes-hyprland-temporarily-unresponsive/169)).
- DIY GStreamer (gamescope PipeWire to NVENC to RTP): video is easy, the
  gamepad return path, audio sync and Wi-Fi loss recovery are the weeks of
  work Moonlight already solved.
