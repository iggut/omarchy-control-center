# AGENTS.md

Instructions for agents changing this plugin. Read this before editing.

## What this is

`iggut.control-center` is a Noctalia-style control center for the Omarchy bar. It is one Quickshell plugin: a bar icon plus a `KeyboardPanel`.

Right-click empty bar space opens the panel centered on that click, against the bar edge. The icon stays on the bar because the empty-space hook lives in this widget. Left click or right click on the icon toggles the panel under the icon. IPC `open` and `show` also open it under the icon.

Home shows identity, media (with seek bar and player switcher), time, weather, audio, available brightness controls, and a shortcut grid. Clicking Home's brightness, clock, or weather controls opens Omarchy's built-in display, clock, or weather panel. Every open lands on Home; switching tabs matters only while the panel stays open. The sidebar lists the eight pages in `Panel.qml`'s `allTabIds`. Its footer opens OmaSettings with `omasettings`. The [README](README.md) lists the pages, settings, and keys. Use Omarchy's own panels for Wi-Fi credentials, Bluetooth pairing, and monitor arrangement.

## Two copies

Edit this repository: `~/Projects/omarchy-control-center`.

The running shell does not load this checkout. It loads a real directory:

`~/.config/omarchy/plugins/iggut.control-center`

`omarchy plugin validate` rejects a symlink anywhere it treats as inside the plugin folder, including replacing that directory with a symlink to this repo. Keep the installed copy as a real directory.

After a change that should appear on the bar, copy the runtime files across, then restart the shell (see below):

```sh
cd ~/Projects/omarchy-control-center
rsync -a manifest.json BarWidget.qml Panel.qml PlainText.qml \
  Glyphs.js Sanitize.js Stats.js Tabs.js components i18n pages tools native \
  ~/.config/omarchy/plugins/iggut.control-center/
```

Commit only in this repository. The installed directory is not a git checkout.

The plugin is already enabled. In `~/.config/omarchy/shell.json` it is `bar.layout.tray[0]`, and it draws on the right side of the top bar beside the tray. Leave that placement alone unless the user asks to move it. Do not add this id to the shell `plugins` array. For a bar widget, `omarchy plugin list` reporting `"active": false` is expected. `"enabled"` means it is in the bar layout.

## Hard rules

- Never edit `/usr/share/omarchy/`. Read it. Do not fork `Bar.qml`, `KeyboardPanel.qml`, or any packaged component.
- Do not run `omarchy dev`, `omarchy refresh shell`, `omarchy refresh` of the bar, or `omarchy bar defaults`. Those reset or replace the user's shell.
- Do not add a global right-click bind (`mouse:273` or anything like it) in `~/.config/hypr/bindings.lua`. The hook is inside the widget on purpose.
- Do not steal left clicks. The bar uses them to move the bar, cycle the background, and activate widgets.
- Do not steal a right click that lands on a module. Clock format, audio mute, menu terminal, media, weather, bluetooth, power, tailscale, agents, tray, and a widget's own `onRightClick` must keep working.
- Do not run lock, logout, reboot, shutdown, or suspend yourself. Those buttons are for the user.
- Lock runs on the first click. Logout, reboot, shutdown, and suspend arm on the first click and run on the second. A tab change or close clears the armed action.
- An idle widget starts no timers and no processes. The clock timer runs only while `opened` is true. Weather and Wi-Fi processes start from the open path. Stop the refresh timers on close.
- Treat network, file, command, environment, and MPRIS text as untrusted. Display it with `textFormat: Text.PlainText` or the local `PlainText` item. Run `Sanitize.plain` first, and keep `node sanitize.test.mjs` passing.
- Never interpolate untrusted text into a shell command. Launch with an argv array through `Quickshell.execDetached` or a `Process` whose `command` is a fixed array. `runFixed` is that path.
- Wi-Fi status may show the radio, connection flag, SSID, signal, band, and IP. Do not read, store, log, or display the MAC, gateway, UUID, DNS, or password, even if the status JSON contains them. Cap the status payload (`applyWifi` rejects text over 8000 characters) and cap every displayed string.
- Album art is `file:///` only. Reject every other URL, including ones with a newline.
- Icons are Nerd Font `md-` glyphs in `Glyphs.js`; use the same codepoints Omarchy's bar widgets, indicators, and default menu use for the same function (`glyphs.test.mjs` pins them). Code points past U+FFFF are braced escapes: `"\u{F056E}"`. Do not paste a lone surrogate. `"\u{F00ED}"` is the calendar glyph. A missing glyph shows up as `Unable to assign [undefined] to QString`.
- Do not name a QML property `state`, `visible`, `enabled`, `width`, or `opacity`. Those already exist on every item.
- English-only catalogs are allowed. Put new user-visible strings in `i18n/en.json` as flat keys and read them with `strings.t` or `strings.tn` inside a binding. Format numbers with `Commons.I18n.formatNumber`. Format dates with `Qt.locale(Commons.I18n.formatLocale)`. Do not call `Commons.I18n` for this plugin's own strings. Its catalog is Omarchy's and can drop keys.
- Durations the plugin animates itself use `Style.duration(ms)`, `Style.easeOut` or `Easing.OutCubic`, under 300ms, never scaling from 0. Prefer `KeyboardPanel` and `Button` over a custom open animation.
- Do not change this repository's GitHub visibility without an explicit user request.
- Confirm with the user before deleting files, resetting config, force-pushing, or any other hard-to-undo action.

