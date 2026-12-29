pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var lastUsed: ({})

    function record(id): void {
        lastUsed = Object.assign({}, lastUsed, { [id]: Date.now() })
        file.setText(JSON.stringify(lastUsed))
    }

    FileView {
        id: file
        path: Quickshell.statePath("launches.json")
        printErrors: false
        onLoaded: {
            try {
                root.lastUsed = JSON.parse(text())
            } catch (error) {
                console.warn("Unable to parse launcher history:", error)
            }
        }
    }
}
