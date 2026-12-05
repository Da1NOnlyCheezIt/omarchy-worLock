// Copyright (c) 2025-2026 Basecamp (Omarchy)
// SPDX-License-Identifier: MIT

import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root

  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var barConfig: ({})
  property var shell: null
  property var manifest: null
  property var barWidgetRegistry: null
    property var pluginRegistry: null

  readonly property string pluginId: root.manifest && root.manifest.id ? String(root.manifest.id) : "io.github.da1nonlycheezit.worlock"
  property string lockRegion: "centerEnd"
  property int lockIndex: -1
  readonly property string placementPath: (Quickshell.env("HOME") || "") + "/.local/state/omarchy/worlock-placement.json"

  FileView {
    id: placementFile
    path: root.placementPath
    blockLoading: true
    watchChanges: true
    printErrors: false
    onLoaded: {
      try {
        var data = JSON.parse(text())
        if (data.region) root.lockRegion = String(data.region)
        if (typeof data.index === "number") root.lockIndex = data.index
      } catch (e) {}
    }
    onFileChanged: reload()
  }

  function saveLockPlacement(region, index) {
    root.lockRegion = region
    root.lockIndex = index
    var json = JSON.stringify({ region: region, index: index })
    Quickshell.execDetached(["bash", "-c", "mkdir -p \"$HOME/.local/state/omarchy\" && printf '%s' " + JSON.stringify(json) + " > \"$HOME/.local/state/omarchy/worlock-placement.json\""])
  }

  Component {
    id: guardedWorkspaces
    Workspaces {}
  }

  Component {
    id: configLockWidget
    ConfigLock {}
  }

  function buildWidgets() {
    var source = root.barWidgetRegistry && root.barWidgetRegistry.widgets ? root.barWidgetRegistry.widgets : {}
    var result = {}
    for (var id in source) result[id] = source[id]
    result["omarchy.workspaces"] = {
      component: guardedWorkspaces,
      metadata: source["omarchy.workspaces"] && source["omarchy.workspaces"].metadata ? source["omarchy.workspaces"].metadata : ({})
    }
    var lockEntry = source[root.pluginId]
    if (!lockEntry || !lockEntry.component) {
      result[root.pluginId] = {
        component: configLockWidget,
        metadata: lockEntry && lockEntry.metadata ? lockEntry.metadata : (root.manifest && root.manifest.barWidget ? root.manifest.barWidget : ({}))
      }
    }
    return result
  }



  function buildRegistry() {
    var host = root.barWidgetRegistry
    return {
      widgets: root.buildWidgets(),
      revision: host ? host.revision : 0,
      metadataFor: function(id) {
        return host && typeof host.metadataFor === "function" ? host.metadataFor(String(id)) : null
      },
      has: function(id) {
        return host && typeof host.has === "function" ? host.has(String(id)) : false
      },
      availableIds: function() {
        return host && typeof host.availableIds === "function" ? host.availableIds() : []
      }
    }
  }

  readonly property var guardedRegistry: root.buildRegistry()

  function buildBarConfig() {
    var cfg = root.barConfig ? JSON.parse(JSON.stringify(root.barConfig)) : ({ layout: {} })
    if (!cfg.layout || typeof cfg.layout !== "object") cfg.layout = {}
    var sections = ["left", "centerBegin", "center", "centerEnd", "right", "tray"]
    var found = false
    for (var s = 0; s < sections.length; s++) {
      var section = cfg.layout[sections[s]]
      if (!Array.isArray(section)) continue
      for (var i = 0; i < section.length; i++) {
        var entry = section[i]
        var id = typeof entry === "string" ? entry : (entry && entry.id)
        if (id === root.pluginId) found = true
      }
    }
    if (!found && root.lockRegion !== "none") {
      if (!Array.isArray(cfg.layout[root.lockRegion])) cfg.layout[root.lockRegion] = []
      var targetList = cfg.layout[root.lockRegion]
      var insertAt = (root.lockIndex >= 0 && root.lockIndex <= targetList.length) ? root.lockIndex : targetList.length
      targetList.splice(insertAt, 0, { id: root.pluginId })
    }

    return cfg
  }

  readonly property var effectiveBarConfig: root.buildBarConfig()

  readonly property bool barHidden: barLoader.item ? barLoader.item.barHidden === true : false
  readonly property int barSize: barLoader.item ? barLoader.item.barSize : 0
  readonly property var screenBarSizes: barLoader.item ? barLoader.item.screenBarSizes : ({})
  readonly property string fontFamily: barLoader.item ? String(barLoader.item.fontFamily || "") : ""
  readonly property string position: barLoader.item ? String(barLoader.item.position || "top") : "top"

  function summonBarWidget(id) { return barLoader.item ? barLoader.item.summonBarWidget(id) : false }
  function hideBarWidget(id) { return barLoader.item ? barLoader.item.hideBarWidget(id) : false }
  function isBarWidgetOpen(id) { return barLoader.item ? barLoader.item.isBarWidgetOpen(id) : false }
  function panelWidgetIdAt(section, index) { return barLoader.item ? barLoader.item.panelWidgetIdAt(section, index) : "" }
  function drawn() { return barLoader.item ? barLoader.item.drawn() : true }
  function cycleBackground() { if (barLoader.item) barLoader.item.cycleBackground() }
  function debugBarGeometry() { return barLoader.item ? barLoader.item.debugBarGeometry() : [] }
  function widgetSpans() { return barLoader.item ? barLoader.item.widgetSpans() : "" }

  Loader {
    id: barLoader
    anchors.fill: parent
    source: "GuardedBar.qml"
    onLoaded: {
      if (!item) return
      item.omarchyPath = Qt.binding(function() { return root.omarchyPath })
      item.barConfig = Qt.binding(function() { return root.effectiveBarConfig })
      item.shell = Qt.binding(function() { return root.shell })
      item.manifest = Qt.binding(function() { return root.manifest })
      item.barWidgetRegistry = Qt.binding(function() { return root.guardedRegistry })
      item.pluginRegistry = Qt.binding(function() { return root.pluginRegistry })
      item.lockMovedCallback = function(region, index) { root.saveLockPlacement(region, index) }
    }
  }
}
