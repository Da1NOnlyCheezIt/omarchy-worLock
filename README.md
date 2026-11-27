# Config Lock

A complete Omarchy plugin that locks accidental layout edits behind one bar
button. It ships the guarded bar, workspaces widget, dock, and lock toggle, so
no manual clone, patch, or shell editing is needed.

While locked:

- dragging empty bar space cannot move the bar
- dragging a bar widget cannot reorder or remove it
- double-clicking the bar cannot cycle its background
- clicking the active workspace cannot cycle its layout
- the dock cannot be reordered, pinned, or unpinned

Intentional input is left alone: `Super+Right-drag` resize, `Super+L`, menus,
and `omarchy` commands keep working.

## AI disclosure

Approximately 90% of this plugin's code and documentation was generated with AI
assistance. Human effort went into defining the guard behavior, reviewing the
changes, and testing install, disable, remove, and reinstall cycles on real
Omarchy/Quickshell hardware. Most of the vendored QML is copied from Omarchy
with AI-assisted guard changes; no Omarchy or Quickshell source files are
patched.

## Install

```bash
omarchy plugin add https://github.com/Da1NOnlyCheezIt/omarchy-config-lock.git --enable --yes
```

On first load the plugin places its lock button in the bar, selects itself as
the bar, and disables the stock dock so only the guarded dock runs. This is a
one-time bootstrap keyed to the plugin version; it does not overwrite other
settings afterward.

## Use

Click the lock icon:

- closed lock: layout gestures are blocked
- open lock: layout gestures are allowed

The flag lives in `~/.local/state/omarchy/toggles/config-lock` and survives
restarts. `omarchy toggle config-lock on|off` drives the same flag.

## Remove

```bash
omarchy plugin remove io.github.da1nonlycheezit.config-lock --yes
```

Removal restores the previous bar selection, lock widget placement, and stock
dock state. `omarchy plugin disable` does the same without deleting the plugin.

## License

MIT. See [LICENSE](LICENSE).
