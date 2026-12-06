# omarchy-control-center

Agents changing this plugin should read [AGENTS.md](AGENTS.md) first.

Noctalia-style control center for the Omarchy bar.

Right-click empty bar space to open the panel under the pointer. The icon stays on the bar and opens the panel under the icon. Right-clicking another widget still runs that widget.

The home page has wallpaper, time, weather, and media cards. Shortcuts cover Wi-Fi, Bluetooth, night light, do not disturb, caffeine, audio, music, weather, power, and session. Lock runs immediately. Log out, restart, shut down, and suspend arm on a second click.

## Install

The plugin id is `iggut.control-center`. Clone this repository into the user plugin directory, then enable it:

```sh
git clone git@github.com:iggut/omarchy-control-center.git \
  ~/.config/omarchy/plugins/iggut.control-center
omarchy plugin enable iggut.control-center
omarchy bar put iggut.control-center right
omarchy restart shell
```
