import QtQuick

import "root:/data" as Data

Text {
    id: root

    property string label: ""
    property string name: label
    property bool active: false

    signal triggered()

    activeFocusOnTab: true
    text: label
    color: !enabled
        ? Qt.alpha(Data.Settings.fgDim, 0.5)
        : active || activeFocus || actionMouse.containsMouse
            ? Data.Settings.warmAccent
            : Data.Settings.fgDim
    font.family: "monospace"
    font.pixelSize: Data.Settings.fontXs

    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.focusable: true
    Accessible.onPressAction: triggered()

    Keys.onPressed: event => {
        if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) {
            if (!event.isAutoRepeat)
                root.triggered()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: -6
        anchors.rightMargin: -6
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        z: -1
        radius: 5
        color: actionMouse.containsMouse ? Data.Settings.hoverBg : "transparent"
        border.width: root.activeFocus ? 1 : 0
        border.color: Data.Settings.focusRing
    }

    MouseArea {
        id: actionMouse
        anchors.fill: parent
        anchors.leftMargin: -7
        anchors.rightMargin: -7
        anchors.topMargin: -8
        anchors.bottomMargin: -8
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.triggered()
    }
}
