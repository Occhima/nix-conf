import QtQuick

import "root:/data" as Data

Item {
    id: root

    property string name: ""
    property color color: Data.Settings.fgDim

    readonly property var lucide: ({
        "search": 0xe151,
        "sun": 0xe178,
        "cloud": 0xe088,
        "rain": 0xe08e,
        "snow": 0xe090,
        "wifi": 0xe1ae,
        "wifi_off": 0xe1af,
        "ethernet": 0xe620,
        "bluetooth": 0xe05c,
        "battery": 0xe057,
        "bell": 0xe059,
        "notifications_off": 0xe05a,
        "priority_high": 0xe077,
        "mixer": 0xe29a,
        "volume_off": 0xe1ac,
        "monitor": 0xe11d,
        "music": 0xe122,
        "clipboard": 0xe085,
        "image": 0xe0f6,
        "power": 0xe140,
        "lock": 0xe10b,
        "logout": 0xe10e,
        "moon": 0xe11e,
        "restart": 0xe148,
        "ai": 0xe116,
        "mic": 0xe118,
        "mic_off": 0xe119,
        "close": 0xe1b2
    })
    readonly property real iconSize: Math.max(1, Math.min(root.width, root.height))

    Text {
        anchors.centerIn: parent
        text: root.lucide[root.name] ? String.fromCodePoint(root.lucide[root.name]) : ""
        color: root.color
        font.family: "lucide"
        font.pixelSize: Math.round(root.iconSize * 0.9)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
