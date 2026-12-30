<p align="center">
  <img src="docs/screenshots/home.png" alt="Home with an illustrated clock, weather, live shortcuts and media controls" width="720">
</p>

<h1 align="center">Control Center</h1>

<p align="center"><em>A Noctalia-style control center for the Omarchy bar.</em></p>

<p align="center">
  One panel for sound, network, Bluetooth, displays, weather, notifications,
  power and session, drawn in your current Omarchy theme.
</p>

---

## Find a control

Press `/` on any page or click **Find a control** on Home. Type to filter,
use the arrow keys to select a result and press Enter to run it. Esc returns
to the page you came from. Search stays local.

| Try typing | Result |
|---|---|
| `volume 35` | Set output to 35% |
| `mic 70` | Set microphone input to 70% |
| `brightness 60` | Set the focused display to 60% if supported |
| `power` | Open Power or pick a profile |
| `dnd` | Toggle Do Not Disturb |
| `wallpaper` | Find Appearance and the background controls |
| `reboot` | Open Session with no action armed |

Audio accepts 0–100 and brightness accepts 1–100. Unsupported levels and
invalid percentages produce no results.

## Make Home yours

Press `e` on Home or use the sliders icon at the top of the sidebar. Click to
add or remove shortcuts. The numbers show their order. Right-click a shortcut
to put it first. Keep one to twelve shortcuts. Use the arrow keys and Space
to choose, Enter to save, or Esc to discard the draft.

**Use configured order** followed by **Save** restores your widget's
`shortcuts` setting or the built-in defaults. The editor stores only shortcut
IDs in `$XDG_STATE_HOME/omarchy/control-center-shortcuts.json` (normally
`~/.local/state/omarchy/control-center-shortcuts.json`). It leaves
`shell.json` untouched.

## Using Control Center

- Wi-Fi, Bluetooth, brightness, night light,
  idle, power profiles, battery limits and session actions go through Omarchy's
  commands. Media, audio, displays, battery and networking use the shell's own
  Quickshell models.
- Right-click empty bar space to center the panel on the pointer. The panel
  stays inside the screen margins. Either mouse button on the bar icon toggles
  the panel at the icon. An outside click dismisses it.
- Each open starts on Home or the first visible page if Home is hidden.
- Drag a sidebar tab up or down to move it. The new order is saved to
  `~/.local/state/omarchy/control-center/tab-order.json` and restored on the
  next open and after a shell restart.
