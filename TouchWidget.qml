pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "touch-controls"

  implicitWidth: grid.implicitWidth
  implicitHeight: grid.implicitHeight

  readonly property string scriptDir: {
    var base = Qt.resolvedUrl(".").toString()
    if (base.indexOf("file://") === 0) {
      base = base.substring(7)
    }
    return decodeURIComponent(base.replace(/\/+$/, "")) + "/scripts/"
  }

  Grid {
    id: grid
    anchors.centerIn: parent
    columns: root.vertical ? 1 : 3
    rows: root.vertical ? 3 : 1
    spacing: Style.space(2)

    Repeater {
      model: [
        { icon: "󰌌", tooltip: "Touch Keyboard", script: "osk.sh" },
        { icon: "󰑮", tooltip: "Rotate Screen", script: "rotate.sh" },
        { icon: "󰓡", tooltip: "Lock Keyboard", script: "flip.sh" }
      ]

      BarIconButton {
        required property var modelData
        bar: root.bar
        text: modelData.icon
        tooltipText: modelData.tooltip
        onPressed: function(button) {
          if (button === Qt.LeftButton) {
            Quickshell.execDetached([root.scriptDir + modelData.script])
          }
        }
      }
    }
  }
}
