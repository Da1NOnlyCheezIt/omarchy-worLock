#!/usr/bin/env bash
set -uo pipefail

state="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy"
marker="$state/config-lock-bootstrap"
snapshot="$state/config-lock-bootstrap.json"
script="$state/config-lock-bootstrap.sh"
config="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/shell.json"

mode="bootstrap"
plugin_id="io.github.da1nonlycheezit.config-lock"
version="0"

if [[ ${1:-} == "--cleanup" ]]; then
  mode="cleanup"
  plugin_id="${2:-$plugin_id}"
else
  plugin_id="${1:-$plugin_id}"
  version="${2:-$version}"
fi

command -v python3 >/dev/null 2>&1 || exit 0
mkdir -p "$state"

if [[ $mode == "bootstrap" ]]; then
  cp -f "$0" "$script" 2>/dev/null || true
  if [[ -f $marker ]] && [[ "$(<"$marker")" == "$version" ]]; then
    exit 0
  fi

  write_snapshot=0
  if [[ ! -e $marker && ! -e $snapshot ]]; then
    write_snapshot=1
  fi

  python3 - "$config" "$plugin_id" "$version" "$snapshot" "$write_snapshot" <<'PY'
import json
import os
import sys

config_path, plugin_id, version, snapshot_path, write_snapshot = sys.argv[1:6]

try:
    with open(config_path) as handle:
        data = json.load(handle)
except Exception:
    data = {}

bar = data.get("bar")
if not isinstance(bar, dict):
    bar = {}
    data["bar"] = bar

prior_bar_id = bar.get("id")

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

disabled_before = data.get("disabledPlugins")
disabled_before = list(disabled_before) if isinstance(disabled_before, list) else []
disabled = [entry for entry in disabled_before if entry not in (plugin_id, "omarchy.dock")]
disabled.append("omarchy.dock")
data["disabledPlugins"] = disabled

tmp = config_path + ".config-lock.tmp"
with open(tmp, "w") as handle:
    json.dump(data, handle, indent=2)
    handle.write("\n")
os.replace(tmp, config_path)

if write_snapshot == "1":
    with open(snapshot_path, "w") as handle:
        json.dump({
            "version": version,
            "barId": prior_bar_id,
            "hadWidget": found,
            "disabledPlugins": disabled_before,
        }, handle, indent=2)
        handle.write("\n")
PY

  printf '%s\n' "$version" > "$marker"
  exit 0
fi

if [[ ! -f $script ]]; then
  exit 0
fi

result=$(python3 - "$config" "$plugin_id" "$snapshot" <<'PY'
import json
import os
import sys

config_path, plugin_id, snapshot_path = sys.argv[1:4]

try:
    with open(config_path) as handle:
        data = json.load(handle)
except Exception:
    print("noop")
    sys.exit(0)

bar = data.get("bar")
if not isinstance(bar, dict):
    bar = {}
    data["bar"] = bar

current_bar_id = bar.get("id")
if str(current_bar_id or "") == plugin_id:
    print("noop")
    sys.exit(0)

snapshot = {}
try:
    with open(snapshot_path) as handle:
        loaded = json.load(handle)
    if isinstance(loaded, dict):
        snapshot = loaded
except Exception:
    pass

restore_bar = not current_bar_id or current_bar_id == "omarchy.bar"
if restore_bar:
    saved_bar_id = snapshot.get("barId")
    if saved_bar_id is not None and saved_bar_id != plugin_id:
        bar["id"] = saved_bar_id
    else:
        bar.pop("id", None)

had_widget = snapshot.get("hadWidget") is True
layout = bar.get("layout")
if isinstance(layout, dict):
    for section in layout.values():
        if not isinstance(section, list):
            continue
        if had_widget:
            seen = False
            kept = []
            for entry in section:
                if isinstance(entry, dict) and entry.get("id") == plugin_id:
                    if seen:
                        continue
                    seen = True
                kept.append(entry)
            section[:] = kept
        else:
            section[:] = [entry for entry in section if not (
                isinstance(entry, dict) and entry.get("id") == plugin_id
            )]

disabled = snapshot.get("disabledPlugins")
if isinstance(disabled, list):
    data["disabledPlugins"] = list(disabled)
else:
    current_disabled = data.get("disabledPlugins")
    if isinstance(current_disabled, list):
        data["disabledPlugins"] = [entry for entry in current_disabled if entry != "omarchy.dock"]

tmp = config_path + ".config-lock.tmp"
with open(tmp, "w") as handle:
    json.dump(data, handle, indent=2)
    handle.write("\n")
os.replace(tmp, config_path)

print("done")
PY
)

if [[ $result == "noop" ]]; then
  exit 0
fi

rm -f "$marker" "$snapshot" "$script"
