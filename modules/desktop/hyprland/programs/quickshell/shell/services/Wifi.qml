pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var device: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property bool enabled: Networking.wifiEnabled
    readonly property var active: device?.networks.values.find(n => n.connected) ?? null
    readonly property var networks: [...(device?.networks.values ?? [])].filter(n => n.name).sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))

    readonly property string icon: {
        if (wired)
            return "\u{f0200}";
        if (!enabled)
            return "\u{f05aa}";
        return active ? signalIcon(active.signalStrength) : "\u{f092f}";
    }

    function signalIcon(strength: real): string {
        return ["\u{f091f}", "\u{f0922}", "\u{f0925}", "\u{f0928}"][Math.max(0, Math.min(3, Math.floor(strength * 4)))];
    }

    function setEnabled(on: bool): void {
        Networking.wifiEnabled = on;
    }

    function isOpen(network: var): bool {
        return [WifiSecurityType.Open, WifiSecurityType.Owe].includes(network.security);
    }

    function takesPassword(network: var): bool {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security);
    }
}
