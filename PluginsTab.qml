import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Tab 4: Independent or Together Target Settings & Companion Plugin Manager.
Flickable {
  id: root

  required property var panelRoot
  required property var strings

  readonly property var svc: panelRoot.service
  readonly property bool syncTogether: !!(svc && svc.syncTogether)
  readonly property var targetsObj: svc && svc.targets ? svc.targets : ({ desktop: true, lockscreen: true, lukspage: true })

  readonly property var desktopSpec: svc ? svc.specForTarget("desktop") : null
  readonly property var lockSpec: svc ? svc.specForTarget("lockscreen") : null
  readonly property var luksSpec: svc ? svc.specForTarget("lukspage") : null

  function stopsFor(entry) {
    if (entry && entry.paletteSpec && Array.isArray(entry.paletteSpec.stops) && entry.paletteSpec.stops.length > 0) {
      return entry.paletteSpec.stops
    }
    if (entry && entry.paletteSpec && entry.paletteSpec.lit) return [entry.paletteSpec.lit]
    return ["#7aa2f7"]
  }

  clip: true
  contentWidth: width
  contentHeight: col.implicitHeight + Style.space(10)
  boundsBehavior: Flickable.StopAtBounds

  ColumnLayout {
    id: col
    width: root.width - Style.space(6)
    spacing: Style.space(8)

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.space(8)

      Column {
        Layout.fillWidth: true
        spacing: 2
        Text {
          width: parent.width
          textFormat: Text.PlainText
          text: root.strings.t("studio.plugins.title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          font.bold: true
          elide: Text.ElideRight
        }
        Text {
          width: parent.width
          textFormat: Text.PlainText
          wrapMode: Text.WordWrap
          text: root.strings.t("studio.plugins.subtitle")
          color: Qt.darker(Commons.Color.popups.text, 1.35)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }
      }

      Button {
        text: root.strings.t("studio.plugins.refresh")
        bordered: true
        fontSize: Style.font.caption
        enabled: !root.svc || !root.svc.busyPluginAction
        onClicked: if (root.svc) root.svc.refreshPluginStates()
      }
    }

    // Master Sync Mode + Bulk Actions
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.04)
      borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: syncCol.implicitHeight + Style.space(14)

      ColumnLayout {
        id: syncCol
        anchors.fill: parent
        anchors.margins: Style.space(7)
        spacing: Style.space(6)

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)

          ToggleSwitch {
            checked: root.syncTogether
            trackHeight: Style.space(18)
            onToggled: if (root.svc) {
              var next = !root.syncTogether
              root.svc.setSyncTogether(next)
              root.panelRoot.editingTarget = next ? "all" : "desktop"
            }
          }

          Text {
            Layout.fillWidth: true
            textFormat: Text.PlainText
            text: root.strings.t("studio.plugins.syncTogether")
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
            elide: Text.ElideRight
          }
        }

        Flow {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            text: (!root.svc || !root.svc.lockscreenInstalled || !root.svc.lukspageInstalled)
              ? root.strings.t("studio.plugins.installBoth")
              : root.strings.t("studio.plugins.enableBoth")
            iconText: "\u{F0431}"
            selected: true
            bordered: true
            fontSize: Style.font.caption
            accent: root.panelRoot.draftAccentHex
            enabled: !!root.svc && !root.svc.busyPluginAction && (!root.svc.lockscreenInstalled || !root.svc.lukspageInstalled || !root.svc.lockscreenEnabled || !root.svc.lukspageEnabled)
            onClicked: if (root.svc) root.svc.installOrEnableSubPlugin("both", true)
          }

          Button {
            text: root.strings.t("studio.plugins.copyFromDesktop")
            bordered: true
            fontSize: Style.font.caption
            enabled: !!root.svc
            onClicked: if (root.svc) {
              root.svc.copyTargetSettings("desktop", "lockscreen")
              root.svc.copyTargetSettings("desktop", "lukspage")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.applied")
            }
          }
        }

        Text {
          Layout.fillWidth: true
          visible: !!root.svc && root.svc.pluginActionMessage !== ""
          textFormat: Text.PlainText
          text: root.svc ? root.svc.pluginActionMessage : ""
          color: (root.svc && root.svc.pluginActionError) ? Commons.Color.urgent : root.panelRoot.draftAccentHex
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }
      }
    }

    // Card 1: Wallpaper / Desktop Background
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.03)
      borderSpec: Border.controlSpec(root.targetsObj.desktop !== false ? "selected" : "normal", Commons.Color.popups.text, root.svc ? root.svc.desktopAccentHex : root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: deskCol.implicitHeight + Style.space(14)

      ColumnLayout {
        id: deskCol
        anchors.fill: parent
        anchors.margins: Style.space(7)
        spacing: Style.space(6)

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)

          ToggleSwitch {
            checked: root.targetsObj.desktop !== false
            trackHeight: Style.space(18)
            onToggled: if (root.svc) root.svc.setTargetEnabled("desktop", root.targetsObj.desktop === false)
          }

          Column {
            Layout.fillWidth: true
            spacing: 1
            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: root.strings.t("studio.plugins.targetDesktop") + " (linuxfruitsaladai.omx-base-bg)"
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: root.strings.t("studio.plugins.status.active")
                + " · " + (root.desktopSpec ? (root.desktopSpec.wordmarkText || "OMARCHY") : "OMARCHY")
                + " · " + root.stopsFor(root.desktopSpec).length + "c"
              color: Qt.darker(Commons.Color.popups.text, 1.35)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }

          Row {
            spacing: 2
            Repeater {
              model: root.stopsFor(root.desktopSpec)
              delegate: Rectangle {
                required property string modelData
                width: Style.space(10); height: Style.space(16); radius: 2
                color: modelData
              }
            }
          }
        }

        Flow {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            text: root.strings.t("studio.plugins.applyCurrent")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.applyLivePalette(root.panelRoot.draftPaletteSpec, root.panelRoot.draftShowWordmark, root.panelRoot.selectedPresetId, root.panelRoot.draftEtchMode, root.panelRoot.draftWordmarkText, "desktop")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.appliedTarget").arg(root.strings.t("studio.plugins.targetDesktop"))
            }
          }

          Button {
            text: root.strings.t("studio.plugins.resetTarget")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.clearLiveOverride("desktop")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.reset")
            }
          }
        }
      }
    }

    // Card 2: Lock Screen (OMX-LockScreen-LFS)
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.03)
      borderSpec: Border.controlSpec(root.targetsObj.lockscreen !== false ? "selected" : "normal", Commons.Color.popups.text, root.svc ? root.svc.lockscreenAccentHex : root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: lockCol.implicitHeight + Style.space(14)

      ColumnLayout {
        id: lockCol
        anchors.fill: parent
        anchors.margins: Style.space(7)
        spacing: Style.space(6)

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)

          ToggleSwitch {
            checked: root.targetsObj.lockscreen !== false
            trackHeight: Style.space(18)
            onToggled: if (root.svc) root.svc.setTargetEnabled("lockscreen", root.targetsObj.lockscreen === false)
          }

          Column {
            Layout.fillWidth: true
            spacing: 1
            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: root.strings.t("studio.plugins.targetLockscreen") + " (linuxfruitsaladai.omx-lockscreen-lfs)"
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: (!root.svc ? "..."
                : (root.svc.lockscreenEnabled ? root.strings.t("studio.plugins.status.active")
                : (root.svc.lockscreenInstalled ? root.strings.t("studio.plugins.status.installed")
                : root.strings.t("studio.plugins.status.notInstalled"))))
                + " · " + (root.lockSpec ? (root.lockSpec.wordmarkText || "OMARCHY") : "OMARCHY")
                + " · " + root.stopsFor(root.lockSpec).length + "c"
              color: root.svc && root.svc.lockscreenEnabled ? "#9ece6a" : Qt.darker(Commons.Color.popups.text, 1.35)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }

          Row {
            spacing: 2
            Repeater {
              model: root.stopsFor(root.lockSpec)
              delegate: Rectangle {
                required property string modelData
                width: Style.space(10); height: Style.space(16); radius: 2
                color: modelData
              }
            }
          }
        }

        Flow {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            text: root.strings.t("studio.plugins.applyCurrent")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.applyLivePalette(root.panelRoot.draftPaletteSpec, root.panelRoot.draftShowWordmark, root.panelRoot.selectedPresetId, root.panelRoot.draftEtchMode, root.panelRoot.draftWordmarkText, "lockscreen")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.appliedTarget").arg(root.strings.t("studio.plugins.targetLockscreen"))
            }
          }

          Button {
            text: root.strings.t("studio.plugins.resetTarget")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.clearLiveOverride("lockscreen")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.reset")
            }
          }

          Button {
            text: root.strings.t("studio.plugins.preview")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) root.svc.previewLockScreen()
          }

          Button {
            text: !root.svc || !root.svc.lockscreenInstalled
              ? root.strings.t("studio.plugins.install")
              : (root.svc.lockscreenEnabled ? root.strings.t("studio.plugins.disable") : root.strings.t("studio.plugins.enable"))
            bordered: true
            fontSize: Style.font.caption
            enabled: !!root.svc && !root.svc.busyPluginAction
            onClicked: {
              if (!root.svc) return
              if (!root.svc.lockscreenInstalled) root.svc.installOrEnableSubPlugin("lockscreen", true)
              else root.svc.setSubPluginEnabled("linuxfruitsaladai.omx-lockscreen-lfs", !root.svc.lockscreenEnabled)
            }
          }
        }
      }
    }

    // Card 3: LUKS Boot Page (OMX-Lukspage)
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.03)
      borderSpec: Border.controlSpec(root.targetsObj.lukspage !== false ? "selected" : "normal", Commons.Color.popups.text, root.svc ? root.svc.lukspageAccentHex : root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: luksCol.implicitHeight + Style.space(14)

      ColumnLayout {
        id: luksCol
        anchors.fill: parent
        anchors.margins: Style.space(7)
        spacing: Style.space(6)

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)

          ToggleSwitch {
            checked: root.targetsObj.lukspage !== false
            trackHeight: Style.space(18)
            onToggled: if (root.svc) root.svc.setTargetEnabled("lukspage", root.targetsObj.lukspage === false)
          }

          Column {
            Layout.fillWidth: true
            spacing: 1
            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: root.strings.t("studio.plugins.targetLukspage") + " (linuxfruitsaladai.omx-lukspage)"
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: (!root.svc ? "..."
                : (root.svc.lukspageEnabled ? root.strings.t("studio.plugins.status.active")
                : (root.svc.lukspageInstalled ? root.strings.t("studio.plugins.status.installed")
                : root.strings.t("studio.plugins.status.notInstalled"))))
                + " · " + (root.luksSpec ? (root.luksSpec.wordmarkText || "OMARCHY") : "OMARCHY")
                + " · " + root.stopsFor(root.luksSpec).length + "c"
                + " · " + (root.svc && root.svc.lukspageBootHookActive
                  ? root.strings.t("studio.plugins.bootHookActive")
                  : root.strings.t("studio.plugins.bootHookMissing"))
              color: root.svc && root.svc.lukspageEnabled ? "#9ece6a" : Qt.darker(Commons.Color.popups.text, 1.35)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }

          Row {
            spacing: 2
            Repeater {
              model: root.stopsFor(root.luksSpec)
              delegate: Rectangle {
                required property string modelData
                width: Style.space(10); height: Style.space(16); radius: 2
                color: modelData
              }
            }
          }
        }

        Flow {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            text: root.strings.t("studio.plugins.applyCurrent")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.applyLivePalette(root.panelRoot.draftPaletteSpec, root.panelRoot.draftShowWordmark, root.panelRoot.selectedPresetId, root.panelRoot.draftEtchMode, root.panelRoot.draftWordmarkText, "lukspage")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.appliedTarget").arg(root.strings.t("studio.plugins.targetLukspage"))
            }
          }

          Button {
            text: root.strings.t("studio.plugins.resetTarget")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.clearLiveOverride("lukspage")
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.reset")
            }
          }

          Button {
            text: root.strings.t("studio.plugins.preview")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) root.svc.previewLuksPage()
          }

          Button {
            text: root.strings.t("studio.plugins.syncSplash")
            bordered: true
            fontSize: Style.font.caption
            onClicked: if (root.svc) {
              root.svc.syncLuksSplashColors(root.panelRoot.draftPaletteSpec, true)
              root.panelRoot.statusError = false
              root.panelRoot.statusMessage = root.strings.t("studio.status.appliedTarget").arg(root.strings.t("studio.plugins.targetLukspage"))
            }
          }

          Button {
            text: !root.svc || !root.svc.lukspageInstalled
              ? root.strings.t("studio.plugins.install")
              : (root.svc.lukspageEnabled ? root.strings.t("studio.plugins.disable") : root.strings.t("studio.plugins.enable"))
            bordered: true
            fontSize: Style.font.caption
            enabled: !!root.svc && !root.svc.busyPluginAction
            onClicked: {
              if (!root.svc) return
              if (!root.svc.lukspageInstalled) root.svc.installOrEnableSubPlugin("lukspage", true)
              else root.svc.setSubPluginEnabled("linuxfruitsaladai.omx-lukspage", !root.svc.lukspageEnabled)
            }
          }
        }
      }
    }
  }
}
