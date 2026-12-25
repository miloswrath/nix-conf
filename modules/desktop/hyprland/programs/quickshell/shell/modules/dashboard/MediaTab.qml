pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.config
import qs.components
import qs.services

RowLayout {
    id: root

    readonly property MprisPlayer player: Players.active
    readonly property ServiceUser lyrics: ServiceUser {
        service: Lyrics
    }

    spacing: Theme.padding

    // Players don't announce their position while it advances
    Timer {
        running: root.player?.isPlaying ?? false
        interval: 250
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Card {
        Layout.preferredWidth: 1
        Layout.fillWidth: true
        Layout.fillHeight: true

        Item {
            Layout.fillHeight: true
        }
        Cover {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 190
            implicitHeight: 190
            source: root.player?.trackArtUrl ?? ""
        }
        Label {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacing
            horizontalAlignment: Text.AlignHCenter
            text: root.player?.trackTitle || "Nothing playing"
            font.pixelSize: Theme.fontLarge
            font.bold: true
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: [root.player?.trackArtist, root.player?.trackAlbum].filter(t => t).join(" · ")
            color: Theme.subtext0
        }

        RowLayout {
            Layout.fillWidth: true
            visible: (root.player?.lengthSupported ?? false) && root.player.length > 0
            spacing: Theme.spacing

            Label {
                text: Players.time(root.player?.position ?? 0)
                color: Theme.subtext0
                font.pixelSize: Theme.fontSmall
            }
            Slider {
                Layout.fillWidth: true
                enabled: root.player?.canSeek ?? false
                value: root.player ? root.player.position / root.player.length : 0
                onReleased: v => root.player.position = v * root.player.length
            }
            Label {
                text: Players.time(root.player?.length ?? 0)
                color: Theme.subtext0
                font.pixelSize: Theme.fontSmall
            }
        }

        MediaControls {
            Layout.alignment: Qt.AlignHCenter
            visible: root.player !== null
            player: root.player
        }

        // Player picker
        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacing
            visible: Players.list.length > 1
            spacing: Theme.spacing

            Repeater {
                model: Players.list

                TextButton {
                    required property MprisPlayer modelData

                    text: modelData.identity
                    icon: modelData === root.player ? "\u{f012c}" : ""
                    onClicked: Players.chosen = modelData
                }
            }
        }
        Item {
            Layout.fillHeight: true
        }
    }

    Card {
        Layout.preferredWidth: 1.4
        Layout.fillWidth: true
        Layout.fillHeight: true

        Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: Lyrics.lines.length === 0
            horizontalAlignment: Text.AlignHCenter
            text: root.player ? Lyrics.status : "Play something to see lyrics"
            color: Theme.overlay0
        }

        ListView {
            id: view

            readonly property int currentLine: Lyrics.lines.filter(l => l.time <= (root.player?.position ?? 0) + 0.15).length - 1

            // Scroll the current line to the middle
            function follow(): void {
                currentIndex = currentLine;
                if (currentLine < 0 || moving || browsing.running)
                    return;
                const from = contentY;
                scroll.stop();
                positionViewAtIndex(currentLine, ListView.Center);
                scroll.to = contentY;
                contentY = from;
                scroll.from = from;
                scroll.start();
            }

            onMovementStarted: scroll.stop()
            onMovementEnded: browsing.restart()

            // Leaves the lyrics alone for a moment after scrolling by hand
            Timer {
                id: browsing

                interval: 3000
                onTriggered: view.follow()
            }

            Anim {
                id: scroll

                target: view
                property: "contentY"
            }

            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: Lyrics.lines.length > 0
            clip: true
            model: Lyrics.lines
            onCurrentLineChanged: follow()
            onCountChanged: follow()
            onHeightChanged: follow()
            highlightFollowsCurrentItem: false
            boundsBehavior: Flickable.StopAtBounds

            delegate: Label {
                id: line

                required property var modelData
                required property int index

                width: ListView.view.width
                topPadding: 6
                bottomPadding: 6
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: modelData.text || "\u{f075a}"
                color: ListView.isCurrentItem ? Theme.accent : Theme.overlay0
                font.pixelSize: Theme.fontLarge
                font.bold: ListView.isCurrentItem

                Behavior on color {
                    ColorAnim {}
                }

                TapHandler {
                    enabled: root.player?.canSeek ?? false
                    onTapped: {
                        browsing.stop();
                        root.player.position = line.modelData.time;
                    }
                }
            }
        }
    }
}
