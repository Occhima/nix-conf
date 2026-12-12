import QtQuick

import "root:/data" as Data
import "root:/services" as Services

Canvas {
    id: root

    readonly property string mode: Services.Ai.voiceWorking ? "working" : Services.Ai.voice

    property color ink: mode === "muted" || mode === "connecting" ? Data.Settings.fgDim : Data.Settings.fgColor
    property real amp: Services.Ai.voiceLevel
    property real size: mode === "muted" ? 0.6 : mode === "connecting" ? 0.75 : 1
    property real lamp: mode === "working" ? 1 : 0
    property real nod: 0

    Behavior on ink { ColorAnimation { duration: 240; easing.type: Easing.OutCubic } }
    Behavior on amp { NumberAnimation { duration: 100 } }
    Behavior on size { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    Behavior on lamp { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

    NumberAnimation on nod { id: nodding; running: false; from: 1; to: 0; duration: 400 }

    Connections {
        target: Services.Ai

        function onVoiceLineChanged(): void {
            if (Services.Ai.voiceLine?.role === "assistant" && !Services.Ai.voiceLine.open)
                nodding.restart()
        }
    }

    FrameAnimation {
        id: frames
        running: root.visible
        onTriggered: root.requestPaint()
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const t = frames.elapsedTime
        const base = Math.min(width, height) / 2 * 0.62 * size
        const body = base * (1 + 0.05 * Math.sin(t * (mode === "connecting" ? 4 : 1.4))) * (1 - 0.4 * lamp)
        const squash = Math.sin(nod * Math.PI) * 0.16

        ctx.translate(width / 2, height / 2)
        ctx.fillStyle = Qt.tint(ink, Qt.alpha(Data.Settings.warningColor, lamp))

        ctx.beginPath()
        for (let i = 0; i < 64; i++) {
            const a = i / 64 * Math.PI * 2
            const r = body * (1 + 0.03 * Math.sin(2 * a + t * 0.9)
                + amp * 0.24 * (0.6 * Math.sin(3 * a + t * 4.2) + 0.4 * Math.sin(5 * a - t * 5.6)))
            ctx.lineTo(Math.cos(a) * r * (1 + squash), Math.sin(a) * r * (1 - squash))
        }
        ctx.fill()

        for (let k = 0; k < 3; k++) {
            const a = t * 2.2 + k * Math.PI * 2 / 3
            const d = base * 1.4 * lamp
            ctx.beginPath()
            ctx.arc(Math.cos(a) * d, Math.sin(a) * d, base * 0.17 * lamp, 0, Math.PI * 2)
            ctx.fill()
        }
    }
}
