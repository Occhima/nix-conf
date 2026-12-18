import asyncio
import fractions
import json
import os
import subprocess
import sys
import time
from array import array

import av
from aiortc import MediaStreamTrack, RTCConfiguration, RTCPeerConnection, RTCSessionDescription

RATE = 48000
SAMPLES = 960
SPEAKING = 0.02
INSTRUCTIONS = """You are the voice assistant of a NixOS Hyprland desktop. The user speaks Brazilian Portuguese; answer in the user's language, short and spoken, without markdown, lists or code.
Use the computer-use-linux tools to see and act on the desktop: read the accessibility tree or a screenshot before you act, prefer semantic actions over raw clicks and key presses, and confirm the result after each step.
Open graphical apps with `hyprctl dispatch exec <command>` so they start with the session environment, never as a child of your own shell.
Say what you are about to do in one sentence before a desktop action. Ask before anything destructive or irreversible: deleting files, sending messages or email, purchases, payments, changing system settings, or typing passwords and secrets.
Never read secrets aloud. If a task is ambiguous, ask one short question instead of guessing."""
THREAD = os.path.join(os.environ.get("XDG_STATE_HOME", os.path.expanduser("~/.local/state")), "qs-ai-voice", "thread")
SOURCE = "echo-cancel-source"
SINK = "echo-cancel-sink"

tasks = set()
state = {"muted": False, "speaking_until": 0.0, "shown": None, "out": 0.0, "frames": 0}


def spawn(coroutine):
    task = asyncio.ensure_future(coroutine)
    tasks.add(task)
    task.add_done_callback(tasks.discard)


def role(params):
    return "user" if params["role"] == "user" else "assistant"


def emit(kind, **fields):
    sys.stdout.write(json.dumps({"type": kind, **fields}) + "\n")
    sys.stdout.flush()


def peak(pcm):
    return max(map(abs, array("h", pcm)), default=0) / 32768


def show(value):
    if state["shown"] != value:
        state["shown"] = value
        emit("state", value=value)


class Mic(MediaStreamTrack):
    kind = "audio"

    def __init__(self):
        super().__init__()
        self.proc = subprocess.Popen(
            ["pw-record", "--raw", "--target", SOURCE, "--rate", str(RATE), "--channels", "1", "--format", "s16", "-"],
            stdout=subprocess.PIPE,
        )
        self.pts = 0

    async def recv(self):
        data = await asyncio.get_running_loop().run_in_executor(None, self.proc.stdout.read, SAMPLES * 2)
        speaking = time.monotonic() < state["speaking_until"]
        show("muted" if state["muted"] else "speaking" if speaking else "listening")
        if state["muted"] or len(data) < SAMPLES * 2:
            data = bytes(SAMPLES * 2)
        state["frames"] += 1
        if state["frames"] % 2 == 0:
            emit("level", value=round(min(1.0, 2.2 * max(peak(data), state["out"]) ** 0.6), 2))
            state["out"] *= 0.55
        frame = av.AudioFrame(format="s16", layout="mono", samples=SAMPLES)
        frame.planes[0].update(data)
        frame.sample_rate = RATE
        frame.pts = self.pts
        frame.time_base = fractions.Fraction(1, RATE)
        self.pts += SAMPLES
        return frame

    def stop(self):
        super().stop()
        self.proc.kill()
        self.proc.wait()


async def speaker(track):
    out = subprocess.Popen(
        ["pw-play", "--raw", "--target", SINK, "--rate", str(RATE), "--channels", "1", "--format", "s16", "-"],
        stdin=subprocess.PIPE,
    )
    resampler = av.AudioResampler(format="s16", layout="mono", rate=RATE)
    try:
        while True:
            for frame in resampler.resample(await track.recv()):
                pcm = bytes(frame.planes[0])[: frame.samples * 2]
                level = peak(pcm)
                state["out"] = max(state["out"], level)
                if level > SPEAKING:
                    state["speaking_until"] = time.monotonic() + 0.3
                out.stdin.write(pcm)
                out.stdin.flush()
    except Exception:
        out.kill()
        out.wait()


