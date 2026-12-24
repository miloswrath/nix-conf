pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.config
import qs.components

Rectangle {
    id: root

    required property Notification notification
    property bool showApp: true
    readonly property alias hovered: hover.hovered
    readonly property var defaultAction: [...(notification?.actions ?? [])].find(a => a.identifier === "default") ?? null
    readonly property var buttons: [...(notification?.actions ?? [])].filter(a => a.identifier !== "default" && a.text)

    signal activated

    implicitHeight: content.implicitHeight + Theme.padding * 2
    radius: Theme.radius
    color: hovered && defaultAction ? Theme.surface0 : Theme.mantle
    border.width: notification?.urgency === NotificationUrgency.Critical ? 1 : 0
    border.color: Theme.red

    HoverHandler {
        id: hover
    }

    TapHandler {
        onTapped: {
            if (root.defaultAction) {
                root.defaultAction.invoke();
                root.activated();
            }
        }
    }

    RowLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.padding
        spacing: Theme.padding

        ClippingRectangle {
            id: picture

            readonly property string icon: root.notification?.image || (root.notification?.appIcon ? Quickshell.iconPath(root.notification.appIcon, true) : "")

            Layout.alignment: Qt.AlignTop
            visible: icon !== ""
            implicitWidth: 40
            implicitHeight: 40
            radius: Theme.radius
            color: "transparent"

            Image {
                anchors.fill: parent
                source: picture.icon
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 96
                sourceSize.height: 96
            }
        }

        ColumnLayout {
            spacing: 4

            RowLayout {
                spacing: Theme.spacing

                Label {
                    Layout.fillWidth: true
                    text: root.notification?.summary ?? ""
                    font.bold: true
                }
                Label {
                    visible: root.showApp
                    text: root.notification?.appName ?? ""
                    color: Theme.overlay0
                    font.pixelSize: Theme.fontSmall
                }
                Label {
                    text: "\u{f0156}"
                    color: close.hovered ? Theme.accent : Theme.overlay0
                    font.pixelSize: Theme.fontLarge

                    HoverHandler {
                        id: close

                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        gesturePolicy: TapHandler.WithinBounds
                        onTapped: root.notification.dismiss()
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.body ?? ""
                color: Theme.subtext0
                wrapMode: Text.Wrap
                maximumLineCount: 4
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                visible: root.buttons.length > 0
                spacing: Theme.spacing

                Repeater {
                    model: root.buttons

                    TextButton {
                        required property NotificationAction modelData

                        text: modelData.text
                        onClicked: {
                            modelData.invoke();
                            root.activated();
                        }
                    }
                }
            }
        }
    }
}
