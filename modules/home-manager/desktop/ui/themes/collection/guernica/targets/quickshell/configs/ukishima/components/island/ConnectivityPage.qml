import QtQuick
import QtQuick.Layouts
import Quickshell

import "root:/data" as Data
import "root:/services" as Services

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 3

        StatusRow {
            label: "wifi"
            value: Services.Networking.wifiConnected
                ? Services.Networking.wifiSsid
                : Services.Networking.wifiEnabled ? "not connected" : "off"
            live: Services.Networking.wifiConnected

            TextAction {
                label: Services.Networking.wifiEnabled ? "on" : "off"
                active: Services.Networking.wifiEnabled
                onTriggered: Services.Networking.toggleWifi()
            }
        }

        StatusRow {
            label: "ethernet"
            value: Services.Networking.ethernetConnected ? "connected" : "—"
            live: Services.Networking.ethernetConnected

            TextAction {
                label: "settings →"
                onTriggered: Quickshell.execDetached(["qs-network-settings"])
            }
        }

        StatusRow {
            label: "bluetooth"
            value: Services.Bluetooth.connected
                ? (Services.Bluetooth.connectedDevice?.name ?? "connected")
                : Services.Bluetooth.powered ? "on" : "off"
            live: Services.Bluetooth.connected

            TextAction {
                label: "devices →"
                onTriggered: Data.Runtime.togglePage("bluetooth")
            }

            TextAction {
                label: Services.Bluetooth.powered ? "on" : "off"
                active: Services.Bluetooth.powered
                onTriggered: Services.Bluetooth.toggle()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            color: Data.Settings.hairline
        }

        StatusRow {
            label: "volume"
            live: !Services.Pipewire.muted

            Item {
                id: volumeTrack

                Layout.fillWidth: true
                Layout.preferredHeight: 14

                readonly property real level: Services.Pipewire.sinkReady ? Services.Pipewire.volume : 0

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: 2
                    color: Data.Settings.bgLighter

                    Rectangle {
                        width: parent.width * Data.Utils.clamp01(volumeTrack.level)
                        height: parent.height
                        color: Services.Pipewire.muted ? Data.Settings.fgDim : Data.Settings.fgColor
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: Services.Pipewire.sinkReady
                    cursorShape: Qt.PointingHandCursor
                    onPressed: mouse => Services.Pipewire.setVolume(Data.Utils.clamp01(mouse.x / width))
                    onPositionChanged: mouse => {
                        if (pressed)
                            Services.Pipewire.setVolume(Data.Utils.clamp01(mouse.x / width))
                    }
                }
            }

            Text {
                Layout.preferredWidth: 34
                horizontalAlignment: Text.AlignRight
                text: Services.Pipewire.sinkReady
                    ? Math.round(Services.Pipewire.volume * 100) + "%"
                    : "--%"
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontXs
            }

            TextAction {
                label: Services.Pipewire.muted ? "muted" : "mute"
                active: Services.Pipewire.muted
                enabled: Services.Pipewire.sinkReady
                onTriggered: Services.Pipewire.toggleMute()
            }
        }

        StatusRow {
            visible: Data.Settings.notificationsEnabled
            label: "dnd"
            value: Services.Notifications.count + " saved"

            TextAction {
                label: Services.Notifications.dnd ? "on" : "off"
                active: Services.Notifications.dnd
                onTriggered: Services.Notifications.toggleDnd()
            }
        }

        Item { Layout.fillHeight: true }
    }

    component StatusRow: Rectangle {
        id: row

        property string label
        property string value: ""
        property bool live: false
        default property alias actions: actionRow.data

        Layout.fillWidth: true
        Layout.preferredHeight: 32
        radius: 6
        color: rowHover.hovered ? Data.Settings.hoverBg : "transparent"

        HoverHandler {
            id: rowHover
        }

        RowLayout {
            id: actionRow

            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 14

            Text {
                Layout.preferredWidth: 72
                text: row.label
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontXs
            }

            Text {
                Layout.fillWidth: true
                visible: row.value !== ""
                text: row.value
                textFormat: Text.PlainText
                color: row.live ? Data.Settings.fgColor : Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
                font.weight: row.live ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
            }
        }
    }

    component TextAction: Text {
        property bool active: false
        property string label
        signal triggered()

        color: !enabled
            ? Qt.alpha(Data.Settings.fgDim, 0.5)
            : active || actionMouse.containsMouse
                ? Data.Settings.warmAccent
                : Data.Settings.fgDim
        font.family: "monospace"
        font.pixelSize: Data.Settings.fontXs
        text: label

        MouseArea {
            id: actionMouse
            anchors.fill: parent
            anchors.margins: -4
            enabled: parent.enabled
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }
}
