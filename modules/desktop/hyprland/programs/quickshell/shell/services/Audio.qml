pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false

    readonly property var outputs: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioSink)
    readonly property var inputs: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioSource)
    // Apps that are playing something
    readonly property var streams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)

    // Last microphone the user was told about, or picked in the panel
    property string knownInput: ""

    function label(node: PwNode): string {
        return node?.description || node?.nickname || node?.name || "";
    }

    function streamLabel(node: PwNode): string {
        return node?.properties["application.name"] || label(node);
    }

    function setVolume(node: PwNode, value: real): void {
        if (node?.audio) {
            node.audio.muted = false;
            node.audio.volume = value;
        }
    }

    function toggleMute(node: PwNode): void {
        if (node?.audio)
            node.audio.muted = !node.audio.muted;
    }

    function setOutput(node: PwNode): void {
        Pipewire.preferredDefaultAudioSink = node;
    }

    function setInput(node: PwNode): void {
        knownInput = node.name;
        Pipewire.preferredDefaultAudioSource = node;
    }

    onSourceChanged: inputSettled.restart()

    // Plugging in a device can switch the input several times in a row, so
    // report only where it ends up. Startup counts as already known.
    Timer {
        id: inputSettled

        property bool started: false

        interval: 1000
        onTriggered: {
            const name = root.source?.name ?? "none";
            if (started && name !== root.knownInput)
                Quickshell.execDetached(["notify-send", "--app-name=Audio", "--transient", "--icon=audio-input-microphone", root.source ? "Microphone changed" : "No microphone", root.source ? root.label(root.source) : "The input device was disconnected"]);
            started = true;
            root.knownInput = name;
        }
    }

    // Volumes are only reported for tracked nodes
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }
}
