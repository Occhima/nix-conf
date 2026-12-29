import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import "root:/data" as Data

Row {
    id: root

    spacing: Data.Settings.spacingXs

    readonly property var items: SystemTray.items.values.filter(item => item.id !== "blueman")
    readonly property int itemCount: items.length
    property Item hoveredItem: null

    Repeater {
        model: root.items

        Image {
            id: trayIcon

            required property SystemTrayItem modelData
            readonly property string label: modelData.tooltipTitle || modelData.title || modelData.id

            Accessible.role: Accessible.Button
            Accessible.name: label

            source: modelData.icon
            width: Data.Settings.iconLg
            height: Data.Settings.iconLg
            sourceSize: Qt.size(Data.Settings.iconLg, Data.Settings.iconLg)

            MouseArea {
                anchors.fill: parent
                anchors.margins: -2
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onContainsMouseChanged: {
                    if (containsMouse) root.hoveredItem = trayIcon
                    else if (root.hoveredItem === trayIcon) root.hoveredItem = null
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                        modelData.activate()
                        return
                    }
                    const point = trayIcon.mapToItem(null, 0, trayIcon.height + 8)
                    modelData.display(trayIcon.QsWindow.window, point.x, point.y)
                }
            }
        }
    }
}
