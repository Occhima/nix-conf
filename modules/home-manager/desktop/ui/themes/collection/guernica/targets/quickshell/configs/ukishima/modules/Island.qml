import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland

import "root:/components/bar" as Bar
import "root:/components/island" as IslandComponents
import "root:/data" as Data
import "root:/services" as Services

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: Data.Settings.islandDockHeight + Data.Settings.islandMargin
            aboveWindows: true

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: exclusiveZone
            mask: emptyReserveRegion

            Region { id: emptyReserveRegion }

            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "guernica-ukishima-reserve"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: islandWindow

            required property var modelData

            readonly property bool surfaceOpen: Data.Runtime.surfaceOpen
            readonly property bool searchSurface: Data.Runtime.activePage === "launcher"
                || Data.Runtime.activePage === "clipboard"
                || Data.Runtime.activePage === "voice"
                || Data.Runtime.activePage === "ai"
            readonly property bool dockExpanded: dockHover.hovered || surfaceOpen
            readonly property real availableWidth: Math.max(
                320,
                (screen?.width ?? 1920) - Data.Settings.spacingXxl * 2
            )

            readonly property var pages: ({
                launcher: { size: [430, 374], component: launcherPage, title: "", glyph: "search" },
                clipboard: { size: [430, 350], component: clipboardPage, title: "", glyph: "clipboard" },
                bluetooth: { size: [420, 340], component: bluetoothPage, title: "Bluetooth", glyph: "bluetooth" },
                mixer: { size: [420, 272], component: mixerPage, title: "Mixer", glyph: "mixer" },
                calendar: { size: [500, 280], component: calendarPage, title: "Weather / Calendar", glyph: Services.Weather.glyph },
                media: { size: [430, 176], component: mediaPage, title: "Media", glyph: "music" },
                network: { size: [430, 252], component: connectivityPage, title: "Network",
                    glyph: Services.Networking.ethernetConnected ? "ethernet" : "wifi" },
                notifications: { size: [430, 400], component: notificationsPage, title: "Notifications", glyph: "bell" },
                power: { size: [370, 176], component: powerPage, title: "Power", glyph: "power" },
                system: { size: [430, 248], component: systemPage, title: "System", glyph: "monitor" },
                ai: { size: [430, Services.Ai.messages.length > 0 ? Math.round((screen?.height ?? 1200) * 0.5) : 92], component: aiPage, title: "", glyph: "ai" },
                voice: { size: [420, 120], component: voicePage, title: "", glyph: "mic" }
            })
            readonly property var page: pages[Data.Runtime.activePage] ?? pages.system

            readonly property real targetWidth: Math.min(
                availableWidth,
                surfaceOpen
                    ? page.size[0]
                    : dockRow.implicitWidth + Data.Settings.islandDockPadding * 2
            )
            readonly property real targetHeight: surfaceOpen
                ? page.size[1]
                : Data.Settings.islandDockHeight

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            mask: surfaceOpen ? fullRegion : dockRegion

            BackgroundEffect.blurRegion: Region {
                item: island
                radius: island.radius
            }

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "guernica-ukishima"
            WlrLayershell.keyboardFocus: surfaceOpen
                ? WlrKeyboardFocus.Exclusive
                : WlrKeyboardFocus.None

            Region {
                id: dockRegion
                x: island.x - 8
                y: island.y
                width: island.width + 24
                height: island.height
            }

            Region {
                id: fullRegion
                width: islandWindow.width
                height: islandWindow.height
            }

            onSurfaceOpenChanged: {
                if (surfaceOpen)
                    focusScope.forceActiveFocus()
            }

            FocusScope {
                id: focusScope

                anchors.fill: parent
                focus: islandWindow.surfaceOpen

                Keys.onEscapePressed: Data.Runtime.closeAll()

                MouseArea {
                    anchors.fill: parent
                    enabled: islandWindow.surfaceOpen
                    acceptedButtons: Qt.AllButtons
                    onPressed: mouse => {
                        const inside = mouse.x >= island.x
                            && mouse.x <= island.x + island.width
                            && mouse.y >= island.y
                            && mouse.y <= island.y + island.height
                        if (!inside)
                            Data.Runtime.closeAll()
                    }
                }

                Rectangle {
                    id: island

                    anchors.top: parent.top
                    anchors.topMargin: Data.Settings.islandMargin
                    anchors.horizontalCenter: parent.horizontalCenter

                    width: islandWindow.targetWidth
                    height: islandWindow.targetHeight
                    radius: islandWindow.surfaceOpen
                        ? Data.Settings.popupRadius
                        : Data.Settings.islandDockRadius
                    clip: true
                    border.width: 1
                    border.color: Data.Settings.edge
                    color: islandWindow.surfaceOpen ? Data.Settings.surfaceOpen : Data.Settings.surface

                    Behavior on width {
                        NumberAnimation {
                            duration: Data.Settings.animMorph
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on height {
                        NumberAnimation {
                            duration: Data.Settings.animMorph
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on radius {
                        NumberAnimation {
                            duration: Data.Settings.animMorph
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on color {
                        ColorAnimation { duration: Data.Settings.animShort }
                    }

                    HoverHandler {
                        id: dockHover
                        enabled: !islandWindow.surfaceOpen
                    }

                    Item {
                        anchors.fill: parent
                        enabled: !islandWindow.surfaceOpen
                        opacity: enabled ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation { duration: Data.Settings.animFast }
                        }

                        Row {
                            id: dockRow

                            anchors.centerIn: parent
                            spacing: 12

                            IslandComponents.WorkspaceStrip {
                                anchors.verticalCenter: parent.verticalCenter
                                screen: islandWindow.screen
                            }

                            DockDivider {}

                            Item {
                                anchors.verticalCenter: parent.verticalCenter
                                width: clockColumn.implicitWidth
                                height: clockColumn.implicitHeight

                                Column {
                                    id: clockColumn

                                    anchors.centerIn: parent
                                    spacing: -1

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: Data.Time.time
                                        color: Data.Settings.fgColor
                                        font.family: "monospace"
                                        font.pixelSize: Data.Settings.fontBase
                                        font.weight: Font.Medium
                                    }
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: Data.Time.barDate
                                        color: Data.Settings.fgDim
                                        font.family: "monospace"
                                        font.pixelSize: Data.Settings.fontXs
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -5
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Data.Runtime.togglePage("calendar")
                                }
                            }

                            IslandComponents.VoiceDrop {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: Services.Ai.voice !== "off"
                                width: 24
                                height: 24

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: mouse => {
                                        if (mouse.button === Qt.RightButton)
                                            Services.Ai.stopVoice()
                                        else
                                            Data.Runtime.activePage = "voice"
                                    }
                                }
                            }

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !islandWindow.dockExpanded
                                spacing: 4

                                IslandComponents.PillIcon {
                                    visible: Services.Pipewire.muted
                                    glyph: "volume_off"
                                    selected: true
                                    accent: Data.Settings.warningColor
                                    onTriggered: Data.Runtime.togglePage("mixer")
                                }

                                IslandComponents.PillIcon {
                                    visible: !Services.Networking.connected
                                    glyph: "wifi_off"
                                    selected: true
                                    accent: Data.Settings.warningColor
                                    onTriggered: Data.Runtime.togglePage("network")
                                }

                                IslandComponents.PillIcon {
                                    visible: Services.UPower.hasBattery && !Services.UPower.charging && Services.UPower.percentage < 20
                                    glyph: "battery"
                                    text: Math.round(Services.UPower.percentage) + "%"
                                    selected: true
                                    accent: Data.Settings.warningColor
                                    onTriggered: Data.Runtime.togglePage("system")
                                }

                                IslandComponents.PillIcon {
                                    visible: Mpris.players.values.some(player => player.isPlaying)
                                    glyph: "music"
                                    selected: true
                                    onTriggered: Data.Runtime.togglePage("media")
                                }
                            }

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: islandWindow.dockExpanded
                                spacing: 12

                                DockDivider {}

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    IslandComponents.PillIcon {
                                        glyph: "search"
                                        onTriggered: Data.Runtime.togglePage("launcher")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "clipboard"
                                        onTriggered: Data.Runtime.togglePage("clipboard")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "ai"
                                        selected: Services.Ai.busy || Services.Ai.voice !== "off"
                                        onTriggered: Data.Runtime.togglePage("ai")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "image"
                                        onTriggered: Quickshell.execDetached([
                                            "xdg-open",
                                            Quickshell.env("HOME") + "/Pictures"
                                        ])
                                    }
                                }

                                DockDivider {}

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 8

                                    IslandComponents.PillIcon {
                                        glyph: Services.Weather.glyph
                                        text: Services.Weather.temperature
                                        onTriggered: Data.Runtime.togglePage("calendar")
                                    }

                                    Bar.SysTray {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: itemCount > 0
                                    }
                                }

                                DockDivider {}

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    IslandComponents.PillIcon {
                                        glyph: Services.Networking.ethernetConnected ? "ethernet" : "wifi"
                                        selected: Services.Networking.connected
                                        onTriggered: Data.Runtime.togglePage("network")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "bluetooth"
                                        selected: Services.Bluetooth.connected
                                        onTriggered: Data.Runtime.togglePage("bluetooth")
                                    }

                                    IslandComponents.PillIcon {
                                        visible: Services.UPower.hasBattery
                                        glyph: "battery"
                                        text: Math.round(Services.UPower.percentage) + "%"
                                        selected: Services.UPower.charging
                                        onTriggered: Data.Runtime.togglePage("system")
                                    }

                                    IslandComponents.PillIcon {
                                        visible: Data.Settings.notificationsEnabled
                                        glyph: "bell"
                                        unread: Services.Notifications.count > 0
                                        onTriggered: Data.Runtime.togglePage("notifications")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "mixer"
                                        selected: Services.Pipewire.muted
                                        onTriggered: Data.Runtime.togglePage("mixer")
                                    }
                                }

                                DockDivider {}

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    IslandComponents.PillIcon {
                                        glyph: "monitor"
                                        onTriggered: Data.Runtime.togglePage("system")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "music"
                                        onTriggered: Data.Runtime.togglePage("media")
                                    }

                                    IslandComponents.PillIcon {
                                        glyph: "power"
                                        onTriggered: Data.Runtime.togglePage("power")
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        id: surfacePanel

                        anchors.fill: parent
                        enabled: islandWindow.surfaceOpen
                        opacity: enabled ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation { duration: Data.Settings.animShort }
                        }

                        RowLayout {
                            id: surfaceHeader

                            visible: !islandWindow.searchSurface
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.topMargin: 10
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            height: visible ? 28 : 0
                            spacing: 7

                            IslandComponents.GlyphIcon {
                                Layout.preferredWidth: Data.Settings.iconMd
                                Layout.preferredHeight: Data.Settings.iconMd
                                name: islandWindow.page.glyph
                                color: Data.Settings.warmAccent
                            }

                            Text {
                                text: islandWindow.page.title.toUpperCase()
                                color: Data.Settings.fgDim
                                font.family: "monospace"
                                font.pixelSize: Data.Settings.fontXs
                                font.weight: Font.DemiBold
                                font.letterSpacing: 1.4
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                visible: Data.Runtime.activePage === "system"
                                text: "UP " + Services.SystemInfo.uptime.toUpperCase()
                                color: Data.Settings.fgDim
                                font.family: "monospace"
                                font.pixelSize: Data.Settings.fontXs
                            }

                            Rectangle {
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 22
                                radius: 5
                                color: closeMouse.containsMouse
                                    ? Data.Settings.hoverBg
                                    : "transparent"

                                IslandComponents.GlyphIcon {
                                    anchors.centerIn: parent
                                    width: Data.Settings.iconSm
                                    height: Data.Settings.iconSm
                                    name: "close"
                                    color: Data.Settings.fgDim
                                }

                                MouseArea {
                                    id: closeMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Data.Runtime.closeAll()
                                }
                            }
                        }

                        Rectangle {
                            visible: !islandWindow.searchSurface
                            anchors.top: surfaceHeader.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.topMargin: 5
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            height: 1
                            color: Data.Settings.hairline
                        }

                        Loader {
                            anchors.fill: parent
                            anchors.topMargin: islandWindow.searchSurface ? 11 : 50
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            anchors.bottomMargin: 12
                            active: islandWindow.surfaceOpen
                            sourceComponent: islandWindow.page.component
                        }
                    }
                }

                Item {
                    id: notificationBadge

                    readonly property int count: Data.Settings.notificationsEnabled
                        ? Services.Notifications.count
                        : 0
                    readonly property bool alert: count > 0
                    readonly property bool muted: Services.Notifications.dnd
                    readonly property bool critical: Services.Notifications.hasCritical && !muted
                    readonly property string label: count > 9 ? "9+" : String(count)
                    readonly property string glyph: muted
                        ? "notifications_off"
                        : critical ? "priority_high" : ""
                    readonly property bool glyphMode: glyph.length > 0

                    anchors.left: island.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: island.verticalCenter

                    implicitWidth: glyphMode
                        ? 18
                        : Math.max(18, badgeLabel.implicitWidth + 12)
                    implicitHeight: 18

                    visible: opacity > 0
                    opacity: (alert && !islandWindow.surfaceOpen) ? 1 : 0
                    scale: (alert && !islandWindow.surfaceOpen) ? 1 : 0.6

                    Behavior on opacity {
                        NumberAnimation { duration: Data.Settings.animShort }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Data.Settings.animGlide
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.6
                        }
                    }
                    Behavior on implicitWidth {
                        NumberAnimation { duration: Data.Settings.animShort }
                    }

                    Rectangle {
                        id: badgeSurface

                        readonly property color content: notificationBadge.critical
                            ? Data.Settings.bgColor
                            : notificationBadge.muted
                                ? Data.Settings.fgDim
                                : Data.Settings.fgColor

                        anchors.fill: parent
                        radius: height / 2
                        color: notificationBadge.critical
                            ? Data.Settings.fgColor
                            : Data.Settings.bgLighter

                        Behavior on color {
                            ColorAnimation { duration: Data.Settings.animShort }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: "transparent"
                            border.width: 1
                            border.color: badgeMouse.containsMouse
                                ? Data.Settings.borderHover
                                : Data.Settings.borderSubtle
                        }

                        Text {
                            id: badgeLabel

                            visible: !notificationBadge.glyphMode
                            anchors.centerIn: parent
                            text: notificationBadge.label
                            color: badgeSurface.content
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontXs
                            font.weight: Font.DemiBold
                        }

                        IslandComponents.GlyphIcon {
                            visible: notificationBadge.glyphMode
                            anchors.centerIn: parent
                            width: Data.Settings.iconSm - 4
                            height: Data.Settings.iconSm - 4
                            name: notificationBadge.glyph
                            color: badgeSurface.content
                        }
                        SequentialAnimation on opacity {
                            running: notificationBadge.critical
                                && notificationBadge.alert
                                && !islandWindow.surfaceOpen
                            loops: Animation.Infinite
                            alwaysRunToEnd: true

                            NumberAnimation {
                                from: 1
                                to: 0.45
                                duration: 620
                                easing.type: Easing.InOutQuad
                            }
                            NumberAnimation {
                                from: 0.45
                                to: 1
                                duration: 620
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }

                    MouseArea {
                        id: badgeMouse

                        anchors.fill: parent
                        anchors.margins: -5
                        enabled: Data.Settings.notificationsEnabled
                            && notificationBadge.alert
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Data.Runtime.togglePage("notifications")
                    }
                }
            }

            Component { id: launcherPage; IslandComponents.LauncherPage {} }
            Component { id: clipboardPage; IslandComponents.ClipboardPage {} }
            Component { id: bluetoothPage; IslandComponents.BluetoothPage {} }
            Component { id: mixerPage; IslandComponents.MixerPage {} }
            Component { id: calendarPage; IslandComponents.CalendarPage {} }
            Component { id: mediaPage; IslandComponents.MediaPage {} }
            Component { id: connectivityPage; IslandComponents.ConnectivityPage {} }
            Component { id: notificationsPage; IslandComponents.NotificationsPage {} }
            Component { id: powerPage; IslandComponents.PowerPage {} }
            Component { id: systemPage; IslandComponents.SystemPage {} }
            Component { id: aiPage; IslandComponents.AiPage {} }
            Component { id: voicePage; IslandComponents.VoicePage {} }

            component DockDivider: Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 20
                color: Data.Settings.edge
            }
        }
    }
}
