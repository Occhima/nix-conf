import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.WindowManager

import "root:/data" as Data

Row {
    id: root

    required property var screen

    spacing: 0

    readonly property bool usingNiri: Boolean(Quickshell.env("NIRI_SOCKET"))
    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property var niriProjection: usingNiri && screen
        ? WindowManager.screenProjection(screen)
        : null
    readonly property var workspaces: {
        if (usingNiri) {
            const result = niriProjection
                ? [...niriProjection.windowsets].filter(workspace => workspace.shouldDisplay)
                : []
            result.sort((left, right) => (left.coordinates[1] ?? 0) - (right.coordinates[1] ?? 0))
            return result
        }

        if (!monitor)
            return []

        const result = []
        for (const workspace of Hyprland.workspaces.values) {
            if (workspace.monitor?.name === monitor.name)
                result.push(workspace)
        }
        result.sort((left, right) => left.id - right.id)
        return result
    }

    Repeater {
        model: root.workspaces

        Item {
            id: cell

            required property var modelData
            required property int index

            readonly property bool active: modelData?.active ?? false
            readonly property bool occupied: root.usingNiri
                || (modelData?.toplevels?.values?.length ?? 0) > 0

            anchors.verticalCenter: parent.verticalCenter
            width: mark.width + 8
            height: 34

            Accessible.role: Accessible.Button
            Accessible.name: "Workspace " + (index + 1)
            Accessible.selected: active

            Rectangle {
                id: mark

                anchors.centerIn: parent
                width: cell.active ? 17 : cell.occupied ? 8 : 4
                height: 4
                radius: 2
                color: cell.active || markMouse.containsMouse
                    ? Data.Settings.fgColor
                    : cell.occupied
                        ? Data.Settings.fgDim
                        : Qt.alpha(Data.Settings.fgColor, 0.45)

                Behavior on width {
                    NumberAnimation {
                        duration: Data.Settings.animShort
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation { duration: Data.Settings.animShort }
                }
            }

            MouseArea {
                id: markMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!root.usingNiri || cell.modelData.canActivate)
                        cell.modelData.activate()
                }
            }
        }
    }
}
