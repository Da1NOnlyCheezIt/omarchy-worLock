// Copyright (c) 2025-2026 Basecamp (Omarchy)
// SPDX-License-Identifier: MIT

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.da1nonlycheezit.worlock"

  // Mirrors the shared `config-lock` flag. Presence of the file means the
  // bar, workspace, and dock layout gestures are locked.
  property bool locked: false
  readonly property string togglesDir: (Quickshell.env("HOME") || "") + "/.local/state/omarchy/toggles"

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: readLock
    running: true
    command: ["bash", "-c", "[[ -f $HOME/.local/state/omarchy/toggles/config-lock ]] && echo yes || echo no"]
    stdout: SplitParser { onRead: function(line) { root.locked = String(line).trim() === "yes" } }
  }

  Process {
    id: writeLock
    command: ["bash", "-c", ""]
    onExited: {
      readLock.running = true
      // The bar, workspaces, and dock watch the same directory, but nudge their
      // probes in case a rapid change strands a directory watch.
      Quickshell.execDetached(["bash", "-c", "omarchy-shell -q omarchy.bar syncConfigLock 2>/dev/null; omarchy-shell -q omarchy.workspaces syncConfigLock 2>/dev/null; omarchy-shell -q omarchy.dock syncConfigLock 2>/dev/null"])
    }
  }

  // FileView cannot watch a file that does not exist yet, so watch the toggles
  // directory and re-probe whenever its contents change.
  FileView {
    path: root.togglesDir
    watchChanges: true
    printErrors: false
    onFileChanged: readLock.running = true
  }

  function toggle() {
    writeLock.command = ["bash", "-c", "d=\"$HOME/.local/state/omarchy/toggles\"; mkdir -p \"$d\"; if [[ -f \"$d/config-lock\" ]]; then rm -f \"$d/config-lock\"; else : > \"$d/config-lock\"; fi"]
    writeLock.running = true
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.locked ? "\uf023" : "\uf09c"
    active: root.locked
    tooltipText: root.locked ? strings.t("tooltip.unlock") : strings.t("tooltip.lock")
    onPressed: function(button) {
      if (button === Qt.LeftButton) root.toggle()
    }
  }
}
