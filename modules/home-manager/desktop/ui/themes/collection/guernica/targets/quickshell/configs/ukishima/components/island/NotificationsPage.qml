import QtQuick
import QtQuick.Layouts

import "root:/data" as Data
import "root:/services" as Services

Item {
    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            spacing: 14

            Text {
                text: Services.Notifications.count + " saved"
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontXs
            }

            Item { Layout.fillWidth: true }

            TextAction {
                label: Services.Notifications.dnd ? "dnd: on" : "dnd: off"
                active: Services.Notifications.dnd
                onTriggered: Services.Notifications.toggleDnd()
            }

            TextAction {
                label: "clear"
                enabled: Services.Notifications.count > 0
                onTriggered: Services.Notifications.clearAll()
            }
        }

        ListView {
            id: notificationList

            Layout.fillWidth: true
            Layout.fillHeight: true
            model: Services.Notifications.historyModel
            spacing: 3
            clip: true

            delegate: Rectangle {
                id: row

                required property var modelData

                width: ListView.view.width
                height: rowContent.implicitHeight + 14
                radius: 6
                color: rowHover.hovered ? Data.Settings.hoverBg : "transparent"

                HoverHandler {
                    id: rowHover
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Services.Notifications.invokeDefault(row.modelData)
                }

                ColumnLayout {
                    id: rowContent

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Image {
                            Layout.preferredWidth: 14
                            Layout.preferredHeight: 14
                            sourceSize: Qt.size(width, height)
                            fillMode: Image.PreserveAspectFit
                            source: Services.Notifications.iconFor(row.modelData)
                        }

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.summary
                            textFormat: Text.PlainText
                            color: Data.Settings.fgColor
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontSm
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            text: row.modelData.appName || row.modelData.desktopEntry || ""
                            textFormat: Text.PlainText
                            color: Data.Settings.fgDim
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontXs
                            visible: !rowHover.hovered
                        }

                        Text {
                            text: "×"
                            color: dismissMouse.containsMouse ? Data.Settings.errorColor : Data.Settings.fgDim
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontSm
                            visible: rowHover.hovered

                            MouseArea {
                                id: dismissMouse
                                anchors.fill: parent
                                anchors.margins: -6
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Services.Notifications.dismiss(row.modelData)
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.leftMargin: 22
                        text: row.modelData.body
                        textFormat: Text.PlainText
                        color: Data.Settings.fgDim
                        font.family: "monospace"
                        font.pixelSize: Data.Settings.fontXs
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        visible: text !== ""
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: notificationList.count === 0
                text: Data.Settings.notificationsEnabled
                    ? "No notifications"
                    : "Mako owns notifications"
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
            }
        }
    }

    component TextAction: Text {
        property bool active: false
        signal triggered()

        color: !enabled
            ? Qt.alpha(Data.Settings.fgDim, 0.5)
            : active || actionMouse.containsMouse
                ? Data.Settings.warmAccent
                : Data.Settings.fgDim
        font.family: "monospace"
        font.pixelSize: Data.Settings.fontXs
        text: label
        property string label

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
