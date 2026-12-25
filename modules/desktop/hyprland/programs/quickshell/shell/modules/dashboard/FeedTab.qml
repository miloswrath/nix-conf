pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.services

RowLayout {
    id: root

    readonly property ServiceUser docker: ServiceUser {
        service: Docker
    }
    readonly property ServiceUser news: ServiceUser {
        service: HackerNews
    }

    spacing: Theme.padding

    Card {
        Layout.preferredWidth: 1
        Layout.fillWidth: true
        Layout.fillHeight: true

        PanelHeader {
            title: "Containers"

            TextButton {
                visible: Docker.ready && !Docker.running
                text: "Start Docker"
                onClicked: Docker.start()
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: Docker.containers.length === 0
            horizontalAlignment: Text.AlignHCenter
            text: !Docker.ready ? "Checking..." : Docker.running ? "No containers" : "Docker is off"
            color: Theme.overlay0
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: count > 0
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            // Keeps the scroll position when the list is polled again
            model: ScriptModel {
                objectProp: "id"
                values: Docker.containers
            }

            delegate: RowLayout {
                id: container

                required property var modelData

                width: ListView.view.width
                spacing: Theme.spacing

                Rectangle {
                    implicitWidth: 8
                    implicitHeight: 8
                    radius: 4
                    color: !container.modelData.up ? Theme.overlay0 : container.modelData.health === "unhealthy" ? Theme.red : container.modelData.health === "health: starting" ? Theme.yellow : Theme.green
                }
                ColumnLayout {
                    spacing: 0

                    Label {
                        Layout.fillWidth: true
                        text: container.modelData.name
                    }
                    Label {
                        Layout.fillWidth: true
                        text: container.modelData.status
                        color: Theme.subtext0
                        font.pixelSize: Theme.fontSmall
                    }
                }
                IconButton {
                    icon: "\u{f09a8}"
                    onClicked: Docker.logs(container.modelData.id)
                }
                IconButton {
                    icon: container.modelData.up ? "\u{f04db}" : "\u{f040a}"
                    onClicked: Docker.act(container.modelData.up ? "stop" : "start", container.modelData.id)
                }
            }
        }
    }

    Card {
        Layout.preferredWidth: 1.4
        Layout.fillWidth: true
        Layout.fillHeight: true

        PanelHeader {
            title: "Hacker News"

            IconButton {
                icon: "\u{f0450}"
                onClicked: HackerNews.refresh()
            }
        }

        Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: HackerNews.error || (HackerNews.stories.length === 0 ? "Loading..." : "")
            color: Theme.overlay0
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel {
                objectProp: "discussion"
                values: HackerNews.stories
            }

            delegate: Rectangle {
                id: story

                required property var modelData

                width: ListView.view.width
                implicitHeight: lines.implicitHeight + 12
                radius: Theme.radius
                color: storyHover.hovered ? Theme.surface0 : "transparent"

                HoverHandler {
                    id: storyHover

                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: Launch.open(story.modelData.url)
                }

                ColumnLayout {
                    id: lines

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: Theme.spacing
                    spacing: 2

                    Label {
                        Layout.fillWidth: true
                        text: story.modelData.title
                    }
                    Label {
                        text: `${story.modelData.points} points · ${story.modelData.comments} comments`
                        color: commentsHover.hovered ? Theme.accent : Theme.subtext0
                        font.pixelSize: Theme.fontSmall

                        HoverHandler {
                            id: commentsHover
                        }
                        TapHandler {
                            gesturePolicy: TapHandler.WithinBounds
                            onTapped: Launch.open(story.modelData.discussion)
                        }
                    }
                }
            }
        }
    }
}
