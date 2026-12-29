import QtQuick
import QtQuick.Layouts

import "root:/data" as Data
import "root:/services" as Services

Item {
    id: root

    function send(): void {
        if (Services.Ai.busy || search.text.trim().length === 0)
            return
        if (Services.Ai.send(search.text.trim()))
            search.text = ""
    }

    readonly property var actions: [
        { key: "Alt+D", label: "talk", run: () => Data.Runtime.openPage("voice") },
        { key: "Alt+N", label: "new", run: () => Services.Ai.newChat() }
    ]

    Repeater {
        model: root.actions

        Item {
            required property var modelData

            Shortcut {
                sequence: modelData.key
                onActivated: modelData.run()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        SearchHeader {
            id: search
            Layout.fillWidth: true
            placeholder: "Ask"
            icon: "ai"
            meta: Services.Ai.busy
                ? "thinking"
                : Services.Ai.available ? Services.Ai.model.id : "opencode offline, Enter retries"
            onAccepted: root.send()
        }

        ListView {
            id: transcript

            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: count > 0
            model: Services.Ai.messages
            spacing: 8
            clip: true
            onCountChanged: positionViewAtEnd()
            onContentHeightChanged: positionViewAtEnd()

            delegate: TextEdit {
                required property int index
                required property var modelData

                width: ListView.view.width
                leftPadding: 8
                rightPadding: 8
                topPadding: modelData.role === "user" && index > 0 ? 12 : 0
                text: modelData.role === "user" ? "› " + modelData.text : modelData.text
                textFormat: modelData.role === "assistant" ? TextEdit.MarkdownText : TextEdit.PlainText
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.Wrap
                color: modelData.role === "assistant" ? Data.Settings.fgColor : Data.Settings.fgDim
                selectionColor: Qt.alpha(Data.Settings.warmAccent, 0.38)
                selectedTextColor: Data.Settings.fgColor
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            spacing: 12

            Repeater {
                model: root.actions

                Item {
                    required property var modelData

                    implicitWidth: action.implicitWidth
                    implicitHeight: action.implicitHeight

                    RowLayout {
                        id: action
                        spacing: 4

                        Rectangle {
                            implicitWidth: keyLabel.implicitWidth + 8
                            implicitHeight: 16
                            radius: 4
                            color: actionMouse.containsMouse ? Data.Settings.hoverBg : "transparent"
                            border.width: 1
                            border.color: Data.Settings.borderNormal

                            Text {
                                id: keyLabel
                                anchors.centerIn: parent
                                text: modelData.key
                                color: Data.Settings.fgDim
                                font.family: "monospace"
                                font.pixelSize: Data.Settings.fontXs
                            }
                        }

                        Text {
                            text: modelData.label
                            color: actionMouse.containsMouse ? Data.Settings.fgColor : Data.Settings.fgDim
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontXs
                        }
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        anchors.margins: -5
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.run()
                    }
                }
            }
        }
    }
}
