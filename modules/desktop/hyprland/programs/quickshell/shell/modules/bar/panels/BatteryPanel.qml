pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.UPower
import qs.config
import qs.components

ColumnLayout {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property string helper: "/run/current-system/sw/bin/intel-gpu-cap"
    readonly property bool showing: Window.window?.visible ?? false
    property var limits: null
    property bool failed: false

    // The popout keeps its last panel loaded while hidden.
    onShowingChanged: {
        if (showing)
            query.running = true;
    }

    Process {
        id: query

        command: [root.helper, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const values = text.trim().split(/\s+/).map(Number);
                root.limits = values.length === 4 && values.every(Number.isFinite) ? values : null;
            }
        }
    }

    Process {
        id: adjust

        onExited: code => {
            root.failed = code !== 0;
            query.running = true;
        }
    }

    function duration(seconds: real): string {
        const h = Math.floor(seconds / 3600);
        const m = Math.floor(seconds % 3600 / 60);
        return h > 0 ? `${h}h ${m}m` : `${m}m`;
    }

    spacing: Theme.spacing

    PanelHeader {
        title: "Battery"

        Label {
            text: `${Math.round(root.device.percentage * 100)}%`
            color: Theme.accent
            font.pixelSize: Theme.fontLarge
            font.bold: true
        }
    }

    Label {
        text: {
            if (root.device.state === UPowerDeviceState.FullyCharged)
                return "Fully charged";
            if (UPower.onBattery)
                return root.device.timeToEmpty > 0 ? `${root.duration(root.device.timeToEmpty)} left` : "On battery";
            return root.device.timeToFull > 0 ? `${root.duration(root.device.timeToFull)} until full` : "Plugged in";
        }
        color: Theme.subtext0
    }

    Repeater {
        model: [
            {
                profile: PowerProfile.PowerSaver,
                icon: "\u{f032a}",
                title: "Power saver"
            },
            {
                profile: PowerProfile.Balanced,
                icon: "\u{f05d1}",
                title: "Balanced"
            },
            {
                profile: PowerProfile.Performance,
                icon: "\u{f14de}",
                title: "Performance"
            }
        ]

        ListRow {
            required property var modelData

            Layout.fillWidth: true
            visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
            icon: modelData.icon
            title: modelData.title
            highlighted: PowerProfiles.profile === modelData.profile
            detail: highlighted ? "Active" : ""
            onClicked: PowerProfiles.profile = modelData.profile
        }
    }

    RowLayout {
        visible: root.limits !== null
        enabled: !adjust.running && !query.running
        Layout.fillWidth: true
        spacing: Theme.spacing

        Label {
            Layout.fillWidth: true
            text: `GPU cap  ${root.limits?.[0] ?? 0} MHz`
        }

        Repeater {
            model: ["down", "reset", "up"]

            TextButton {
                required property string modelData

                text: modelData === "reset" ? "Reset" : (modelData === "down" ? "−" : "+") + (root.limits?.[3] ?? 0)
                enabled: root.limits !== null && (modelData === "reset" || (modelData === "down" ? root.limits[0] > root.limits[1] : root.limits[0] < root.limits[2]))
                opacity: enabled ? 1 : 0.5
                onClicked: adjust.exec(["/run/wrappers/bin/sudo", "-n", root.helper, modelData])
            }
        }
    }

    Label {
        visible: root.failed
        text: "Could not change the GPU cap"
        color: Theme.red
    }
}
