import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import "root:/data" as Data

Row {
    id: root

    spacing: Data.Settings.spacingXs

    readonly property var items: SystemTray.items.values.filter(item => item.id !== "blueman")
    readonly property int itemCount: items.length

    Repeater {
        model: root.items

        Image {
            required property SystemTrayItem modelData

            source: modelData.icon
            width: Data.Settings.iconLg
            height: Data.Settings.iconLg
            sourceSize: Qt.size(Data.Settings.iconLg, Data.Settings.iconLg)

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => mouse.button === Qt.LeftButton ? modelData.activate() : modelData.display()
            }
        }
    }
}