class Server:
    def __init__(self, proc):
        self.proc = proc
        self.next_id = 0
        self.pending = {}
        self.events = asyncio.Queue()

    async def read(self):
        while line := await self.proc.stdout.readline():
            message = json.loads(line)
            if "method" not in message:
                future = self.pending.pop(message.get("id"), None)
                if future:
                    future.set_result(message)
            elif "id" in message:
                self.send({"id": message["id"], "error": {"code": -32601, "message": "not supported by the voice client"}})
            else:
                await self.events.put(message)
        await self.events.put({"method": "server/exit"})

    def send(self, message):
        self.proc.stdin.write((json.dumps(message) + "\n").encode())

    async def call(self, method, params):
        self.next_id += 1
        future = asyncio.get_running_loop().create_future()
        self.pending[self.next_id] = future
        self.send({"id": self.next_id, "method": method, "params": params})
        reply = await asyncio.wait_for(future, 30)
        if "error" in reply:
            raise RuntimeError(reply["error"].get("message", method))
        return reply["result"]


async def stdin(events):
    reader = asyncio.StreamReader()
    await asyncio.get_running_loop().connect_read_pipe(lambda: asyncio.StreamReaderProtocol(reader), sys.stdin)
    while line := await reader.readline():
        await events.put({"method": "command", "params": line.decode().strip()})
    await events.put({"method": "command", "params": "quit"})


async def open_thread(server):
    try:
        with open(THREAD) as file:
            return (await server.call("thread/resume", {"threadId": file.read().strip()}))["thread"]["id"]
    except (OSError, RuntimeError, asyncio.TimeoutError):
        thread = (await server.call("thread/start", {"cwd": os.environ["HOME"]}))["thread"]["id"]
        os.makedirs(os.path.dirname(THREAD), exist_ok=True)
        with open(THREAD, "w") as file:
            file.write(thread)
        return thread


async def start(server, thread):
    state["muted"] = False
    state["shown"] = None
    show("connecting")
    peer = RTCPeerConnection(RTCConfiguration(iceServers=[]))
    mic = Mic()
    peer.addTrack(mic)
    peer.createDataChannel("oai-events")
    peer.on("track", lambda track: spawn(speaker(track)))
    await peer.setLocalDescription(await peer.createOffer())
    session = {"peer": peer, "mic": mic}
    try:
        await server.call("thread/realtime/start", {
            "threadId": thread, "outputModality": "audio", "version": "v3",
            "realtimeStartInstructions": INSTRUCTIONS,
            "transport": {"type": "webrtc", "sdp": peer.localDescription.sdp},
        })
    except Exception as error:
        emit("error", text=str(error))
        await finish(session)
        return None
    return session


async def finish(session):
    session["mic"].stop()
    await session["peer"].close()
    state["shown"] = None
    show("off")


async def main():
    proc = await asyncio.create_subprocess_exec(
        "codex", "app-server",
        stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.DEVNULL,
        limit=2**24,
    )
    server = Server(proc)
    spawn(server.read())
    spawn(stdin(server.events))
    await server.call("initialize", {"clientInfo": {"name": "guernica-island", "version": "1"},
                                     "capabilities": {"experimentalApi": True}})
    server.send({"method": "initialized"})
    thread = await open_thread(server)
    session = None

    while True:
        event = await server.events.get()
        method, params = event["method"], event.get("params", {})
        if method == "command":
            if params == "start" and not session:
                session = await start(server, thread)
            elif params == "stop" and session:
                try:
                    await server.call("thread/realtime/stop", {"threadId": thread})
                except (RuntimeError, asyncio.TimeoutError) as error:
                    emit("error", text=str(error))
                await finish(session)
                session = None
            elif params in ("mute", "unmute"):
                state["muted"] = params == "mute"
            elif params == "quit":
                break
        elif method == "server/exit":
            break
        elif method == "thread/realtime/sdp" and session:
            await session["peer"].setRemoteDescription(RTCSessionDescription(params["sdp"], "answer"))
        elif method == "thread/realtime/transcript/delta":
            emit("delta", role=role(params), text=params["delta"])
        elif method == "thread/realtime/transcript/done":
            emit("done", role=role(params), text=params["text"].strip())
        elif method == "thread/realtime/error":
            emit("error", text=params["message"])
        elif method in ("turn/started", "turn/completed"):
            emit("work", active=method == "turn/started")
        elif method == "thread/realtime/closed" and session:
            await finish(session)
            session = None
    if session:
        await finish(session)
    proc.kill()


try:
    asyncio.run(main())
except Exception as error:
    emit("error", text=str(error) or type(error).__name__)
