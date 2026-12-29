import QtQuick
import QtQuick.Layouts
import Quickshell

import "root:/data" as Data
import "root:/services" as Services

Item {
    id: root

    Component.onCompleted: firstAction.forceActiveFocus()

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
                id: firstAction
                name: "Wi-Fi"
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
                onTriggered: {
                    Data.Runtime.closeAll()
                    Quickshell.execDetached(["qs-network-settings"])
                }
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
                onTriggered: Data.Runtime.openPage("bluetooth")
            }

            TextAction {
                name: "Bluetooth power"
                label: Services.Bluetooth.powered ? "on" : "off"
                active: Services.Bluetooth.powered
                onTriggered: Services.Bluetooth.toggle()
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
}
