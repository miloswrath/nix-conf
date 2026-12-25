pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Usage numbers, read only while something on screen has added itself to users
Singleton {
    id: root

    property int users: 0
    readonly property int historySize: 40
    readonly property int interval: 1000

    property real cpu: 0
    property var cpuHistory: []
    property real memUsed: 0
    property real memTotal: 1
    property real swapUsed: 0
    property real diskUsed: 0
    property real diskTotal: 1
    property real down: 0
    property real up: 0
    property var netHistory: []
    property real cpuTemp: 0
    property real driveTemp: 0
    property int fan: 0
    property real gpuClock: 0
    property real gpuMaxClock: 0

    property var lastCpu: null
    property var lastNet: null

    function bytes(n: real): string {
        const units = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (n >= 1000 && i < units.length - 1) {
            n /= 1024;
            i++;
        }
        return `${n >= 100 || i === 0 ? Math.round(n) : n.toFixed(1)} ${units[i]}`;
    }

    function push(history: var, value: real): var {
        return [...history, value].slice(-historySize);
    }

    function parse(text: string): void {
        const section = {};
        let name = "";
        for (const line of text.split("\n")) {
            if (line.startsWith("@")) {
                name = line.slice(1);
                section[name] = [];
            } else if (line !== "") {
                section[name]?.push(line);
            }
        }

        const t = (section.cpu?.[0] ?? "").trim().split(/\s+/).slice(1, 9).map(Number);
        if (t.length === 8) {
            const now = {
                idle: t[3] + t[4],
                total: t.reduce((a, b) => a + b, 0)
            };
            if (lastCpu && now.total > lastCpu.total) {
                cpu = 1 - (now.idle - lastCpu.idle) / (now.total - lastCpu.total);
                cpuHistory = push(cpuHistory, cpu);
            }
            lastCpu = now;
        }

        const mem = {};
        for (const line of section.mem ?? []) {
            const m = line.match(/^(\w+):\s+(\d+)/);
            if (m)
                mem[m[1]] = Number(m[2]) * 1024;
        }
        memTotal = mem.MemTotal || 1;
        memUsed = memTotal - (mem.MemAvailable ?? 0);
        swapUsed = (mem.SwapTotal ?? 0) - (mem.SwapFree ?? 0);

        // Physical links only, or VPN and container traffic counts twice
        let rx = 0, tx = 0;
        for (const line of section.net ?? []) {
            const [r, x] = line.split(" ").map(Number);
            rx += r;
            tx += x;
        }
        const at = Date.now();
        if (lastNet) {
            const dt = (at - lastNet.at) / 1000;
            down = Math.max(0, rx - lastNet.rx) / dt;
            up = Math.max(0, tx - lastNet.tx) / dt;
            netHistory = push(netHistory, down + up);
        }
        lastNet = {
            at,
            rx,
            tx
        };

        const disk = (section.disk?.[0] ?? "").trim().split(/\s+/).map(Number);
        if (disk.length === 2) {
            diskTotal = disk[0];
            diskUsed = disk[1];
        }

        const sensors = {};
        for (const line of section.sensors ?? []) {
            const [name, reading] = line.split(" ");
            sensors[name] = reading;
        }
        cpuTemp = (Number(sensors.coretemp ?? sensors.k10temp) || 0) / 1000;
        driveTemp = (Number(sensors.nvme) || 0) / 1000;
        fan = Number(sensors.fan) || 0;
        gpuClock = Number(sensors.gpu) || 0;
        gpuMaxClock = Number(sensors.gpumax) || 0;
    }

    onUsersChanged: {
        // Rates measured across a pause would be wrong
        if (users === 0) {
            lastCpu = null;
            lastNet = null;
        }
    }

    Timer {
        running: root.users > 0
        interval: root.interval
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }

    Process {
        id: reader

        command: ["sh", "-c", `
            # Use shell builtins for single-line counters instead of a process per file.
            echo @cpu; read -r cpu < /proc/stat && echo "$cpu"
            echo @mem; cat /proc/meminfo
            echo @net
            for i in /sys/class/net/*; do
                [ -e "$i/device" ] || continue
                read -r rx < "$i/statistics/rx_bytes" &&
                    read -r tx < "$i/statistics/tx_bytes" && echo "$rx $tx"
            done
            echo @disk; df -B1 --output=size,used / | tail -n1
            echo @sensors
            for h in /sys/class/hwmon/*; do
                read -r n < "$h/name" || continue
                case $n in
                    coretemp|k10temp|nvme) read -r temp < "$h/temp1_input" && echo "$n $temp" ;;
                    cros_ec) read -r fan < "$h/fan1_input" && echo "fan $fan" ;;
                esac
            done
            for c in /sys/class/drm/card?; do
                [ -e "$c/gt_act_freq_mhz" ] || continue
                read -r gpu < "$c/gt_act_freq_mhz" && echo "gpu $gpu"
                read -r max < "$c/gt_max_freq_mhz" && echo "gpumax $max"
            done
            true
        `]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }
}
