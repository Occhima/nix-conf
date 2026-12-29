import QtQuick
import Quickshell

import "root:/data" as Data

Item {
    id: root

    property int currentIndex: 0
    property bool holding: false
    property real holdProgress: 0

    readonly property var actions: [
        { label: "Lock", icon: "lock", confirm: false, command: ["qs-lock"] },
        { label: "Log out", icon: "logout", confirm: true, command: ["qs-session-exit"] },
        { label: "Sleep", icon: "moon", confirm: false, command: ["systemctl", "suspend"] },
        { label: "Restart", icon: "restart", confirm: true, command: ["systemctl", "reboot"] },
        { label: "Shutdown", icon: "power", confirm: true, command: ["systemctl", "poweroff"] }
    ]
    readonly property var current: actions[currentIndex]

    function run(): void {
        const command = current.command
        Data.Runtime.closeAll()
        Quickshell.execDetached(command)
    }

    function select(index): void {
        if (index === currentIndex)
            return
        release()
        currentIndex = (index + actions.length) % actions.length
    }

    function press(): void {
        if (current.confirm)
            holding = true
        else
            run()
    }

    function release(): void {
        holding = false
    }

    onHoldingChanged: {
        if (holding) {
            holdDrain.stop()
            holdFill.start()
        } else {
            holdFill.stop()
            holdDrain.start()
        }
    }

    NumberAnimation {
        id: holdFill
        target: root
        property: "holdProgress"
        from: 0
        to: 1
        duration: 900
        onFinished: root.run()
    }

    NumberAnimation {
        id: holdDrain
        target: root
        property: "holdProgress"
        to: 0
        duration: Data.Settings.animShort
    }

    activeFocusOnTab: true
    onActiveFocusChanged: if (!activeFocus) release()
    Component.onCompleted: forceActiveFocus()

    Keys.onPressed: event => {
        if ([Qt.Key_Right, Qt.Key_Down, Qt.Key_Tab].includes(event.key))
            select(currentIndex + 1)
        else if ([Qt.Key_Left, Qt.Key_Up, Qt.Key_Backtab].includes(event.key))
            select(currentIndex - 1)
        else if ([Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
            if (!event.isAutoRepeat)
                press()
        } else
            return
        event.accepted = true
    }
    Keys.onReleased: event => {
        if (!event.isAutoRepeat && [Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
            release()
            event.accepted = true
        }
    }

    Row {
        id: tiles

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        spacing: 6

        Repeater {
            model: root.actions

            Item {
                id: cell

                required property int index
                required property var modelData
                readonly property bool selected: root.currentIndex === index

                width: index === 3 ? 74 : 62
                height: 62

                Rectangle {
                    visible: cell.index === 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 30
                    x: 2
                    color: Data.Settings.hairline
                }

                Rectangle {
                    id: tile

                    anchors.right: parent.right
                    width: 62
                    height: 62
                    radius: 10
                    clip: true
                    color: cell.selected ? Data.Settings.hoverBg : "transparent"
                    border.width: 1
                    border.color: !cell.selected
                        ? Data.Settings.borderSubtle
                        : cell.modelData.confirm
                            ? Data.Settings.errorColor
                            : Data.Settings.focusRing

                    Accessible.role: Accessible.Button
                    Accessible.name: cell.modelData.label
                    Accessible.description: cell.modelData.confirm ? "Hold to confirm" : ""

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: cell.selected ? parent.height * root.holdProgress : 0
                        radius: parent.radius
                        color: Qt.alpha(Data.Settings.errorColor, 0.38)
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 6

                        GlyphIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Data.Settings.iconMd
                            height: Data.Settings.iconMd
                            name: cell.modelData.icon
                            color: cell.selected ? Data.Settings.fgColor : Data.Settings.fgDim
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: cell.modelData.label
                            color: cell.selected ? Data.Settings.fgColor : Data.Settings.fgDim
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontXs
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.select(cell.index)
                        onExited: root.release()
                        onCanceled: root.release()
                        onPressed: {
                            root.select(cell.index)
                            if (cell.modelData.confirm)
                                root.press()
                        }
                        onReleased: root.release()
                        onClicked: if (!cell.modelData.confirm) root.run()
                    }
                }
            }
        }
    }

    Text {
        anchors.top: tiles.bottom
        anchors.topMargin: 9
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.current.confirm
            ? "hold Enter or click to " + root.current.label.toLowerCase()
            : "Enter or click to " + root.current.label.toLowerCase()
        color: Data.Settings.fgDim
        font.family: "monospace"
        font.pixelSize: Data.Settings.fontXs
    }
}
