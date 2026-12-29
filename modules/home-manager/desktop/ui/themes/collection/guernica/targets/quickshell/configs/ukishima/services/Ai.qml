pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string agent: "quick"
    readonly property var model: ({ providerID: "anthropic", id: "claude-haiku-5-5" })
    property var messages: []
    property bool busy: false
    property string sessionId: ""
    property bool sessionReady: false
    property string url: ""
    property string password: ""
    readonly property bool available: url.length > 0
    readonly property string auth: "Basic " + Qt.btoa("opencode:" + password)
    property string voice: "off"
    property bool voiceWorking: false
    property real voiceLevel: 0
    property var voiceLine: null

    function startVoice(): void {
        if (voiceProcess.running && voice === "off") {
            voice = "connecting"
            voiceProcess.write("start\n")
        }
    }

    function stopVoice(): void {
        if (voice !== "off")
            voiceProcess.write("stop\n")
    }

    function toggleMute(): void {
        if (voice !== "off")
            voiceProcess.write(voice === "muted" ? "unmute\n" : "mute\n")
    }

    function voiceEvent(event: var): void {
        if (event.type === "level")
            voiceLevel = event.value
        else if (event.type === "state") {
            voice = event.value
            if (voice === "off") {
                voiceLevel = 0
                voiceWorking = false
            }
        }
        else if (event.type === "work")
            voiceWorking = event.active
        else if (event.type === "error")
            voiceLine = { role: "error", text: event.text }
        else {
            const open = voiceLine?.role === event.role && voiceLine.open
            voiceLine = {
                role: event.role,
                open: event.type === "delta",
                text: event.type === "done" ? event.text : (open ? voiceLine.text : "") + event.text
            }
        }
    }

    function request(method: string, path: string, body: var, done: var): void {
        const xhr = new XMLHttpRequest()
        xhr.open(method, url + path)
        xhr.setRequestHeader("Authorization", auth)
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 0) Quickshell.execDetached(["opencode", "serve", "--service"])
            done?.(xhr.status, xhr.responseText)
        }
        xhr.send(body === null ? null : JSON.stringify(body))
    }

    function load(): void {
        if (!url || !sessionId) return
        request("GET", `/api/session/${sessionId}/message?limit=200&order=asc`, null, (status, text) => {
            if (status !== 200) return
            root.messages = JSON.parse(text).data
                .filter(message => message.type === "user" || message.type === "assistant")
                .map(message => ({
                    role: message.type,
                    text: message.type === "user"
                        ? message.text
                        : message.content.filter(part => part.type === "text").map(part => part.text).join("")
                }))
        })
    }

    function prompt(text: string): void {
        request("POST", `/api/session/${sessionId}/prompt`, { text, files: [], delivery: "steer" }, status => {
            if (!root.succeeded(status)) return root.fail(root.failureText(status))
            root.request("POST", `/api/experimental/session/${root.sessionId}/wait`, null, () => {
                root.busy = false
                events.running = false
                root.load()
            })
        })
    }

    function send(text: string): bool {
        if (busy || text.trim().length === 0) return false
        if (!available) {
            Quickshell.execDetached(["opencode", "serve", "--service"])
            serviceFile.reload()
            return false
        }
        busy = true
        messages = messages.concat([{ role: "user", text }, { role: "assistant", text: "" }])
        events.running = true
        if (sessionReady) {
            prompt(text)
            return true
        }
        request("POST", "/api/session", { id: sessionId, location: { directory: Quickshell.env("HOME") } }, () => {
            request("POST", `/api/session/${sessionId}/agent`, { agent: root.agent }, () => {
                root.request("POST", `/api/session/${root.sessionId}/model`, { model: root.model }, status => {
                    root.sessionReady = root.succeeded(status)
                    if (root.sessionReady) root.prompt(text)
                    else root.fail(root.failureText(status))
                })
            })
        })
        return true
    }

    function succeeded(status: int): bool {
        return status >= 200 && status < 300
    }

    function failureText(status: int): string {
        return status === 0
            ? "opencode is not responding. It is restarting; send the message again."
            : `opencode returned HTTP ${status}`
    }

    function fail(reason: string): void {
        busy = false
        events.running = false
        messages = messages.slice(0, -1).concat([{ role: "error", text: reason }])
    }

    function newChat(): void {
        if (busy) return
        sessionId = "ses_guernica_ai_" + Date.now()
        sessionReady = false
        messages = []
        sessionFile.setText(sessionId)
    }

    function handle(event: var): void {
        if (!busy || event.data?.sessionID !== sessionId) return
        const last = messages.length - 1
        if (event.type === "session.text.delta")
            messages = messages.slice(0, last).concat([{ role: "assistant", text: messages[last].text + event.data.delta }])
    }

    FileView {
        id: serviceFile
        path: Quickshell.env("HOME") + "/.local/state/opencode/service.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const service = JSON.parse(text())
            root.url = service.url
            root.password = service.password
            root.load()
        }
        onLoadFailed: Quickshell.execDetached(["opencode", "serve", "--service"])
    }

    FileView {
        id: sessionFile
        path: Quickshell.statePath("ai-session")
        onLoaded: {
            root.sessionId = text().trim()
            root.load()
        }
        onLoadFailed: root.newChat()
    }

    Process {
        id: voiceProcess
        command: ["qs-ai-voice"]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => root.voiceEvent(JSON.parse(line))
        }
        onExited: {
            root.voiceEvent({ type: "state", value: "off" })
            voiceRestart.start()
        }
    }

    Timer {
        id: voiceRestart
        interval: 10000
        onTriggered: voiceProcess.running = true
    }

    Process {
        id: events
        command: ["curl", "-sN", "-H", "Authorization: " + root.auth, root.url + "/api/event"]
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("data: ")) root.handle(JSON.parse(line.slice(6)))
            }
        }
    }
}
