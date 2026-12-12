import QtQuick
import QtQuick.Layouts

import "root:/data" as Data
import "root:/services" as Services

Item {
    readonly property var line: Services.Ai.voiceLine

    Component.onCompleted: Services.Ai.startVoice()

    Connections {
        target: Services.Ai

        function onVoiceChanged(): void {
            if (Services.Ai.voice === "off")
                Data.Runtime.closeAll()
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 20

        VoiceDrop {
            id: drop

            Layout.preferredWidth: 80
            Layout.preferredHeight: 80
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: drop.mode
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontXs
            }

            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: line ? (line.role === "user" ? "› " : "") + line.text : ""
                color: line?.role === "assistant" ? Data.Settings.fgColor : Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }
}
