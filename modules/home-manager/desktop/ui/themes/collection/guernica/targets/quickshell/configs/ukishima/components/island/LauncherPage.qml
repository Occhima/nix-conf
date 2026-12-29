import QtQuick
import QtQuick.Layouts
import Quickshell

import "root:/data" as Data
import "root:/services" as Services

Item {
    id: root

    readonly property var visibleApplications: [...DesktopEntries.applications.values]
        .filter(entry => entry && !entry.noDisplay)

    function matchRank(entry, needle): int {
        if (!needle.length)
            return 0
        const name = entry.name.toLowerCase()
        if (name.startsWith(needle))
            return 0
        if (name.split(/[\s\-_.]+/).some(word => word.startsWith(needle)))
            return 1
        if (name.includes(needle))
            return 2
        const details = [
            entry.genericName,
            entry.comment,
            ...(entry.keywords ?? []),
            ...(entry.categories ?? [])
        ].join(" ").toLowerCase()
        return details.includes(needle) ? 3 : -1
    }

    function filteredApplications(): var {
        const needle = search.text.trim().toLowerCase()
        const used = Services.Launches.lastUsed

        return visibleApplications
            .map(entry => ({ entry, rank: matchRank(entry, needle) }))
            .filter(match => match.rank >= 0)
            .sort((left, right) => left.rank - right.rank
                || (used[right.entry.id] ?? 0) - (used[left.entry.id] ?? 0)
                || left.entry.name.localeCompare(right.entry.name))
            .map(match => match.entry)
    }

    function moveSelection(delta): void {
        if (appList.count === 0)
            return
        appList.currentIndex = (appList.currentIndex + delta + appList.count) % appList.count
        appList.positionViewAtIndex(appList.currentIndex, ListView.Contain)
    }

    function launchSelected(): void {
        const entries = filteredApplications()
        const entry = entries[appList.currentIndex]
        if (!entry)
            return
        Data.Runtime.closeAll()
        Services.Launches.record(entry.id)
        entry.execute()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        SearchHeader {
            id: search
            Layout.fillWidth: true
            placeholder: "Search apps"
            icon: "search"
            resultCount: appList.count
            totalCount: root.visibleApplications.length
            onTextChanged: Qt.callLater(() => appList.currentIndex = 0)
            onMoveRequested: delta => root.moveSelection(delta)
            onAccepted: root.launchSelected()
        }

        ListView {
            id: appList

            Layout.fillWidth: true
            Layout.fillHeight: true
            model: ScriptModel { values: root.filteredApplications() }
            currentIndex: count > 0 ? 0 : -1
            spacing: 3
            clip: true

            delegate: Rectangle {
                id: appRow

                required property int index
                required property var modelData

                width: ListView.view.width

                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.name
                Accessible.selected: ListView.isCurrentItem

                height: 48
                radius: 7
                color: ListView.isCurrentItem
                    ? Qt.alpha(Data.Settings.warmAccent, 0.12)
                    : rowMouse.containsMouse
                        ? Data.Settings.hoverBg
                        : "transparent"
                border.width: ListView.isCurrentItem ? 1 : 0
                border.color: Qt.alpha(Data.Settings.warmAccent, 0.32)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    spacing: 9

                    Image {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        sourceSize: Qt.size(width, height)
                        source: Quickshell.iconPath(
                            appRow.modelData.icon?.length
                                ? appRow.modelData.icon
                                : "application-x-executable-symbolic"
                        )
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            text: appRow.modelData.name
                            color: Data.Settings.fgColor
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontSm
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: appRow.modelData.genericName
                                || appRow.modelData.comment
                                || (appRow.modelData.categories ?? [])[0]
                                || "Application"
                            color: Data.Settings.fgDim
                            font.family: "monospace"
                            font.pixelSize: Data.Settings.fontXs
                            elide: Text.ElideRight
                        }
                    }

                    Text {
                        visible: appRow.ListView.isCurrentItem
                        text: "↵"
                        color: Data.Settings.warmAccent
                        font.family: "monospace"
                        font.pixelSize: Data.Settings.fontSm
                    }
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: mouse => Data.Runtime.selectOnMove(rowMouse, mouse, appList, appRow.index)
                    onClicked: {
                        appList.currentIndex = appRow.index
                        root.launchSelected()
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: appList.count === 0
                text: "No matching applications"
                color: Data.Settings.fgDim
                font.family: "monospace"
                font.pixelSize: Data.Settings.fontSm
            }
        }
    }
}
