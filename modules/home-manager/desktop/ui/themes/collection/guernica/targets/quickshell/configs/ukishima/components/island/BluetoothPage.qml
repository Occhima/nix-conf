import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

import "root:/data" as Data
import "root:/services" as Services

Item {
    id: root

    readonly property real wantedHeight: 36 + Math.max(60, deviceList.count * 43 - 3)

    function toggleDevice(device): void {
        if (!device)
            return
        if (device.connected)
            Services.Bluetooth.disconnectDevice(device)
        else if (device.paired)
            Services.Bluetooth.connectDevice(device)
        else
            device.pair()
    }

    Component.onCompleted: {
        if (deviceList.count > 0)
            deviceList.forceActiveFocus()
        else
            powerAction.forceActiveFocus()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 28
            spacing: 14

            Text {
                text: Services.Bluetooth.adapter?.discovering ? "Scanning…" : Services.Bluetooth.statusText
                color: Services.Bluetooth.adapter?.discovering
                    ? Data.Settings.warmAccent
                    : Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontXs
            }

            Item { Layout.fillWidth: true }

            TextAction {
                label: Services.Bluetooth.adapter?.discovering ? "stop" : "scan"
                enabled: Services.Bluetooth.powered
                onTriggered: {
                    if (Services.Bluetooth.adapter?.discovering)
                        Services.Bluetooth.stopDiscovery()
                    else
                        Services.Bluetooth.startDiscovery()
                }
            }

            TextAction {
                id: powerAction
                label: Services.Bluetooth.powered ? "power: on" : "power: off"
                active: Services.Bluetooth.powered
                onTriggered: Services.Bluetooth.toggle()
            }
        }

        ListView {
            id: deviceList

            Layout.fillWidth: true
            Layout.fillHeight: true
            model: Services.Bluetooth.devices
            spacing: 3
            clip: true
            activeFocusOnTab: count > 0
            Keys.onReturnPressed: root.toggleDevice(currentItem?.modelData)
            Keys.onEnterPressed: root.toggleDevice(currentItem?.modelData)

            delegate: Rectangle {
                id: deviceRow

                required property int index
                required property BluetoothDevice modelData

                readonly property bool connected: modelData?.connected ?? false
                readonly property bool paired: modelData?.paired ?? false
                readonly property bool current: ListView.isCurrentItem && deviceList.activeFocus

                Accessible.role: Accessible.ListItem
                Accessible.name: modelData?.name ?? ""

                width: ListView.view.width
                height: 40
                radius: 6
                color: rowHover.hovered || current ? Data.Settings.hoverBg : "transparent"
                border.width: current ? 1 : 0
                border.color: Data.Settings.focusRing

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Image {
                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        sourceSize: Qt.size(width, height)
                        opacity: deviceRow.connected ? 1 : 0.6
                        source: Quickshell.iconPath(
                            deviceRow.modelData.icon?.length
                                ? deviceRow.modelData.icon
                                : "bluetooth-symbolic"
                        )
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            text: deviceRow.modelData.name || "Unknown device"
                            color: Data.Settings.fgColor
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontSm
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: deviceRow.connected
                                ? "Connected · " + deviceRow.modelData.address
                                : deviceRow.paired
                                    ? "Paired · " + deviceRow.modelData.address
                                    : deviceRow.modelData.address
                            color: deviceRow.connected
                                ? Data.Settings.fgColor
                                : Data.Settings.fgDim
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontXs
                            elide: Text.ElideRight
                        }
                    }

                    TextAction {
                        activeFocusOnTab: false
                        active: rowHover.hovered || deviceRow.current
                        label: deviceRow.connected
                            ? "disconnect →"
                            : deviceRow.paired
                                ? "connect →"
                                : "pair →"
                        onTriggered: root.toggleDevice(deviceRow.modelData)
                    }
                }

                HoverHandler {
                    id: rowHover
                }
            }

            Text {
                anchors.centerIn: parent
                visible: !Services.Bluetooth.powered || deviceList.count === 0
                text: Services.Bluetooth.powered
                    ? "No Bluetooth devices found"
                    : "Bluetooth is switched off"
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
            }
        }
    }
}
