# worLock

worLock is a complete Omarchy plugin that locks accidental layout edits behind
one bar button. It ships the guarded bar, workspaces widget, dock, and lock
toggle; setup uses explicit Omarchy commands and does not patch Omarchy or
Quickshell.

While locked:

- dragging empty bar space cannot move the bar
- dragging a bar widget cannot reorder or remove it
- double-clicking the bar cannot cycle its background
- clicking the active workspace cannot cycle its layout
- the dock cannot be reordered, pinned, or unpinned

Intentional input is left alone: `Super+Right-drag` resize, `Super+L`, menus,
and `omarchy` commands keep working.

## Requirements

worLock targets Omarchy Quattro with its bundled Quickshell and Hyprland stack.
It has no additional package dependencies, install script, network downloads,
or privileged operations. The GitHub repository URL keeps the original
`omarchy-config-lock.git` name; the plugin ID is
`io.github.da1nonlycheezit.worlock`.

## AI disclosure

Approximately 90% of this plugin's code and documentation was generated with AI
assistance. Human effort went into defining the guard behavior, reviewing the
changes, and testing install, setup, runtime guards, and removal on real
Omarchy/Quickshell hardware. Most of the vendored QML is copied from Omarchy
with AI-assisted guard changes; no Omarchy or Quickshell source files are
patched.

## Install

```bash
omarchy plugin add https://github.com/Da1NOnlyCheezIt/omarchy-config-lock.git --yes
omarchy bar use io.github.da1nonlycheezit.worlock
omarchy plugin disable omarchy.dock
```

You can combine the first two steps with
`omarchy plugin add <url> --enable --yes`.

The stock dock is enabled by default. worLock also ships a dock service so
pinning and reordering can be guarded, so leaving `omarchy.dock` enabled runs
two docks and leaves the unguarded stock dock active. Disable `omarchy.dock` as
shown to keep one dock and make the dock guards effective.

worLock does not edit `shell.json` automatically. Its lock button is injected
into the bar while this plugin is selected; no manual widget placement is
needed.

## Use

Click the lock icon:

- closed lock: layout gestures are blocked
- open lock: layout gestures are allowed

The flag lives in `~/.local/state/omarchy/toggles/config-lock` and survives
restarts. The original `config-lock` flag name is kept for compatibility.
`omarchy toggle config-lock on|off` drives the same flag.

## Remove

```bash
omarchy plugin remove io.github.da1nonlycheezit.worlock --yes
omarchy bar reset
omarchy plugin enable omarchy.dock
```

Use `omarchy bar use <previous-bar>` instead of `omarchy bar reset` if you had a
different bar selected before installing. To disable without deleting, run
`omarchy plugin disable io.github.da1nonlycheezit.worlock`, then restore the bar
and stock dock as above.

## License

MIT. See [LICENSE](LICENSE).
