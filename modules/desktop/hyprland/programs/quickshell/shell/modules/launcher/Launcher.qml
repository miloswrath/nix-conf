pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

PanelWindow {
    id: root

    readonly property bool wallpapers: Ui.launcherMode === "wallpapers"
    readonly property var results: wallpapers ? Wallpapers.list.filter(w => Apps.score(w.name, input.text.trim().toLowerCase()) > 0) : Ui.launcherOpen ? Apps.search(input.text) : []
    readonly property int columns: 3

    function accept(item: var): void {
        if (!item)
            return;
        if (wallpapers) {
            Wallpapers.set(item.path);
        } else {
            Apps.launch(item);
            Ui.launcherOpen = false;
        }
    }

    function move(step: int): void {
        const view = wallpapers ? grid : list;
        view.currentIndex = Math.max(0, Math.min(results.length - 1, view.currentIndex + step));
    }

    function reset(): void {
        input.text = "";
        list.currentIndex = 0;
        grid.currentIndex = Math.max(0, Wallpapers.list.findIndex(w => w.path === Wallpapers.current));
        input.forceActiveFocus();
    }

    WlrLayershell.namespace: "qs-solo-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.launcherOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Ui.launcherOpen || card.opacity > 0

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    Connections {
        function onLauncherOpenChanged(): void {
            if (Ui.launcherOpen) {
                // Fixed while open, so it doesn't jump between monitors
                root.screen = Ui.focusedScreen;
                root.reset();
            }
        }

        function onLauncherModeChanged(): void {
            root.reset();
        }

        target: Ui
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.launcherOpen = false
    }

    Rectangle {
        id: card

        anchors.horizontalCenter: parent.horizontalCenter
        y: (parent.height - height) / 2 + (Ui.launcherOpen ? 0 : Theme.slide)
        width: root.wallpapers ? 720 : 520
        height: 480
        radius: Theme.radius
        color: Theme.base
        opacity: Ui.launcherOpen ? 1 : 0

        Behavior on y {
            Anim {}
        }
        Behavior on opacity {
            Anim {}
        }

        // Keeps clicks on the card from closing it
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.padding
            spacing: Theme.padding

            RowLayout {
                spacing: Theme.spacing

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: Theme.radius
                    color: Theme.surface0

                    TextInput {
                        id: input

                        anchors.fill: parent
                        anchors.leftMargin: Theme.padding
                        anchors.rightMargin: Theme.padding
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        focus: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: Theme.fontLarge
                        onTextEdited: {
                            list.currentIndex = 0;
                            grid.currentIndex = 0;
                        }

                        Keys.onPressed: event => {
                            const g = root.wallpapers;
                            event.accepted = true;
                            switch (event.key) {
                            case Qt.Key_Escape:
                                Ui.launcherOpen = false;
                                break;
                            case Qt.Key_Return:
                            case Qt.Key_Enter:
                                root.accept(root.results[(g ? grid : list).currentIndex]);
                                break;
                            case Qt.Key_Tab:
                                Ui.launcherMode = g ? "apps" : "wallpapers";
                                break;
                            case Qt.Key_Down:
                                root.move(g ? root.columns : 1);
                                break;
                            case Qt.Key_Up:
                                root.move(g ? -root.columns : -1);
                                break;
                            case Qt.Key_Left:
                            case Qt.Key_Right:
                                if (g)
                                    root.move(event.key === Qt.Key_Left ? -1 : 1);
                                else
                                    event.accepted = false;
                                break;
                            default:
                                event.accepted = false;
                            }
                        }

                        Label {
                            anchors.fill: parent
                            visible: input.text === ""
                            text: root.wallpapers ? "Search wallpapers" : "Search apps"
                            color: Theme.overlay0
                            font.pixelSize: Theme.fontLarge
                        }
                    }
                }

                IconButton {
                    icon: "\u{f003b}"
                    active: !root.wallpapers
                    onClicked: Ui.launcherMode = "apps"
                }
                IconButton {
                    icon: "\u{f02e9}"
                    active: root.wallpapers
                    onClicked: Ui.launcherMode = "wallpapers"
                }
            }

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !root.wallpapers
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: Theme.duration
                highlightResizeDuration: 0
                highlight: Rectangle {
                    radius: Theme.radius
                    color: Theme.surface0
                }
                model: root.wallpapers ? [] : root.results

                delegate: Item {
                    id: app

                    required property DesktopEntry modelData
                    required property int index

                    width: ListView.view.width
                    height: 44

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spacing
                        anchors.rightMargin: Theme.spacing
                        spacing: Theme.padding

                        IconImage {
                            implicitSize: 28
                            source: Quickshell.iconPath(app.modelData.icon, "application-x-executable")
                        }

                        Label {
                            text: app.modelData.name
                            color: app.ListView.isCurrentItem ? Theme.accent : Theme.text
                        }

                        Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignRight
                            text: app.modelData.comment || app.modelData.genericName
                            color: Theme.overlay0
                            font.pixelSize: Theme.fontSmall
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: list.currentIndex = app.index
                        onClicked: root.accept(app.modelData)
                    }
                }
            }

            GridView {
                id: grid

                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.wallpapers
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                cellWidth: Math.floor(width / root.columns)
                cellHeight: Math.round(cellWidth * 0.62)
                highlightFollowsCurrentItem: false
                model: root.wallpapers ? root.results : []

                delegate: Item {
                    id: wall

                    required property var modelData
                    required property int index
                    readonly property bool current: GridView.isCurrentItem

                    width: grid.cellWidth
                    height: grid.cellHeight

                    ClippingRectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: Theme.radius
                        color: Theme.surface0
                        border.width: wall.current ? 2 : 0
                        border.color: Theme.accent
                        contentUnderBorder: true

                        Image {
                            anchors.fill: parent
                            source: `file://${wall.modelData.path}`
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 460
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            grid.currentIndex = wall.index;
                            root.accept(wall.modelData);
                        }
                    }
                }
            }
        }
    }
}
