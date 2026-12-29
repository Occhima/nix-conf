import QtQuick

import "root:/data" as Data
import "root:/services" as Services

Item {
    Component.onCompleted: outputFader.forceActiveFocus()

    Row {
        anchors.top: parent.top
        anchors.topMargin: 5
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 28

        VerticalFader {
            label: "Display"
            glyph: "☀"
            value: Services.Mixer.brightness
            visible: Services.Mixer.brightnessReady
            accent: Data.Settings.warmAccent
            onValueEdited: value => Services.Mixer.setBrightness(value)
        }

        VerticalFader {
            label: "Keyboard"
            glyph: "⌨"
            value: Services.Mixer.keyboardBrightness
            visible: Services.Mixer.keyboardBrightnessReady
            accent: Data.Settings.warmAccent
            onValueEdited: value => Services.Mixer.setKeyboardBrightness(value)
        }

        VerticalFader {
            id: outputFader
            label: Services.Mixer.outputMuted ? "Muted" : "Output"
            glyph: Services.Mixer.outputMuted ? "×" : "♪"
            value: Services.Mixer.outputVolume
            enabled: Services.Mixer.sinkReady
            glyphClickable: true
            accent: Services.Mixer.outputMuted
                ? Data.Settings.fgDim
                : Data.Settings.warmAccent
            onValueEdited: value => Services.Mixer.setOutputVolume(value)
            onGlyphTriggered: Services.Mixer.toggleOutputMute()
        }

        VerticalFader {
            label: Services.Mixer.inputMuted ? "Muted" : "Mic"
            glyph: Services.Mixer.inputMuted ? "×" : "●"
            value: Services.Mixer.inputVolume
            enabled: Services.Mixer.sourceReady
            glyphClickable: true
            accent: Services.Mixer.inputMuted
                ? Data.Settings.fgDim
                : Data.Settings.warmAccent
            onValueEdited: value => Services.Mixer.setInputVolume(value)
            onGlyphTriggered: Services.Mixer.toggleInputMute()
        }
    }
}
