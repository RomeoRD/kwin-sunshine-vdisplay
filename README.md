# kwin-sunshine-vdisplay

Automatic virtual display management for **Sunshine** on **KDE Plasma Wayland**, enabling correct resolution and aspect ratio streaming to any Moonlight client — no dummy HDMI plug required.

> Based on the original guide by [u/Koiut on Reddit](https://www.reddit.com/r/MoonlightStreaming/comments/1tg1dnc/guide_sunshine_on_kde_wayland_virtual_display/)

---

## The problem

If you stream from a multi-monitor setup (or an ultrawide) to a device with a different aspect ratio (iPad, phone, 16:9 TV...), Moonlight crops or squishes the image. The clean fix is to create a virtual display at the exact resolution the client requests, stream that instead, and tear it down when the session ends.

## Why not other capture methods?

| Method | Problem |
|---|---|
| `wlroots` capture | Not supported on KDE, only Hyprland/Sway |
| `kms` capture | Cannot see virtual displays (krfb-virtualmonitor creates a Wayland display, not a DRM output) |
| EDID kernel injection | Works but requires kernel parameters and initramfs changes |

## The solution: kwin capture + krfb-virtualmonitor

Sunshine's `kwin` capture method uses the native KDE screencasting API (`xdg-desktop-portal-kde`), which sees everything KWin sees — including virtual displays created by `krfb-virtualmonitor`. No kernel hacks, no physical ports used.

---

## Requirements

- KDE Plasma on Wayland
- Sunshine (latest stable)
- `krfb` and `kscreen` packages

```bash
# Arch
sudo pacman -S krfb kscreen

# Ubuntu/Debian
sudo apt install krfb
```

---

## Installation

### 1. Set capture method to kwin in Sunshine

In the Sunshine web UI (`https://your-ip:47990`) → **Configuration** → **Advanced** → **Force Capture Method** → `kwin`

### 2. Install the scripts

```bash
cp sunshine-start-vmon.sh ~/.local/bin/sunshine-start-vmon.sh
cp sunshine-stop-vmon.sh ~/.local/bin/sunshine-stop-vmon.sh
chmod +x ~/.local/bin/sunshine-start-vmon.sh
chmod +x ~/.local/bin/sunshine-stop-vmon.sh
```

### 3. Add a new app in Sunshine

In the Sunshine web UI → **Applications** → **Add new app**:

| Field | Value |
|---|---|
| Name | `Steam Virtual` (or any name) |
| Prep command (Do) | `/home/YOUR_USER/.local/bin/sunshine-start-vmon.sh` |
| Prep command (Undo) | `/home/YOUR_USER/.local/bin/sunshine-stop-vmon.sh` |
| Command | `setsid steam steam://open/bigpicture` (or any app) |

> Replace `YOUR_USER` with your actual username.

---

## How it works

1. Moonlight connects → Sunshine injects `SUNSHINE_CLIENT_WIDTH` / `SUNSHINE_CLIENT_HEIGHT` / `SUNSHINE_CLIENT_FPS`
2. The start script detects all connected physical monitors dynamically
3. A virtual display is created at exactly the client's resolution
4. All physical monitors are disabled → only the virtual display is active
5. Sunshine (kwin mode) captures it and streams to the client at the correct aspect ratio
6. On disconnect → the stop script kills the virtual display and restores all physical monitors and the previous primary

## Multi-monitor support

The scripts are fully dynamic — they detect all connected outputs automatically using `kscreen-doctor`. No hardcoded monitor names. Works with any number of screens.


---

## Credits

Original concept and guide: [u/Koiut — r/MoonlightStreaming](https://www.reddit.com/r/MoonlightStreaming/comments/1tg1dnc/guide_sunshine_on_kde_wayland_virtual_display/)

Scripts adapted and improved with the assistance of [Claude](https://claude.ai) (Anthropic) — multi-monitor dynamic detection, ANSI stripping, and primary display restoration.
