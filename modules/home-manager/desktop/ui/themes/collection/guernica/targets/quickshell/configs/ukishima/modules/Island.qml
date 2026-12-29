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
    id: shell

    readonly property var toast: Services.Notifications.toasts[0] ?? null
    property string toastScreen: ""
    property bool toastHovered: false

    function dismissToasts(): void {
        for (const item of [...Services.Notifications.toasts])
            Services.Notifications.expireToast(item)
    }

    onToastChanged: {
        if (!toast)
            return
        Data.Runtime.withFocusedScreen(name => toastScreen = name)
        if (toastTimer.running)
            toastTimer.restart()
    }

    Timer {
        id: toastTimer
        interval: Services.Notifications.timeoutFor(shell.toast)
        running: shell.toast !== null && !shell.toastHovered && !Data.Runtime.surfaceOpen
        onTriggered: shell.dismissToasts()
    }

    Connections {
        target: Data.Runtime

        function onActivePageChanged(): void {
            if (Data.Runtime.activePage === "notifications")
                shell.dismissToasts()
        }
    }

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
                && Data.Runtime.targetScreen === modelData.name
            readonly property bool searchSurface: ["launcher", "clipboard", "voice", "ai"]
                .includes(Data.Runtime.lastPage)
            property bool hoverExpanded: false
            readonly property bool announcing: shell.toast !== null
                && shell.toastScreen === modelData.name
                && !surfaceOpen
                && !hoverExpanded
            readonly property bool toastHovered: announcing && dockHover.hovered
            readonly property Item hintItem: Data.Runtime.hintItem?.QsWindow.window === islandWindow
                ? Data.Runtime.hintItem
                : null

            function toggle(page): void {
                Data.Runtime.togglePage(page, modelData.name)
            }

            onToastHoveredChanged: shell.toastHovered = toastHovered

            Timer {
                interval: 120
                running: dockHover.hovered
                    && !islandWindow.hoverExpanded
                    && !islandWindow.announcing
                    && !islandWindow.surfaceOpen
                onTriggered: islandWindow.hoverExpanded = true
            }

            Timer {
                interval: 250
                running: islandWindow.hoverExpanded && !dockHover.hovered
                onTriggered: islandWindow.hoverExpanded = false
            }

            readonly property real availableWidth: Math.max(
                320,
                (screen?.width ?? 1920) - Data.Settings.spacingXxl * 2
            )

            readonly property var pages: ({
                launcher: { size: [430, 374], component: launcherPage, title: "", glyph: "search" },
                clipboard: { size: [430, 350], component: clipboardPage, title: "", glyph: "clipboard" },
                bluetooth: { size: [420, 340], component: bluetoothPage, title: "Bluetooth", glyph: "bluetooth" },
                mixer: { size: [Math.max(260, Services.Mixer.faderCount * 100 + 40), 230], component: mixerPage, title: "Mixer", glyph: "mixer" },
                calendar: { size: [500, 280], component: calendarPage, title: "Weather / Calendar", glyph: Services.Weather.glyph },
                media: { size: [430, 176], component: mediaPage, title: "Media", glyph: "music" },
                network: { size: [430, 174], component: connectivityPage, title: "Network",
                    glyph: Services.Networking.ethernetConnected ? "ethernet" : "wifi" },
                notifications: { size: [430, 400], component: notificationsPage, title: "Notifications", glyph: "bell" },
                power: { size: [380, 150], component: powerPage, title: "Power", glyph: "power" },
                system: { size: [430, 248], component: systemPage, title: "System", glyph: "monitor" },
                ai: { size: [430, Services.Ai.messages.length > 0 ? Math.round((screen?.height ?? 1200) * 0.5) : 92], component: aiPage, title: "", glyph: "ai" },
                voice: { size: [420, 120], component: voicePage, title: "", glyph: "mic" }
            })
            readonly property var page: pages[Data.Runtime.lastPage] ?? pages.system

            readonly property real restWidth: core.implicitWidth + Data.Settings.islandDockPadding * 2
            readonly property real targetWidth: Math.min(
                availableWidth,
                surfaceOpen
                    ? page.size[0]
                    : announcing
                        ? 420
                        : hoverExpanded
                            ? restWidth + leftGroup.implicitWidth + rightGroup.implicitWidth + 24
                            : restWidth
            )
            readonly property real targetHeight: {
                if (surfaceOpen) {
                    const wanted = pageLoader.item?.wantedHeight
                    return wanted === undefined
                        ? page.size[1]
                        : Math.min(page.size[1], wanted + pageLoader.anchors.topMargin + pageLoader.anchors.bottomMargin)
                }
                return announcing
                    ? Math.max(Data.Settings.islandDockHeight, toastView.implicitHeight + 24)
                    : Data.Settings.islandDockHeight
            }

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
                width: island.width + 8 + notificationBadge.width + 14
                height: island.height
            }

            Region {
                id: fullRegion
                width: islandWindow.width
                height: islandWindow.height
            }

            onSurfaceOpenChanged: {
                if (surfaceOpen) {
                    hoverExpanded = false
                    focusScope.forceActiveFocus()
                }
            }

            FocusScope {
                id: focusScope

                anchors.fill: parent
                focus: islandWindow.surfaceOpen

                function step(forward): void {
                    const next = Window.activeFocusItem?.nextItemInFocusChain(forward)
                    if (next?.activeFocusOnTab)
                        next.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason)
                }

                Keys.onEscapePressed: Data.Runtime.closeAll()
                Keys.onPressed: event => {
                    if (islandWindow.searchSurface)
                        return
                    if ([Qt.Key_Right, Qt.Key_Down].includes(event.key))
                        step(true)
                    else if ([Qt.Key_Left, Qt.Key_Up].includes(event.key))
                        step(false)
                    else
                        return
                    event.accepted = true
                }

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
                    anchors.horizontalCenterOffset: islandWindow.hoverExpanded
                        ? (rightGroup.implicitWidth - leftGroup.implicitWidth) / 2
                        : 0

                    width: islandWindow.targetWidth
                    height: islandWindow.targetHeight
                    radius: islandWindow.surfaceOpen || islandWindow.announcing
                        ? Data.Settings.popupRadius
                        : Data.Settings.islandDockRadius
                    clip: true
                    border.width: 1
                    border.color: Data.Settings.edge
                    color: islandWindow.surfaceOpen || islandWindow.announcing ? Data.Settings.surfaceOpen : Data.Settings.surface

                    Behavior on anchors.horizontalCenterOffset {
                        NumberAnimation {
                            duration: Data.Settings.animMorph
                            easing.type: Easing.OutCubic
                        }
                    }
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

                    MouseArea {
                        anchors.fill: parent
                        enabled: islandWindow.announcing
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            const notification = shell.toast
                            const hasDefault = [...(notification?.actions ?? [])]
                                .some(action => action.identifier === "default")
                            if (mouse.button === Qt.RightButton)
                                shell.dismissToasts()
                            else if (hasDefault)
                                Services.Notifications.invokeDefault(notification)
                            else
                                islandWindow.toggle("notifications")
                        }
                    }

                    IslandComponents.ToastView {
                        id: toastView

                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 12
                        width: 420 - 32
                        notification: shell.toast
                        extra: Services.Notifications.toasts.length - 1
                        enabled: islandWindow.announcing
                        opacity: enabled ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation { duration: Data.Settings.animShort }
                        }
                    }

                    Item {
                        id: dock

                        x: -island.x
                        width: islandWindow.width
                        height: Data.Settings.islandDockHeight
                        enabled: !islandWindow.surfaceOpen && !islandWindow.announcing
                        opacity: enabled ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation { duration: Data.Settings.animFast }
                        }

                        Row {
                            id: core

                            x: Math.round((parent.width - width) / 2)
                            anchors.verticalCenter: parent.verticalCenter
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
                                    onClicked: islandWindow.toggle("calendar")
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
                                            Data.Runtime.openPage("voice", islandWindow.modelData.name)
                                    }
                                }
                            }

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                IslandComponents.PillIcon {
                                    visible: Services.Pipewire.muted
                                    glyph: "volume_off"
                                    label: "Output muted"
                                    selected: true
                                    accent: Data.Settings.warningColor
                                    onTriggered: islandWindow.toggle("mixer")
                                }

                                IslandComponents.PillIcon {
                                    visible: !Services.Networking.connected
                                    glyph: "wifi_off"
                                    label: "Offline"
                                    selected: true
                                    accent: Data.Settings.warningColor
                                    onTriggered: islandWindow.toggle("network")
                                }

                                IslandComponents.PillIcon {
                                    label: "Battery low"
                                    visible: Services.UPower.hasBattery && !Services.UPower.charging && Services.UPower.percentage < 20
                                    glyph: "battery"
                                    text: Math.round(Services.UPower.percentage) + "%"
                                    selected: true
                                    accent: Data.Settings.warningColor
                                    onTriggered: islandWindow.toggle("system")
                                }

                                IslandComponents.PillIcon {
                                    label: "Now playing"
                                    visible: Mpris.players.values.some(player => player.isPlaying)
                                    glyph: "music"
                                    selected: true
                                    onTriggered: islandWindow.toggle("media")
                                }
                            }
                        }

                        Row {
                            id: leftGroup

                            anchors.right: core.left
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 12
                            enabled: islandWindow.hoverExpanded
                            opacity: enabled ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation { duration: Data.Settings.animShort }
                            }

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                IslandComponents.PillIcon {
                                    label: "System"
                                    glyph: "monitor"
                                    onTriggered: islandWindow.toggle("system")
                                }

                                IslandComponents.PillIcon {
                                    label: "Media"
                                    glyph: "music"
                                    onTriggered: islandWindow.toggle("media")
                                }
                            }

                            DockDivider {}

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                IslandComponents.PillIcon {
                                    label: "Search apps"
                                    glyph: "search"
                                    onTriggered: islandWindow.toggle("launcher")
                                }

                                IslandComponents.PillIcon {
                                    label: "Clipboard"
                                    glyph: "clipboard"
                                    onTriggered: islandWindow.toggle("clipboard")
                                }

                                IslandComponents.PillIcon {
                                    label: "Ask AI"
                                    glyph: "ai"
                                    selected: Services.Ai.busy || Services.Ai.voice !== "off"
                                    onTriggered: islandWindow.toggle("ai")
                                }

                                IslandComponents.PillIcon {
                                    label: "Pictures folder"
                                    glyph: "image"
                                    onTriggered: Quickshell.execDetached([
                                        "xdg-open",
                                        Quickshell.env("HOME") + "/Pictures"
                                    ])
                                }
                            }

                            DockDivider {}
                        }

                        Row {
                            id: rightGroup

                            anchors.left: core.right
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 12
                            enabled: islandWindow.hoverExpanded
                            opacity: enabled ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation { duration: Data.Settings.animShort }
                            }

                            DockDivider {}

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                IslandComponents.PillIcon {
                                    label: "Weather and calendar"
                                    glyph: Services.Weather.glyph
                                    text: Services.Weather.temperature
                                    onTriggered: islandWindow.toggle("calendar")
                                }

                                Bar.SysTray {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: itemCount > 0
                                    onHoveredItemChanged: Data.Runtime.hintItem = hoveredItem
                                }
                            }

                            DockDivider {}

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                IslandComponents.PillIcon {
                                    label: "Network"
                                    glyph: Services.Networking.ethernetConnected ? "ethernet" : "wifi"
                                    selected: Services.Networking.connected
                                    onTriggered: islandWindow.toggle("network")
                                }

                                IslandComponents.PillIcon {
                                    label: "Bluetooth"
                                    glyph: "bluetooth"
                                    selected: Services.Bluetooth.connected
                                    onTriggered: islandWindow.toggle("bluetooth")
                                }

                                IslandComponents.PillIcon {
                                    label: "Battery"
                                    visible: Services.UPower.hasBattery
                                    glyph: "battery"
                                    text: Math.round(Services.UPower.percentage) + "%"
                                    selected: Services.UPower.charging
                                    onTriggered: islandWindow.toggle("system")
                                }

                                IslandComponents.PillIcon {
                                    label: "Notifications"
                                    visible: Data.Settings.notificationsEnabled
                                    glyph: "bell"
                                    unread: Services.Notifications.count > 0
                                    onTriggered: islandWindow.toggle("notifications")
                                }

                                IslandComponents.PillIcon {
                                    label: "Mixer"
                                    glyph: "mixer"
                                    selected: Services.Pipewire.muted
                                    onTriggered: islandWindow.toggle("mixer")
                                }
                            }

                            DockDivider {}

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                IslandComponents.PillIcon {
                                    label: "Power"
                                    glyph: "power"
                                    onTriggered: islandWindow.toggle("power")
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
                                visible: Data.Runtime.lastPage === "system"
                                text: "UP " + Services.SystemInfo.uptime.toUpperCase()
                                color: Data.Settings.fgDim
                                font.family: "monospace"
                                font.pixelSize: Data.Settings.fontXs
                            }

                            Rectangle {
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                radius: 5

                                Accessible.role: Accessible.Button
                                Accessible.name: "Close"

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
                            id: pageLoader

                            anchors.fill: parent
                            anchors.topMargin: islandWindow.searchSurface ? 11 : 50
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            anchors.bottomMargin: 12
                            active: islandWindow.surfaceOpen
                            sourceComponent: islandWindow.page.component
                            onLoaded: {
                                if (["system", "voice"].includes(Data.Runtime.lastPage))
                                    focusScope.forceActiveFocus()
                            }
                        }
                    }
                }

                Rectangle {
                    id: hint

                    visible: islandWindow.hintItem !== null
                    x: islandWindow.hintItem
                        ? Math.round(islandWindow.hintItem.mapToItem(focusScope, islandWindow.hintItem.width / 2, 0).x - width / 2)
                        : 0
                    y: Data.Settings.islandMargin + Data.Settings.islandDockHeight + 6
                    width: hintText.implicitWidth + 16
                    height: 24
                    radius: 7
                    color: Data.Settings.bgColor
                    border.width: 1
                    border.color: Data.Settings.borderNormal

                    Text {
                        id: hintText
                        anchors.centerIn: parent
                        text: islandWindow.hintItem?.label ?? ""
                        textFormat: Text.PlainText
                        color: Data.Settings.fgColor
                        font.family: "monospace"
                        font.pixelSize: Data.Settings.fontXs
                    }
                }

                Item {
                    id: notificationBadge

                    Accessible.role: Accessible.Button
                    Accessible.name: count + " notifications"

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
                                && !Data.Settings.reducedMotion
                            loops: 3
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
                        onClicked: islandWindow.toggle("notifications")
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
