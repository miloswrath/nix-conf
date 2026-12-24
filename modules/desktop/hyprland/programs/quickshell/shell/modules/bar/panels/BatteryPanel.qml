pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.config
import qs.components

ColumnLayout {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice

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
}