## Open position

`BarWidget.open(anchor)` sets the panel anchor, then opens. Called with no argument, from the icon, or from IPC, the anchor is the icon button.

An empty-bar right click places `clickAnchor`, a 1px item, inside the bar gesture area at the release point, then calls `open(clickAnchor)`. On a top or bottom bar the mark is at `mouse.x` and spans the bar thickness. On a left or right bar it is at `mouse.y`. `root.vertical` comes from the bar.

`KeyboardPanel` then centers its card on that item along the bar and clamps the card to the screen margins. `centerOnBar` stays false. The card is about `Style.space(700)` wide, so a click near a screen edge sits against that edge. That is the intended position. Changing `anchorItem` while the panel is open moves the card. Do not close and reopen it to move it.

Do not call `open()` with no argument after setting the click anchor. That puts the card back on the icon.

The gesture hook:

- The bar's empty-space area is the only `MouseArea` whose `pressAndHoldInterval` is 200. It fills the strip and accepts only the left button. There is no plugin API for it.
- One shell has one bar window per monitor. Match the gesture to this widget's window with `item.Window.window`. If either window is null, treat them as the same window. A strict null check drops the unfocused screen.
- Both widgets used to hook the first gesture in the shared tree. Keep the per-window match.
- Retry with `Qt.callLater` up to 8 times. Do not add a `Timer` for this. The gesture item appears after the widget.
- A module slot is an item with a string `widgetKey`. `root.bar` has no `moduleSlots` and no `onModuleSlotsChanged`. Walk the visual tree, depth cap 40, at most 64 slots, same window, visible, at least 1px. If no slot matches, do not open.
- While this widget exists, a `Binding` adds `Qt.RightButton` to that area's `acceptedButtons`. Removing the widget restores the bar's own binding. Do not leave the override installed another way.
- Ignore anything except `Qt.RightButton`.

While the panel is open, `KeyboardPanel`'s overlay covers the screen, including the bar. An empty-bar click is not a registered bar button, so the overlay dismisses the panel and this widget never sees that click. The "already open, move the anchor" branch runs only when the bar itself receives the event. Do not fork `KeyboardPanel` to change that. A later empty-bar right click opens the panel at the new spot.

`ShellIpc` on the bar widget is `open`, `close`, `show`, `hide`, and `toggle` only. `Panel.qml` sets `manageIpc: false`. Keep `hostWidget`, `barIdentity`, and `closeForPopoutSwitch` so section switching and the popout dot still work.

## Files

