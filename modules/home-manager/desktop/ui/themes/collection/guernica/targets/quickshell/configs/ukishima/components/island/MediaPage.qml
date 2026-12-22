import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

import "root:/data" as Data
import "root:/services" as Services

Item {
    id: root

    readonly property var activePlayer: {
        const players = Mpris.players.values
        for (let i = 0; i < players.length; i++)
            if (players[i] && players[i].isPlaying) return players[i]
        return players.length > 0 ? players[0] : null
    }
    readonly property real progress: {
        const player = activePlayer
        if (!player || !player.length || player.length <= 0) return 0
        return Data.Utils.clamp01(player.position / player.length)
    }

    RowLayout {
        anchors.fill: parent
        spacing: Data.Settings.spacingMd

        Rectangle {
            Layout.preferredWidth: height
            Layout.fillHeight: true
            radius: 6
            clip: true
            color: Data.Settings.bgLight
            border.width: 1
            border.color: Data.Settings.hairline

            Image {
                id: artwork
                anchors.fill: parent
                anchors.margins: 1
                source: Data.Utils.safeUrl(root.activePlayer?.trackArtUrl)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: artwork.status !== Image.Ready
                text: "音"
                color: Data.Settings.fgDim
                font.pixelSize: 26
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: Data.Utils.safeString(root.activePlayer?.trackTitle, "Nothing playing")
                textFormat: Text.PlainText
                color: Data.Settings.fgColor
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: Data.Utils.safeString(root.activePlayer?.trackArtist, "start an MPRIS player")
                textFormat: Text.PlainText
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontXs
                elide: Text.ElideRight
            }

            Item { Layout.fillHeight: true }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 2
                color: Data.Settings.bgLighter

                Rectangle {
                    width: parent.width * root.progress
                    height: parent.height
                    color: Data.Settings.fgColor

                    Behavior on width {
                        NumberAnimation {
                            duration: Data.Settings.animShort
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 14

                TextAction {
                    label: "prev"
                    enabled: root.activePlayer?.canGoPrevious ?? false
                    onTriggered: root.activePlayer.previous()
                }
                TextAction {
                    label: root.activePlayer?.isPlaying ? "pause" : "play"
                    active: root.activePlayer?.isPlaying ?? false
                    enabled: root.activePlayer?.canTogglePlaying ?? false
                    onTriggered: root.activePlayer.togglePlaying()
                }
                TextAction {
                    label: "next"
                    enabled: root.activePlayer?.canGoNext ?? false
                    onTriggered: root.activePlayer.next()
                }

                Item { Layout.fillWidth: true }

                TextAction {
                    label: !Services.Pipewire.sinkReady
                        ? "vol --%"
                        : Services.Pipewire.muted
                            ? "vol: muted"
                            : "vol " + Math.round(Services.Pipewire.volume * 100) + "%"
                    active: Services.Pipewire.muted
                    enabled: Services.Pipewire.sinkReady
                    onTriggered: Services.Pipewire.toggleMute()
                }
            }
        }
    }

    component TextAction: Text {
        property bool active: false
        property string label
        signal triggered()

        color: !enabled
            ? Qt.alpha(Data.Settings.fgDim, 0.5)
            : active || actionMouse.containsMouse
                ? Data.Settings.warmAccent
                : Data.Settings.fgDim
        font.family: "monospace"
        font.pixelSize: Data.Settings.fontXs
        text: label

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
