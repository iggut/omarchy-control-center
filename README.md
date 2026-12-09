<p align="center">
  <img src="docs/screenshots/system.png" alt="The System page: OS, kernel, host, uptime, CPU and memory graphs, live network throughput" width="620">
</p>

<h1 align="center">Control Center</h1>

<p align="center"><em>A Noctalia-style control center for the Omarchy bar.</em></p>

<p align="center">
  One panel for sound, network, Bluetooth, displays, weather, notifications,
  power and session, drawn in your current Omarchy theme.
</p>

---

## Why it feels native

- **Built on Omarchy's own rails.** Wi-Fi, Bluetooth, brightness, night light,
  idle, power profiles, battery limits and session actions go through Omarchy's
  commands. Media, audio, displays, battery and networking use the shell's own
  Quickshell models.
- **One panel, thirteen pages.** A sidebar of pages, each a focused job, with
  deep flows handed to Omarchy's real panels instead of reimplemented.
- **Opens where you click.** Right-click empty bar space and the card centers on
  the pointer, clamped to the screen. Click the bar icon and it hangs under the
  icon.
- **Keyboard first.** Arrow keys or `hjkl` move between pages and inside them;
  Enter activates, `r` refreshes, `m` mutes, Esc closes.
- **Quiet until opened.** The clock, weather and system timers only run while
  the panel is open.
- **Careful with untrusted text.** Network names, media metadata, notification
  history and command output are sanitized and capped before they are drawn.

## Pages

| Page | What it does |
|---|---|
| Home | Avatar and user card, media summary, clock/date/weather, output slider, shortcut grid |
| Media | Large artwork, transport controls, every MPRIS player |
| Audio | Output and input volume, mute, device lists, link to the mixer |
| Display | Brightness when a writable backlight exists, night-light toggle |
| Network | Wi-Fi toggle, current link, scan list, wired indicator, link to Omarchy's network panel |
| Bluetooth | Adapter toggle, connected and paired devices, scan, connect/disconnect |
| Weather | Omarchy's weather summary, refresh, link to the full forecast |
| Date & time | Clock, month grid with ISO weeks, selected day, link to the clock panel |
| Notifications | Do Not Disturb, notification history, replay and dismiss, test notification |
| Power | Battery ring, health and cycles, charge limit, power profiles, keep awake |
| Wallpaper | Current background preview, next background, background switcher |
| System | OS, kernel, host, uptime, load, live CPU, memory and network |
| Session | Lock immediately; suspend, log out, restart and shut down after a second click |

## A closer look

| Display | Power |
|:---:|:---:|
| <img src="docs/screenshots/display.png" alt="Display page" width="420"> | <img src="docs/screenshots/power.png" alt="Power page" width="420"> |

| Audio | Date & time |
|:---:|:---:|
| <img src="docs/screenshots/audio.png" alt="Audio page" width="420"> | <img src="docs/screenshots/calendar.png" alt="Date and time page" width="420"> |

## Install

The plugin id is `iggut.control-center`.

```sh
omarchy plugin add https://github.com/iggut/omarchy-control-center.git --enable
```

Or place the checkout yourself:

```sh
git clone https://github.com/iggut/omarchy-control-center.git \
  ~/.config/omarchy/plugins/iggut.control-center
omarchy plugin enable iggut.control-center
omarchy bar put iggut.control-center right
omarchy restart shell
```

## Keyboard

- Up/Down (or `k`/`j`) walks the sidebar.
- Left/Right (or `h`/`l`) acts inside the page: shortcuts, calendar months,
  media tracks, volume, brightness, Wi-Fi/Bluetooth rows, power profile.
- Enter activates the page's current item; `r` refreshes, `m` mutes.
- Tab switches to the neighbouring bar panel, Esc closes.

## Settings

The plugin reads its inline entry in `~/.config/omarchy/shell.json`:

```json
{
  "id": "iggut.control-center",
  "width": 760,
  "sidebar": "compact",
  "hiddenTabs": ["system"],
  "shortcuts": ["wifi", "bluetooth", "audio", "session"],
  "showShortcutLabels": true,
  "avatar": "/home/me/Pictures/avatar.png"
}
```

- `hiddenTabs` hides pages by id.
- `shortcuts` picks the home grid (up to 12 of `wifi`, `bluetooth`,
  `nightlight`, `dnd`, `caffeine`, `audio`, `media`, `weather`, `wallpaper`,
  `time`, `power`, `session`).
- `showShortcutLabels` turns the labels under the shortcut icons on or off.
- `avatar` is an absolute path; `~/.face` is used otherwise.
- `width` is the panel width in logical pixels (600–1000, default 700).
- `sidebar` is `"compact"` (icons, default), `"full"` (icons and labels), or
  `"none"`.

## Development

The running shell loads `~/.config/omarchy/plugins/iggut.control-center`, not
this checkout. After changing runtime files, copy them across and restart:

```sh
rsync -a --exclude .git --exclude AGENTS.md --exclude CLAUDE.md \
  --exclude README.md --exclude .gitignore --exclude docs \
  ./ ~/.config/omarchy/plugins/iggut.control-center/
omarchy restart shell
```

Checks:

```sh
omarchy plugin validate .
node sanitize.test.mjs
node calendar.test.mjs
node stats.test.mjs
node i18n.test.mjs
omarchy agent look plugin . --set preload=true
```

The `look` command compiles a fresh copy of the whole panel tree; it does not
prove the running shell loaded the edit.

## Notes for agents

- Third-party `bar-widget` plugins do not receive the shell's first-party service
  proxies: `bar.shell.firstPartyServiceFor` is only wired for plugins whose
  manifest declares kind `bar`. Use the Mpris, Pipewire, UPower,
  NetworkManager and BlueZ models directly, and Omarchy's CLIs for toggles.
- Notification history is Omarchy's own
  `~/.local/state/omarchy/notifications/history.json`; the notification service
  does not expose it to plugins. Read it, cap it, and sanitize every field.

## Thanks

- The [Noctalia](https://github.com/noctalia-dev/noctalia) developers, whose
  control center this layout follows.
- [Khalid Alhazmi](https://github.com/ipkalid) and the
  [OmaSettings](https://github.com/ipkalid/omarchy-settings) contributors, whose
  settings app raised the bar for this plugin.