| File | Role |
|---|---|
| `manifest.json` | Id `iggut.control-center`, kind `bar-widget`, entry `BarWidget.qml`. `allowMultiple` is false. |
| `BarWidget.qml` | Icon, IPC, empty-bar hook, click anchor. |
| `Panel.qml` | `KeyboardPanel` host, navigation, shared data models, file and process readers, and actions. |
| `pages/*.qml` | Views for each tab. The views call actions and read data through their `host` property. |
| `components/*.qml` | Shared cards, list rows, status displays, and page scrolling. |
| `tools/banner-source` | Local wallpaper discovery, direct-video posters and low-priority preview caching. |
| `tools/build-banner-player`, `native/banner.cpp` | On-demand, per-user libmpv player for the shell's OpenGL context. |
| `tools/prepare-banner` | Optional bulk preview preparation. |
| `Glyphs.js` | Icon escapes. |
| `PlainText.qml` | `Text` locked to `Text.PlainText`. |
| `Sanitize.js` | Strips markup characters and caps length. `.pragma library`. |
| `Stats.js` | Linux system-stat parsers and formatters. |
| `Tabs.js` | Sidebar order normalization, moving a tab, and parsing the saved order file. |
| `*.test.mjs` | Node checks for the JavaScript helpers and the English catalog. |
| `i18n/en.json` | Every user-visible string. |

This third-party bar widget uses Quickshell's MPRIS, PipeWire, Networking, Bluetooth, UPower, and PowerProfiles models directly. The shell reserves first-party service proxies for full-bar plugins. Quickshell exposes UPower percentages as a fraction from 0 to 1.

Notification history comes from `~/.local/state/omarchy/notifications/history.json`. Apply the payload, row-count, and field limits in `applyNotificationHistory`. The exported IPC call `notifications showHistory` invokes the notification service's internal replay method.

Keep these executable names and argument shapes fixed. Pass dynamic identifiers as individual argv elements using the checks in `Panel.qml`.

- `omarchy-network-wifi` `on`, `off`, `status --json`, `connect [--interface <device>] -- <ssid>`, or `disconnect [-- <device>]`
- `omarchy-bluetooth` `on`, `off`, `connect -- <address>`, or `disconnect -- <address>`
- `omarchy-audio-output-set-default <id> <name>` and `omarchy-audio-input-set-default <id> <name>`
- `omarchy-monitor-state` and `omarchy-brightness-display --no-osd --monitor <name> <percent>%`
- `omarchy-toggle-nightlight` and `omarchy-toggle-idle`, each with optional `--status`
- `omarchy-shell notifications` with `isDnd`, `toggleDnd`, `showHistory`, or `dismissAll`, and `omarchy-notification-send --app-name <app> -g <glyph> <title> <body>` for the test notification
- `omarchy-battery-status --shell` and `omarchy-battery-limit` `on` or `off`
- `omarchy-powerprofiles-set` `autodetect` plus `power-saver`, `balanced`, or `performance`
- `omarchy theme bg next` as argv words, and `omarchy-shell shell summon omarchy.image-picker` with `{"source":"themes"}` or `{"source":"backgrounds"}`
- `omarchy-hyprland-workspace-layout-default` (no arg to read, or `dwindle`, `floating`, `scrolling`)
- `omarchy-hyprland-window-transparency` (no arg to read, or `opaque`, `transparent`, `glassy`)
- `omarchy-hyprland-corners` (no arg to read, or `theme`, `sharp`, `rounded`)
- `omarchy-hyprland-window-gaps-toggle` and `omarchy-hyprland-toggle-enabled window-no-gaps`
- `omarchy-toggle-animations` and `omarchy-hyprland-animations-off`
- `omarchy-bar background` (no arg to read, or `opaque`, `glassy`, `none`)
- `omarchy-dock visibility` (no arg to read, or `always`, `first-app`, `hidden`, `off`)
- `omarchy-weather-status` and `omarchy-weather-icon` (no `curl` or external forecast requests)
- `omasettings`
- `omarchy-shell shell summon <id>`, where `openBuiltin` allows only `omarchy.audio`, `omarchy.bluetooth`, `omarchy.clock`, `omarchy.monitor`, `omarchy.network`, `omarchy.power`, and `omarchy.weather`
- `omarchy system lock`, `logout`, `reboot`, `shutdown`
- `/usr/bin/systemctl suspend`

