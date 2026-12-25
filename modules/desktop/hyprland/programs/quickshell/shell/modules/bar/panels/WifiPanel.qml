pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs.config
import qs.components
import qs.services
import qs.modules.bar

ColumnLayout {
    id: root

    required property PopoutState popout

    // Network waiting for a password
    property var pending: null
    property string error: ""

    function select(network: var): void {
        error = "";
        pending = null;
        if (network.connected)
            network.disconnect();
        else if (network.known || Wifi.isOpen(network))
            network.connect();
        else if (Wifi.takesPassword(network))
            askPassword(network);
        else
            openEditor();
    }

    function askPassword(network: var): void {
        pending = network;
        // Typing needs keyboard focus, which only a pinned popout takes
        popout.pinned = true;
        password.text = "";
        password.forceActiveFocus();
    }

    function openEditor(): void {
        Launch.run(["nm-connection-editor"], "");
        popout.close();
    }

    spacing: Theme.spacing

    // Scan only while the list is on screen
    Binding {
        target: Wifi.device
        property: "scannerEnabled"
        value: true
        when: Wifi.device !== null && Wifi.enabled
    }

    Connections {
        function onConnectionFailed(reason: int): void {
            root.error = reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout ? "Wrong password" : "Could not connect";
        }

        target: root.pending
        ignoreUnknownSignals: true
    }

    PanelHeader {
        title: "Wi-Fi"

        IconButton {
            icon: "\u{f0493}"
            onClicked: root.openEditor()
        }

        Toggle {
            checked: Wifi.enabled
            onToggled: on => Wifi.setEnabled(on)
        }
    }

    Label {
        visible: !Wifi.enabled || Wifi.networks.length === 0
        text: Wifi.enabled ? "Searching..." : "Wi-Fi is off"
        color: Theme.subtext0
    }

    ListView {
        Layout.fillWidth: true
        visible: Wifi.enabled && count > 0
        implicitHeight: Math.min(contentHeight, 306)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: Wifi.networks
        }

        delegate: ListRow {
            required property var modelData

            width: ListView.view.width
            icon: Wifi.signalIcon(modelData.signalStrength)
            title: modelData.name
            detail: modelData.stateChanging ? "..." : modelData.connected ? "Connected" : modelData.known ? "Saved" : Wifi.isOpen(modelData) ? "Open" : ""
            highlighted: modelData.connected
            onClicked: root.select(modelData)
        }
    }

    Label {
        Layout.fillWidth: true
        visible: root.pending !== null
        text: root.pending?.connected ? "Connected" : `Password for ${root.pending?.name ?? ""}`
        color: Theme.subtext0
    }

    Rectangle {
        Layout.fillWidth: true
        visible: root.pending !== null && !root.pending.connected
        implicitHeight: 34
        radius: Theme.radius
        color: Theme.surface0

        TextInput {
            id: password

            anchors.fill: parent
            anchors.leftMargin: Theme.spacing
            anchors.rightMargin: Theme.spacing
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            echoMode: TextInput.Password
            color: Theme.text
            selectionColor: Theme.accent
            font.family: Theme.font
            font.pixelSize: Theme.fontNormal
            onAccepted: {
                if (!root.pending || text === "")
                    return;
                root.error = "";
                root.pending.connectWithPsk(text);
                text = "";
            }
        }
    }

    Label {
        visible: root.error !== ""
        text: root.error
        color: Theme.red
    }
}
