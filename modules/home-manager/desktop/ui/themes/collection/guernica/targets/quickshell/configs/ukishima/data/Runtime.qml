pragma Singleton

import Quickshell
import Quickshell.Io

import "root:/services" as Services

Singleton {
    id: root

    property string activePage: ""
    readonly property bool surfaceOpen: activePage.length > 0
    // Networking.qml uses this to decide when detailed link data should be
    // refreshed. Keep the service contract local to this config variation.
    readonly property bool networkPopupVisible: activePage === "network"

    function togglePage(page: string): void {
        activePage = activePage === page ? "" : page
    }

    function closeAll(): void {
        activePage = ""
    }

    IpcHandler {
        target: "guernica-island"

        function toggle(page: string): void {
            if (page === "hide") root.closeAll()
            else if (page === "voice-mute") Services.Ai.toggleMute()
            else if (page === "voice-off") Services.Ai.stopVoice()
            else root.togglePage(page)
        }

        function ask(prompt: string): void { Services.Ai.send(prompt) }
    }
}
