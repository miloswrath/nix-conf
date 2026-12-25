pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.config
import qs.components

ColumnLayout {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    property bool scanning: false

    // Nearby devices without a real name only report their address
    readonly property var devices: [...(adapter?.devices.values ?? [])].filter(d => d.paired || d.deviceName !== "").sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    // Device being paired from this panel, connected once pairing finishes
    property BluetoothDevice pairingDevice: null

    function select(device: BluetoothDevice): void {
        if (device.connected) {
            device.disconnect();
        } else if (device.paired) {
            device.connect();
        } else {
            pairingDevice = device;
            device.pair();
        }
    }

    spacing: Theme.spacing

    // Restored to off when the panel closes
    Binding {
        target: root.adapter
        property: "discovering"
        value: true
        when: root.scanning && root.on
    }

    Connections {
        function onPairedChanged(): void {
            if (root.pairingDevice.paired) {
                root.pairingDevice.trusted = true;
                root.pairingDevice.connect();
                root.pairingDevice = null;
            }
        }

        target: root.pairingDevice
    }

    PanelHeader {
        title: "Bluetooth"

        IconButton {
            visible: root.on
            icon: "\u{f0450}"
            active: root.scanning
            onClicked: root.scanning = !root.scanning
        }

        Toggle {
            checked: root.on
            onToggled: on => {
                if (root.adapter)
                    root.adapter.enabled = on;
            }
        }
    }

    Label {
        visible: !root.on || root.devices.length === 0
        text: !root.on ? "Bluetooth is off" : root.scanning ? "Searching..." : "No paired devices"
        color: Theme.subtext0
    }

    ListView {
        Layout.fillWidth: true
        visible: root.on && count > 0
        implicitHeight: Math.min(contentHeight, 306)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: root.devices
        }

        delegate: ListRow {
            required property BluetoothDevice modelData

            width: ListView.view.width
            icon: modelData.connected ? "\u{f00b1}" : "\u{f00af}"
            title: modelData.name
            detail: {
                if (modelData.pairing)
                    return "Pairing...";
                if (modelData.state === BluetoothDeviceState.Connecting)
                    return "Connecting...";
                if (modelData.connected)
                    return modelData.batteryAvailable ? `${Math.round(modelData.battery * 100)}%` : "Connected";
                return modelData.paired ? "" : "New";
            }
            highlighted: modelData.connected
            onClicked: root.select(modelData)
        }
    }
}
