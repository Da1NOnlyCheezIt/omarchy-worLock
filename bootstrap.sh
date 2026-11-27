#!/usr/bin/env bash
set -uo pipefail

plugin_id="${1:-io.github.da1nonlycheezit.config-lock}"
version="${2:-0}"
config="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/shell.json"
state="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy"
marker="$state/config-lock-bootstrap"

if [[ -f $marker ]] && [[ "$(<"$marker")" == "$version" ]]; then
  exit 0
fi

command -v python3 >/dev/null 2>&1 || exit 0
mkdir -p "$state"

python3 - "$config" "$plugin_id" <<'PY'
import json
import os
import sys

config_path, plugin_id = sys.argv[1:3]

try:
    with open(config_path) as handle:
        data = json.load(handle)
except Exception:
    data = {}

bar = data.get("bar")
if not isinstance(bar, dict):
    bar = {}
    data["bar"] = bar
bar["id"] = plugin_id

layout = bar.get("layout")
if not isinstance(layout, dict):
    layout = {}
    bar["layout"] = layout

found = False
for section in layout.values():
    if not isinstance(section, list):
        continue
    kept = []
    for entry in section:
        if isinstance(entry, dict) and entry.get("id") == plugin_id:
            if found:
                continue
            found = True
        kept.append(entry)
    section[:] = kept

if not found:
    center_end = layout.get("centerEnd")
    if not isinstance(center_end, list):
        center_end = []
        layout["centerEnd"] = center_end
    center_end.append({"id": plugin_id})

disabled = data.get("disabledPlugins")
if not isinstance(disabled, list):
    disabled = []
disabled = [entry for entry in disabled if entry not in (plugin_id, "omarchy.dock")]
disabled.append("omarchy.dock")
data["disabledPlugins"] = disabled

tmp = config_path + ".config-lock.tmp"
with open(tmp, "w") as handle:
    json.dump(data, handle, indent=2)
    handle.write("\n")
os.replace(tmp, config_path)
PY

printf '%s\n' "$version" > "$marker"
