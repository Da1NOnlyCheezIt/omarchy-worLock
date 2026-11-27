import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

Item {
  id: root

  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var barConfig: ({})
  property var shell: null
  property var manifest: null
  property var barWidgetRegistry: null
  property var pluginRegistry: null

  readonly property string pluginId: root.manifest && root.manifest.id ? String(root.manifest.id) : "io.github.da1nonlycheezit.config-lock"

  readonly property string stateDir: {
    var xdg = Quickshell.env("XDG_STATE_HOME")
    var base = xdg && xdg !== "" ? xdg : ((Quickshell.env("HOME") || "") + "/.local/state")
    return base + "/omarchy"
  }

  readonly property string cleanupScript: root.stateDir + "/config-lock-bootstrap.sh"

  Component {
    id: guardedWorkspaces
    Workspaces {}
  }

  function buildWidgets() {
    var source = root.barWidgetRegistry && root.barWidgetRegistry.widgets ? root.barWidgetRegistry.widgets : {}
    var result = {}
    for (var id in source) result[id] = source[id]
    result["omarchy.workspaces"] = {
      component: guardedWorkspaces,
      metadata: source["omarchy.workspaces"] && source["omarchy.workspaces"].metadata ? source["omarchy.workspaces"].metadata : ({})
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
        if (entry && entry.id === root.pluginId) found = true
      }
    }
    if (!found) {
      if (!Array.isArray(cfg.layout.centerEnd)) cfg.layout.centerEnd = []
      cfg.layout.centerEnd.push({ id: root.pluginId })
    }
    return cfg
  }

  readonly property var effectiveBarConfig: root.buildBarConfig()

  Process {
    id: bootstrap
    command: ["bash", ""]
  }

  function bootstrapNow() {
    var dir = root.manifest && root.manifest.__sourceDir ? String(root.manifest.__sourceDir) : ""
    if (!dir || bootstrap.running) return
    bootstrap.command = ["bash", dir + "/bootstrap.sh", root.pluginId, String(root.manifest.version || "")]
    bootstrap.running = true
  }

  onManifestChanged: bootstrapNow()
  Component.onCompleted: bootstrapNow()
  Component.onDestruction: {
    if (root.cleanupScript !== "") {
      Util.execDetached("sleep 1 && bash " + Util.shellQuote(root.cleanupScript) + " --cleanup " + Util.shellQuote(root.pluginId))
    }
  }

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
    }
  }
}
