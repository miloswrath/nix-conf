pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// New notifications, top right on the focused monitor
PanelWindow {
    id: root

    WlrLayershell.namespace: "qs-solo-popups"
    WlrLayershell.layer: WlrLayer.Top
    screen: Ui.focusedScreen
    visible: Notifs.popups.length > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 360
    implicitHeight: Math.max(1, column.implicitHeight)

    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.gap
        right: Theme.gap
    }

    Column {
        id: column

        width: parent.width
        spacing: Theme.spacing

        Repeater {
            model: ScriptModel {
                values: Notifs.popups
            }

            Rectangle {
                id: popup

                required property Notification modelData
                readonly property int timeout: modelData?.expireTimeout > 0 ? modelData.expireTimeout : modelData?.urgency === NotificationUrgency.Low ? 3000 : 6000

                width: column.width
                height: card.implicitHeight
                radius: Theme.radius
                color: "transparent"
                opacity: 0
                x: Theme.slide

                Component.onCompleted: {
                    opacity = 1;
                    x = 0;
                }

                Behavior on opacity {
                    Anim {}
                }
                Behavior on x {
                    Anim {}
                }

                NotifCard {
                    id: card

                    anchors.left: parent.left
                    anchors.right: parent.right
                    notification: popup.modelData
                    color: Theme.base
                    onActivated: Notifs.hidePopup(popup.modelData)
                }

                // Critical ones stay until dismissed. The rest move to history.
                Timer {
                    running: popup.modelData !== null && popup.modelData.urgency !== NotificationUrgency.Critical && !card.hovered
                    interval: popup.timeout
                    onTriggered: {
                        if (popup.modelData.transient)
                            popup.modelData.expire();
                        else
                            Notifs.hidePopup(popup.modelData);
                    }
                }
            }
        }
    }
}