Close the control center before summoning a built-in panel. The shell's public IPC routes the request to the focused monitor. The third-party bar facade does not expose the host's `summonBarWidget` method.

Wallpaper path is `$XDG_STATE_HOME/omarchy/current/background`, or `~/.local/state/omarchy/current/background`. Theme name is `theme.name` beside it. Clear `shownWallpaper` and restore it on the next turn when the file changes, or the `Image` does not reload.

Click or Enter on a Home shortcut runs its primary action. Right-click or Shift+Enter opens its page when that tab is available. Left/Right changes the shortcut cursor. Up/Down changes tabs.

## Marketplace readiness

The Omarchy plugin marketplace requires one plugin at the repository root with:

- `manifest.json`: schemaVersion 1, lowercase non-`omarchy.*` id, `author`, `description`, `license`.
- `README.md` with install, usage, dependencies, removal, and license sections.
- `LICENSE`.
- A root `preview.png` (or `.jpg`, `.jpeg`, `.webp`, `.avif`, `.gif`).
- No symlinks anywhere in the repository.
- No curl/wget pipe-to-shell, unpinned remote Git execution, wildcard NOPASSWD
  rules, or shared-temp PID privileged control.

`marketplace.test.mjs` pins these root files and manifest fields. Keep the
README's install example to `omarchy plugin add`; a manual `git clone` step adds
a `remote-build` review capability to the Automated Security Baseline.
`/usr/bin/systemctl suspend` adds the expected `service-management` review
capability; it is not a finding and does not block listing, but a marketplace
maintainer must accept it.

The marketplace compatibility checker also expects qualified
`Commons.Color.*`, no `serviceFor("omarchy....")` lookups, no second Quickshell
process, and vertical-bar awareness in the bar widget.

## Checks

```sh
omarchy plugin validate ~/Projects/omarchy-control-center
node --test *.test.mjs
qmllint -I "$OMARCHY_PATH/shell" *.qml components/*.qml pages/*.qml  # /usr/lib/qt6/bin/qmllint if not on PATH
omarchy agent look plugin ~/Projects/omarchy-control-center --set preload=true
```

`node` on this machine is `~/.local/share/mise/shims/node` when it is not already on `PATH`.

`omarchy agent look plugin` compiles a fresh copy for a preview image. It does not prove the running shell loaded the edit.

On this Quickshell (0.3.2, Qt 6.12.1), `Qt.clearComponentCache` is undefined. Saving a file and `omarchy-shell shell reloadPlugins` keep the already-loaded QML URL. A behavior change needs:

```sh
omarchy restart shell
```

That briefly drops the bar and the wallpaper. Skip it when the session is locked (`LockedHint=yes`) or the user is mid-work and did not ask to see the change. The journal line `Module path ".../iggut.control-center" is outside of the config folder` is a warning, not a failed load.

To check a real open position, use the focused screen the user is sitting at. Move the pointer with `hyprctl dispatch 'hl.dsp.cursor.move({x=X, y=Y})'`. Those coordinates are global layout pixels. A relative uinput click with no movement clicks where the pointer already is. An absolute uinput axis does not move Hyprland's cursor. Then `grim -o <output>`. A crop of the middle of the screen shows the date and wallpaper, not a card anchored at the right, so use the full output when judging position. The card center along the bar should match the click, clamped to the screen. Close the panel afterward (`omarchy-shell shell hide iggut.control-center` closes it on the focused screen) and put the pointer back. `omarchy-shell iggut.control-center close` reaches only the first IPC handler.

Do not claim the position or a click behavior works without a screenshot or a log from the running shell after a restart.
