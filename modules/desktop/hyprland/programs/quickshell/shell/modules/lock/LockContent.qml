pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.services

// Everything drawn on one locked monitor
FocusScope {
    id: root

    required property LockContext context

    focus: true
    Keys.onPressed: event => {
        context.key(event);
        event.accepted = true;
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.crust
    }

    Image {
        id: wallpaper

        anchors.fill: parent
        source: `file://${Wallpapers.current}`
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Small on purpose, it is blurred anyway
        sourceSize.width: 960
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 48
        blur: 1
        brightness: -0.25
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: Theme.padding * 2

        // Fetch
        Card {
            Layout.preferredWidth: 340
            Layout.fillHeight: true
            color: Theme.base
            spacing: Theme.padding

            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Theme.padding
                text: ""
                color: Theme.accent
                font.pixelSize: 96
            }

            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: Theme.spacing
                text: `${SysInfo.user}@${SysInfo.host}`
                font.pixelSize: Theme.fontLarge
                font.bold: true
            }

            Repeater {
                model: [["OS", SysInfo.os], ["Kernel", SysInfo.kernel], ["Uptime", SysInfo.uptime], ["Desktop", "Hyprland"]]

                RowLayout {
                    id: fact

                    required property var modelData

                    Layout.fillWidth: true

                    Label {
                        Layout.preferredWidth: 72
                        text: fact.modelData[0]
                        color: Theme.accent
                    }
                    Label {
                        Layout.fillWidth: true
                        text: fact.modelData[1]
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }

        // Time and login
        Card {
            Layout.preferredWidth: 420
            Layout.preferredHeight: 440
            color: Theme.base

            Item {
                Layout.fillHeight: true
            }

            Label {
                Layout.alignment: Qt.AlignHCenter
                text: clock.date.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
                color: Theme.accent
                font.pixelSize: 64
                font.bold: true
            }

            Label {
                Layout.alignment: Qt.AlignHCenter
                text: clock.date.toLocaleDateString(Qt.locale(), "dddd, d MMMM")
                color: Theme.subtext0
                font.pixelSize: Theme.fontLarge
            }

            Item {
                Layout.fillHeight: true
            }

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 300
                implicitHeight: 44
                radius: Theme.radius
                color: Theme.surface0
                border.width: 1
                border.color: root.context.message !== "" ? Theme.red : root.context.checking ? Theme.accent : Theme.surface1

                Label {
                    anchors.centerIn: parent
                    width: parent.width - Theme.padding * 2
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideLeft
                    text: root.context.checking ? "Checking..." : root.context.password !== "" ? "•".repeat([...root.context.password].length) : "Password"
                    color: root.context.password !== "" ? Theme.text : Theme.overlay0
                }
            }

            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 20
                text: root.context.message || (root.context.fingerprintReady ? "\u{f0237}  or use your fingerprint" : "")
                color: root.context.message !== "" ? Theme.red : Theme.overlay0
            }

            Item {
                Layout.fillHeight: true
            }
        }

        ColumnLayout {
            Layout.preferredWidth: 340
            Layout.fillHeight: true
            spacing: Theme.padding * 2

            // Now playing
            Card {
                Layout.fillWidth: true
                color: Theme.base
                spacing: Theme.padding

                RowLayout {
                    spacing: Theme.padding

                    Cover {
                        implicitWidth: 72
                        implicitHeight: 72
                        source: Players.active?.trackArtUrl ?? ""
                    }

                    ColumnLayout {
                        Label {
                            Layout.fillWidth: true
                            text: Players.active?.trackTitle || "Nothing playing"
                            font.bold: true
                        }
                        Label {
                            Layout.fillWidth: true
                            text: Players.active?.trackArtist ?? ""
                            color: Theme.subtext0
                        }
                    }
                }

                MediaControls {
                    Layout.alignment: Qt.AlignHCenter
                    visible: Players.active !== null
                    player: Players.active
                }
            }

            // Which apps notified, never what they said
            Card {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Theme.base

                Label {
                    text: "Notifications"
                    font.pixelSize: Theme.fontLarge
                    font.bold: true
                }

                Label {
                    visible: Notifs.groups.length === 0
                    text: "All caught up"
                    color: Theme.subtext0
                }

                Repeater {
                    model: Notifs.groups.slice(0, 5)

                    RowLayout {
                        id: group

                        required property var modelData

                        Layout.fillWidth: true

                        Label {
                            Layout.fillWidth: true
                            text: group.modelData.app
                        }
                        Label {
                            text: group.modelData.items.length
                            color: Theme.accent
                            font.bold: true
                        }
                    }
                }

                Item {
                    Layout.fillHeight: true
                }
            }
        }
    }
}
