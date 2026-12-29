import QtQuick
import QtQuick.Layouts

import "root:/data" as Data

Rectangle {
    id: root

    property string glyph: ""
    property string text: ""
    property string label: ""
    property color accent: Data.Settings.fgColor
    property bool selected: false
    property bool unread: false

    signal triggered()

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: triggered()

    implicitWidth: iconRow.implicitWidth + 8
    implicitHeight: 28
    radius: 8
    color: iconMouse.containsMouse ? Data.Settings.hoverBg : "transparent"

    Behavior on color { ColorAnimation { duration: Data.Settings.animFast } }

    RowLayout {
        id: iconRow
        anchors.centerIn: parent
        spacing: 6

        Item {
            visible: root.glyph.length > 0
            Layout.preferredWidth: Data.Settings.iconMd
            Layout.preferredHeight: Data.Settings.iconMd

            GlyphIcon {
                anchors.fill: parent
                name: root.glyph
                color: root.selected || iconMouse.containsMouse ? root.accent : Data.Settings.fgDim
                opacity: root.enabled ? 1 : 0.28
            }

            Rectangle {
                visible: root.unread
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: -3
                anchors.rightMargin: -3
                width: 6
                height: 6
                radius: 3
                color: root.accent
            }
        }

        Text {
            visible: root.text.length > 0
            text: root.text
            color: root.selected ? root.accent : Data.Settings.fgDim
            font.family: "monospace"
            font.pixelSize: Data.Settings.fontSm
            font.weight: Font.Medium
        }
    }

    MouseArea {
        id: iconMouse
        anchors.fill: parent
        anchors.leftMargin: -2
        anchors.rightMargin: -2
        anchors.topMargin: -5
        anchors.bottomMargin: -5
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onContainsMouseChanged: {
            if (containsMouse) Data.Runtime.hintItem = root
            else if (Data.Runtime.hintItem === root) Data.Runtime.hintItem = null
        }
        onClicked: root.triggered()
    }
}
