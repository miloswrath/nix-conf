pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Docker is started on demand through its socket, so any docker command would
// wake it. Always check the service first.
Singleton {
    id: root

    property int users: 0
    property bool ready: false
    property bool running: false
    property var containers: []

    function start(): void {
        command.exec(["docker", "info"]);
    }

    function act(action: string, id: string): void {
        command.exec(["docker", action, id]);
    }

    function logs(id: string): void {
        Launch.terminal(["--hold", "docker", "logs", "--follow", "--tail", "200", id]);
    }

    function health(status: string): string {
        return (status.match(/\((healthy|unhealthy|health: starting)\)/) ?? [])[1] ?? "";
    }

    Timer {
        running: root.users > 0
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }

    Process {
        id: command

        onExited: poll.running = true
    }

    Process {
        id: poll

        command: ["sh", "-c", "systemctl is-active --quiet docker.service || { echo off; exit; }; docker ps --all --format '{{json .}}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.ready = true;
                root.running = text.trim() !== "off";
                root.containers = !root.running ? [] : text.trim().split("\n").filter(l => l.startsWith("{")).map(l => JSON.parse(l)).map(c => ({
                            id: c.ID,
                            name: c.Names,
                            up: c.State === "running",
                            status: c.Status,
                            health: root.health(c.Status)
                        })).sort((a, b) => (b.up - a.up) || a.name.localeCompare(b.name));
            }
        }
    }
}
