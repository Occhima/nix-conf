import QtQuick
import QtQuick.Layouts

import "root:/data" as Data
import "root:/services" as Services

ColumnLayout {
    id: root

    property var notification: null
    property int extra: 0
    readonly property var actions: [...(notification?.actions ?? [])]
        .filter(action => action.identifier !== "default")
        .slice(0, 3)

    spacing: 3

    Accessible.role: Accessible.AlertMessage
    Accessible.name: (notification?.appName ?? "") + ": " + (notification?.summary ?? "")

    RowLayout {
        Layout.fillWidth: true
        spacing: 9

        Image {
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            sourceSize: Qt.size(width, height)
            fillMode: Image.PreserveAspectFit
            source: Services.Notifications.iconFor(root.notification)
        }

        Text {
            Layout.fillWidth: true
            text: root.notification?.summary ?? ""
            textFormat: Text.PlainText
            color: Data.Settings.fgColor
            font.family: "monospace"
            font.pixelSize: Data.Settings.fontSm
            font.weight: Font.DemiBold
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        Text {
            Layout.maximumWidth: 130
            text: (root.notification?.appName ?? "") + (root.extra > 0 ? "  +" + root.extra : "")
            textFormat: Text.PlainText
            color: Data.Settings.fgDim
            font.family: "monospace"
            font.pixelSize: Data.Settings.fontXs
            elide: Text.ElideRight
        }
    }

    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 25
        visible: text.length > 0
        text: (root.notification?.body ?? "").trim()
        textFormat: Text.PlainText
        color: Data.Settings.fgDim
        font.family: "monospace"
        font.pixelSize: Data.Settings.fontXs
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
    }

    Row {
        Layout.leftMargin: 25
        Layout.topMargin: 5
        visible: root.actions.length > 0
        spacing: 16

        Repeater {
            model: root.actions

            TextAction {
                required property var modelData

                label: modelData.text
                active: true
                onTriggered: {
                    const notification = root.notification
                    modelData.invoke()
                    if (notification)
                        Services.Notifications.hideToast(notification)
                }
            }
        }
    }
}
