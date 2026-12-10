import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Tab 4: Cohesive OMX-Base Targets & Plugins Page.
// Allows choosing Desktop, Lock Screen, and LUKS Boot Page individually or together.
Flickable {
  id: root

  required property var panelRoot
  required property var strings

  readonly property var svc: panelRoot.service
  readonly property bool syncTogether: !svc || svc.syncTogether !== false
  readonly property var targetsObj: svc && svc.targets ? svc.targets : ({ desktop: true, lockscreen: true, lukspage: true })

  clip: true
  contentWidth: width
  contentHeight: col.implicitHeight + Style.space(10)
  boundsBehavior: Flickable.StopAtBounds

  ColumnLayout {
    id: col
    width: root.width - Style.space(6)
    spacing: Style.space(10)

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.space(8)

      Column {
        Layout.fillWidth: true
        spacing: 2
        Text {
          textFormat: Text.PlainText
          text: root.strings.t("studio.plugins.title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          font.bold: true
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

    // Master Sync Mode + Individual Target Editing Scope
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.04)
      borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: syncCol.implicitHeight + Style.space(16)

      ColumnLayout {
        id: syncCol
        anchors.fill: parent
        anchors.margins: Style.space(8)
        spacing: Style.space(8)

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
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(6)
          visible: !root.syncTogether

          Text {
            textFormat: Text.PlainText
            text: root.strings.t("studio.plugins.editingTarget") + ":"
            color: Qt.darker(Commons.Color.popups.text, 1.25)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Repeater {
            model: [
              { key: "desktop", labelKey: "studio.plugins.targetDesktop" },
              { key: "lockscreen", labelKey: "studio.plugins.targetLockscreen" },
              { key: "lukspage", labelKey: "studio.plugins.targetLukspage" }
            ]
            delegate: Button {
              required property var modelData
              text: root.strings.t(modelData.labelKey)
              selected: root.panelRoot.editingTarget === modelData.key
              bordered: true
              fontSize: Style.font.caption
              horizontalPadding: Style.space(8)
              verticalPadding: Style.space(3)
              onClicked: root.panelRoot.switchEditingTarget(modelData.key)
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            Layout.fillWidth: true
            text: root.strings.t("studio.plugins.installBoth")
            iconText: "\u{F0431}"
            selected: true
            bordered: true
            accent: root.panelRoot.draftAccentHex
            enabled: !!root.svc && !root.svc.busyPluginAction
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

    // Card 1: Desktop Background
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.03)
      borderSpec: Border.controlSpec(root.targetsObj.desktop !== false ? "selected" : "normal", Commons.Color.popups.text, root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: deskCol.implicitHeight + Style.space(16)

      RowLayout {
        id: deskCol
        anchors.fill: parent
        anchors.margins: Style.space(8)
        spacing: Style.space(8)

        ToggleSwitch {
          checked: root.targetsObj.desktop !== false
          trackHeight: Style.space(18)
          onToggled: if (root.svc) root.svc.setTargetEnabled("desktop", root.targetsObj.desktop === false)
        }

        Column {
          Layout.fillWidth: true
          spacing: 2
          Text {
            textFormat: Text.PlainText
            text: "OMX-Base Desktop (linuxfruitsaladai.omx-base-bg)"
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
            elide: Text.ElideRight
          }
          Text {
            textFormat: Text.PlainText
            text: root.strings.t("studio.plugins.status.active") + " · PixelField Background & Studio"
            color: Qt.darker(Commons.Color.popups.text, 1.35)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }
      }
    }

    // Card 2: Lock Screen (OMX-LockScreen-LFS)
    BorderSurface {
      Layout.fillWidth: true
      color: Qt.rgba(1, 1, 1, 0.03)
      borderSpec: Border.controlSpec(root.targetsObj.lockscreen !== false ? "selected" : "normal", Commons.Color.popups.text, root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: lockCol.implicitHeight + Style.space(16)

      ColumnLayout {
        id: lockCol
        anchors.fill: parent
        anchors.margins: Style.space(8)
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
            spacing: 2
            Text {
              textFormat: Text.PlainText
              text: "OMX-LockScreen-LFS (linuxfruitsaladai.omx-lockscreen-lfs)"
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              textFormat: Text.PlainText
              text: !root.svc ? "..."
                : (root.svc.lockscreenEnabled ? root.strings.t("studio.plugins.status.active")
                : (root.svc.lockscreenInstalled ? root.strings.t("studio.plugins.status.installed")
                : root.strings.t("studio.plugins.status.notInstalled")))
              color: root.svc && root.svc.lockscreenEnabled ? "#9ece6a" : Qt.darker(Commons.Color.popups.text, 1.35)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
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
      borderSpec: Border.controlSpec(root.targetsObj.lukspage !== false ? "selected" : "normal", Commons.Color.popups.text, root.panelRoot.draftAccentHex)
      radius: Style.cornerRadius
      implicitHeight: luksCol.implicitHeight + Style.space(16)

      ColumnLayout {
        id: luksCol
        anchors.fill: parent
        anchors.margins: Style.space(8)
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
            spacing: 2
            Text {
              textFormat: Text.PlainText
              text: "OMX-Lukspage (linuxfruitsaladai.omx-lukspage)"
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              textFormat: Text.PlainText
              text: (!root.svc ? "..."
                : (root.svc.lukspageEnabled ? root.strings.t("studio.plugins.status.active")
                : (root.svc.lukspageInstalled ? root.strings.t("studio.plugins.status.installed")
                : root.strings.t("studio.plugins.status.notInstalled"))))
                + " · " + (root.svc && root.svc.lukspageBootHookActive
                  ? root.strings.t("studio.plugins.bootHookActive")
                  : root.strings.t("studio.plugins.bootHookMissing"))
              color: root.svc && root.svc.lukspageEnabled ? "#9ece6a" : Qt.darker(Commons.Color.popups.text, 1.35)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(6)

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
              root.panelRoot.statusMessage = root.strings.t("studio.status.applied")
            }
          }

          Item { Layout.fillWidth: true }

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
