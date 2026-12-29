pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import "root:/services" as Services

Singleton {
    id: root

    property string activePage: ""
    property string lastPage: "system"
    property string targetScreen: ""
    property Item hintItem: null
    property var pointer: null
    property var screenCallbacks: []
    readonly property bool surfaceOpen: activePage.length > 0
    // Networking.qml uses this to decide when detailed link data should be
    // refreshed. Keep the service contract local to this config variation.
    readonly property bool networkPopupVisible: activePage === "network"

    function openPage(page, screenName): void {
        if (screenName)
            targetScreen = screenName
        hintItem = null
        pointer = null
        lastPage = page
        activePage = page
    }

    function togglePage(page, screenName): void {
        if (activePage === page)
            closeAll()
        else
            openPage(page, screenName)
    }

    function closeAll(): void {
        activePage = ""
    }

    function withFocusedScreen(done): void {
        if (Quickshell.env("NIRI_SOCKET")) {
            screenCallbacks = [...screenCallbacks, done]
            niriFocus.running = true
            return
        }
        done(Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? "")
    }

    function selectOnMove(item, mouse, view, index): void {
        const point = item.mapToItem(null, mouse.x, mouse.y)
        if (pointer && (pointer.x !== point.x || pointer.y !== point.y))
            view.currentIndex = index
        pointer = point
    }

    Process {
        id: niriFocus
        command: ["niri", "msg", "--json", "focused-output"]
        stdout: StdioCollector {
            onStreamFinished: {
                let name = Quickshell.screens[0]?.name ?? ""
                try {
                    name = JSON.parse(text)?.name ?? name
                } catch (error) {
                    console.warn("Unable to read the focused niri output:", error)
                }
                const callbacks = root.screenCallbacks
                root.screenCallbacks = []
                callbacks.forEach(done => done(name))
            }
        }
    }

    IpcHandler {
        target: "guernica-island"

        function toggle(page: string): void {
            if (page === "hide") root.closeAll()
            else if (page === "voice-mute") Services.Ai.toggleMute()
            else if (page === "voice-off") Services.Ai.stopVoice()
            else root.withFocusedScreen(name => root.togglePage(page, name))
        }

        function ask(prompt: string): void { Services.Ai.send(prompt) }
    }
}
