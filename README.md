# Config Lock

A small bar widget for Omarchy that locks layout editing until you unlock it.
While locked, accidental clicks and drags cannot move the bar, cycle the
workspace layout, or reorder and pin dock apps. `Super+L` and the regular
`omarchy` commands still work.

## Status

This widget is the companion to the config-lock guards for Omarchy's built-in
bar, workspaces widget, and dock. Those guards are proposed upstream in
[`omacom/omarchy#18082`](https://github.com/omacom/omarchy/pull/18082). Until the
change is merged and released, the widget toggles the flag but Omarchy does not
block layout changes yet. It works as described on a build that includes the
guards.

## Requirements

- Omarchy Quattro
- An Omarchy build with config-lock guard support for the bar, workspaces, and
  dock

## Install

```bash
omarchy plugin add https://github.com/Da1NOnlyCheezIt/omarchy-config-lock.git --enable
omarchy bar put io.github.da1nonlycheezit.config-lock --after omarchy.clock
```

The first command installs and enables the plugin. The second places it
immediately to the right of the clock. `--enable` asks for a bar section; choose
`centerEnd` if you prefer to place it manually.

## Use

Click the lock icon to toggle the lock:

- Closed lock: layout gestures are blocked.
- Open lock: layout gestures are allowed.

The state is stored in `~/.local/state/omarchy/toggles/config-lock` and survives
shell restarts.

## Remove

```bash
omarchy plugin disable io.github.da1nonlycheezit.config-lock
omarchy plugin remove io.github.da1nonlycheezit.config-lock --yes
```

Removing the widget does not remove the lock flag. If you want to leave the
layout unlocked, click the icon once to unlock it before removing the plugin.

## License

MIT. See [LICENSE](LICENSE).
