<p align="center">
  <img src="docs/screenshots/home.png" alt="Home with a wallpaper banner, media player, clock, weather and shortcut grid" width="720">
</p>

<h1 align="center">Control Center</h1>

<p align="center"><em>A Noctalia-style control center for the Omarchy bar.</em></p>

<p align="center">
  One panel for sound, network, Bluetooth, displays, weather, notifications,
  power and session, drawn in your current Omarchy theme.
</p>

---

## Using Control Center

- Wi-Fi, Bluetooth, brightness, night light,
  idle, power profiles, battery limits and session actions go through Omarchy's
  commands. Media, audio, displays, battery and networking use the shell's own
  Quickshell models.
- Right-click empty bar space to center the panel on the pointer. The panel
  stays inside the screen margins. Either mouse button on the bar icon toggles
  the panel at the icon. An outside click dismisses it.
- Every open starts on Home, not the last page you viewed. A tab only lasts
  until the panel closes.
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
| Home | Wallpaper and profile, volume and brightness or microphone, playback, clock, weather and quick controls |
| Media | Choose a player or follow playback automatically. Artwork, transport, elapsed time and duration, drag to seek or scroll in five-second steps on supported MPRIS players |
| Audio | Output and input volume, mute, device lists, link to the mixer |
| Display | Brightness on supported displays, night-light toggle, link to Omarchy's display panel |
| Network | Wi-Fi toggle, current link, scan list, wired indicator, link to Omarchy's network panel |
| Bluetooth | Adapter toggle, connected and paired devices, scan, connect/disconnect |
| Weather | Current conditions with live readings, today's hourly strip, five-day forecast, sunrise and sunset, refresh and link to Omarchy's weather panel |
| Date & time | Clock, month grid with ISO weeks, selected day, link to the clock panel |
| Notifications | Do Not Disturb, expandable history, urgent filter, replay and dismiss, test notification |
| Power | Battery status, health, cycles and charge limits where supported, plus power profiles and keep awake |
| Wallpaper | Current background preview, next background, background switcher |
| System | OS, kernel, host, uptime, load, live CPU, memory and network |
| Session | Lock immediately. Click twice to restart the shell, suspend, log out, restart the machine, or shut down |

## A closer look

The screenshots use the Catppuccin theme and sample data.

| Display | Power |
|:---:|:---:|
| <img src="docs/screenshots/display.png" alt="Display page" width="420"> | <img src="docs/screenshots/power.png" alt="Power page" width="420"> |

| Audio | Date & time |
|:---:|:---:|
| <img src="docs/screenshots/audio.png" alt="Audio page" width="420"> | <img src="docs/screenshots/calendar.png" alt="Date and time page" width="420"> |

<p align="center">
  <img src="docs/screenshots/weather.png" alt="Weather page with current conditions, hourly strip, and five-day forecast" width="620">
</p>

<p align="center">
  <img src="docs/screenshots/system.png" alt="The System page with OS details, CPU history, network activity, and memory usage" width="620">
</p>

## Install

This repository is private. Set up Git credentials with read access before
running the installer.
The plugin id is `iggut.control-center`.

```sh
omarchy plugin add https://github.com/iggut/omarchy-control-center.git --enable
```

You can also clone it directly into Omarchy's plugin directory.

```sh
git clone https://github.com/iggut/omarchy-control-center.git \
  ~/.config/omarchy/plugins/iggut.control-center
omarchy plugin enable iggut.control-center
omarchy restart shell
```

To open or dismiss the control center from a terminal or keybinding on the
focused monitor, use Omarchy's shell IPC.

```sh
omarchy-shell shell summon iggut.control-center
omarchy-shell shell hide iggut.control-center
```

On Home, the chevrons on Wi-Fi, Bluetooth, Audio and Music
open their pages without toggling anything. Right-click works at any width.

On Home, click the speaker or microphone to mute it. Right-click either icon
for Audio, or right-click its slider to mute. When brightness control is
unavailable, the microphone takes its place if an input is present.

All tabs share the Session panel’s height. Long device lists, media sources
and notification history use page arrows. Expanding a notification gives it
the full reading area; Show less returns to the same pair of notifications.

## Keyboard

- Up/Down (or `k`/`j`) walks the sidebar.
- Left/Right (or `h`/`l`) moves among Home shortcuts, calendar months, or
  Wi-Fi and Bluetooth rows. On Media, Audio, Display, and Power it changes the
  track, output volume, brightness, or power profile. On Wallpaper, Right
  advances the background.
- Enter or Space runs the current page's main action where available. On Home,
  Shift+Enter or a right-click on a shortcut opens its page if that page is
  visible.
- `r` refreshes brightness on Home or Display, Wi-Fi link status on Network,
  and the data on Weather, Wallpaper, or System. `m` toggles output mute from
  any page.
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
  "hiddenTabs": ["system"],
  "tabOrder": ["home", "audio", "network", "session"],
  "shortcuts": ["wifi", "bluetooth", "audio", "session"],
  "showShortcutLabels": true,
  "avatar": "/home/me/Pictures/avatar.png"
}
```

- `hiddenTabs` accepts `home`, `media`, `audio`, `monitor`, `network`,
  `bluetooth`, `weather`, `time`, `notifications`, `power`, `wallpaper`,
  `system`, and `session`. If all pages are hidden, Home stays available.
- `tabOrder` is an optional starting order for the sidebar; tabs it omits are
  appended in their default order. Dragging a tab saves the new order to
  `~/.local/state/omarchy/control-center/tab-order.json`, which takes
  precedence over `tabOrder` once it exists.
- `shortcuts` picks the home grid (up to 12 of `wifi`, `bluetooth`,
  `nightlight`, `dnd`, `caffeine`, `audio`, `media`, `weather`, `wallpaper`,
  `time`, `power`, `session`).
- `showShortcutLabels` turns the labels under the shortcut icons on or off.
- `avatar` is an absolute path; `~/.face` is used otherwise.
- `width` is the panel width in logical pixels (600–1000, default 700).
- `sidebar` accepts `"compact"` (icons, default), `"full"` (icons and labels),
  or `"none"`. Arrow keys still switch pages when the sidebar is hidden.

## Development

When developing in a separate checkout, copy the runtime files to the real
directory under `~/.config/omarchy/plugins`. Run this from the checkout root.

```sh
rsync -a manifest.json BarWidget.qml Panel.qml PlainText.qml \
  Calendar.js Glyphs.js Sanitize.js Stats.js Tabs.js Weather.js components i18n pages \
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