- The footer gear opens [OmaSettings](https://github.com/ipkalid/omarchy-settings)
  when the `omasettings` command is installed.
- For panel links, Wi-Fi credentials, and Bluetooth pairing, keep the
  corresponding built-in Omarchy widget enabled in the bar layout.

## Pages

| Page | What it does |
|---|---|
| Home | Profile, control search, illustrated clock and weather, paired sliders, customizable shortcuts and media controls |
| Audio | Output and input volume, mute, device lists, link to the mixer |
| Network | Wi-Fi toggle, current link, scan list, wired indicator, link to Omarchy's network panel |
| Bluetooth | Adapter toggle, connected and paired devices, scan, connect/disconnect |
| Notifications | Do Not Disturb, expandable history, urgent filter, replay and dismiss, test notification |
| Power | Battery status, health, cycles and charge limits where supported, power profiles, keep awake, live CPU, memory and network telemetry, and machine info |
| Appearance | Wallpaper preview, theme and background pickers, next background, workspace layout, window opacity, corners, gaps, animations, bar background and dock visibility |
| Session | Lock immediately. Click twice to restart the shell, suspend, log out, restart the machine, or shut down |

## A closer look

The screenshots use the Catppuccin theme and sample data.

| Command search | Shortcut editor |
|:---:|:---:|
| <img src="docs/screenshots/commands.png" alt="Power search results" width="420"> | <img src="docs/screenshots/shortcuts.png" alt="Choose shortcuts in order" width="420"> |

| Audio | Power |
|:---:|:---:|
| <img src="docs/screenshots/audio.png" alt="Audio page" width="420"> | <img src="docs/screenshots/power.png" alt="Power page" width="420"> |

## Install

The plugin id is `iggut.control-center`. It requires an Omarchy Quattro shell
with third-party plugin support. See [Dependencies](#dependencies) for optional
commands.

```sh
omarchy plugin add https://github.com/iggut/omarchy-control-center.git --enable
```

`omarchy plugin add` validates the manifest, copies the plugin into Omarchy's
plugin directory, and enables the widget. Without `--enable`, enable it later
with `omarchy plugin enable iggut.control-center` and `omarchy restart shell`.

To open or dismiss the control center from a terminal or keybinding on the
focused monitor, use Omarchy's shell IPC.

```sh
omarchy-shell shell summon iggut.control-center
omarchy-shell shell hide iggut.control-center
```

On Home, the chevrons on Wi-Fi, Bluetooth, Audio, DND and Power
open their pages without toggling anything. Right-click works at any width.
Click the brightness button to open Omarchy's display panel, the clock card to
open Omarchy's calendar, or the weather tile to open Omarchy's weather popup.
On the media card, drag or scroll the seek bar on supported MPRIS players; when
multiple players are running, click the player pill to cycle or right-click it
to return to automatic selection.

On Home, click the speaker or microphone to mute it. Right-click either icon
for Audio, or right-click its slider to mute. When brightness control is
unavailable, the microphone takes its place if an input is present.

With no media player, the bottom strip offers theme and wallpaper controls.
The banner follows your desktop wallpaper. Click the time for the calendar,
the weather for the forecast, or the picture between them for Appearance.

All tabs share the same frame, which grows to fit extra rows of shortcuts. Long device lists and notification
history use page arrows. Expanding a notification gives it the full reading
area; Show less returns to the same pair of notifications.

## Keyboard

- Up/Down (or `k`/`j`) walks the sidebar.
- Left/Right (or `h`/`l`) moves among Home shortcuts or Wi-Fi and Bluetooth
  rows. On Audio and Power it changes output volume or the power profile. On
  Appearance, Right advances the background.
- Enter or Space runs the current page's main action where available. On Home,
  Shift+Enter or a right-click on a shortcut opens its page or built-in panel
  (or cycles media players / advances the background for Music and Appearance).
- `r` refreshes brightness and weather on Home, Wi-Fi link status on Network,
  battery and system stats on Power, and appearance state on Appearance. `m`
  toggles output mute from any page.
- Tab and Shift+Tab switch to the neighbouring bar panel. Esc closes.

## Settings

Put options in the widget's entry under `bar.layout` in
`~/.config/omarchy/shell.json`. The same entry accepts either the widget ID
alone or this object.

```json
{
  "id": "iggut.control-center",
  "width": 760,
  "sidebar": "compact",
  "banner": "auto",
  "hiddenTabs": ["notifications"],
  "tabOrder": ["home", "audio", "network", "appearance", "session"],
  "shortcuts": ["wifi", "bluetooth", "audio", "appearance", "power", "session"],
  "showShortcutLabels": true,
  "avatar": "/home/me/Pictures/avatar.png"
}
```

- `hiddenTabs` accepts `home`, `audio`, `network`, `bluetooth`,
  `notifications`, `power`, `appearance`, and `session`. If all pages are
  hidden, Home stays available.
- `tabOrder` is an optional starting order for the sidebar; tabs it omits are
  appended in their default order. Dragging a tab saves the new order to
  `~/.local/state/omarchy/control-center/tab-order.json`, which takes
  precedence over `tabOrder` once it exists.
- `shortcuts` picks the home grid (up to 12 of `wifi`, `bluetooth`,
  `nightlight`, `dnd`, `caffeine`, `audio`, `appearance`, `power`, `session`,
  `media`, `weather`, `time`, `display`). Legacy `wallpaper` maps to
  `appearance`.
- `showShortcutLabels` turns shortcut labels and status text on or off.
- `banner` accepts `"auto"` (default, wallpaper with optional animation),
  `"wallpaper"` (always a still) or `"orbit"` (the theme-colored illustration
  shown in the screenshots).
- `avatar` is an absolute path; `~/.face` is used otherwise.
- `width` is the panel width in logical pixels (600–1000, default 700).
- `sidebar` accepts `"compact"` (icons, default), `"full"` (icons and labels),
  or `"none"`. Arrow keys still switch pages when the sidebar is hidden.

## Animated wallpaper

If your wallpaper has a companion video, for example `sky.webp` and
`loops/sky.mp4` in the same collection, run the helper from this repository
once for the current background or pass paths to several stills.

```sh
tools/prepare-banner
tools/prepare-banner ~/.config/omarchy/backgrounds/catppuccin/*.webp
```

The helper makes silent 960×360 copies at up to 30 fps in
`$XDG_CACHE_HOME/omarchy/control-center/banners` (normally under `~/.cache`).
Run it again after replacing a still or its loop. The panel never transcodes
video. Playback starts from the beginning when the banner becomes visible,
independently of the desktop player, and stops when you leave Home or close
the panel. With reduced motion or no prepared loop, the still stays visible.

### Hardware playback on mixed-GPU desktops

If Qt reports `EGL_BAD_MATCH` or fails to import VA-API frames, the decoder
and shell may have selected different GPUs. On a Wayland shell using OpenGL,
you can build a small optional player from this checkout.

```sh
tools/build-banner-player
omarchy restart shell
```

This installs the player under `~/.local/lib/omarchy-control-center/banner-v1`.
It uses libmpv with the shell's own Wayland display and OpenGL context.
It runs in the existing shell process and requests a repaint when a frame
arrives. It does not change your system graphics settings, start an external
player, or load your mpv configuration. libmpv requires the C numeric locale,
so the native player sets `LC_NUMERIC` to `C` inside the running shell process
on first use. Qt still formats the UI using your selected locale.
The next shell restart picks up
changes to the native module. Rebuild it after incompatible Qt or mpv updates.

To return to Qt Multimedia, move the `banner-v1` directory out of that path
and restart the shell. To keep the wallpaper static, set `"banner": "wallpaper"`.

## Dependencies

- An Omarchy Quattro shell with third-party plugin support.
- Optional animation uses `ffmpeg` to prepare loops. Qt Multimedia
  (`qt6-multimedia-ffmpeg` on Arch) is the default player.
- The optional native player needs a VA-API driver, `mpv`, `qt6-base`,
  `qt6-declarative`, `pkgconf` and a C++17 compiler. Only the build step
  needs the compiler and `pkgconf`.
- Omarchy's own commands: `omarchy-network-wifi`, `omarchy-bluetooth`,
  `omarchy-audio-output-set-default`, `omarchy-audio-input-set-default`,
  `omarchy-monitor-state`, `omarchy-brightness-display`,
  `omarchy-toggle-nightlight`, `omarchy-toggle-idle`,
  `omarchy-toggle-animations`, `omarchy-hyprland-workspace-layout-default`,
  `omarchy-hyprland-window-transparency`, `omarchy-hyprland-corners`,
  `omarchy-hyprland-window-gaps-toggle`, `omarchy-hyprland-toggle-enabled`,
  `omarchy-hyprland-animations-off`, `omarchy-bar`, `omarchy-dock`,
  `omarchy-weather-status`, `omarchy-weather-icon`, `omarchy-battery-status`,
  `omarchy-battery-limit`, `omarchy-powerprofiles-set`,
  `omarchy-notification-send`, `omarchy-shell`, and `omarchy`.
- Optional: `omasettings` for the footer gear link.
- Omarchy's built-in network, Bluetooth, display, clock, power, and weather
  widgets for their own panels (credentials, pairing, arrangement, and full
  weather forecast). Keep those widgets enabled in the bar layout if you use
  those flows.

## Remove

```sh
omarchy plugin remove iggut.control-center
rm -rf ~/.local/state/omarchy/control-center
```

The second command is optional and clears the sidebar order saved by dragging
tabs. The separate `~/.local/state/omarchy/control-center-shortcuts.json`
holds any saved shortcut order. Settings you added under `bar.layout` in `~/.config/omarchy/shell.json`
are left for you to edit.
The optional native player and the prepared videos are stored separately
in the user library and cache directories described above.

## License

MIT. See [LICENSE](LICENSE).

## Development

When developing in a separate checkout, copy the runtime files to the real
directory under `~/.config/omarchy/plugins`. Run this from the checkout root.

```sh
rsync -a manifest.json BarWidget.qml Panel.qml PlainText.qml \
  Glyphs.js Sanitize.js Stats.js Tabs.js components i18n pages \
  ~/.config/omarchy/plugins/iggut.control-center/
omarchy restart shell
```

Run the manifest validation, helper and translation tests, and QML preview from
the checkout root.

```sh
omarchy plugin validate .
node --test *.test.mjs
omarchy agent look plugin . --set preload=true
```

`preload=true` builds the page contents during the preview so QML binding errors
can surface. The image shows the bar icon. Verify window placement and click
behavior separately against the running shell after a restart. See
[AGENTS.md](AGENTS.md) for the integration details.

## Thanks

- The [Noctalia](https://github.com/noctalia-dev/noctalia) developers, whose
  control center this layout follows.
- [Khalid Alhazmi](https://github.com/ipkalid) and the
  [OmaSettings](https://github.com/ipkalid/omarchy-settings) contributors, whose
  settings app raised the bar for this plugin.
