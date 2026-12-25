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
    // Theme whose wallpapers are shown
    property string page: "catppuccin"
    // Also shows wallpapers that aren't on the allowlist, while Ctrl+Shift+S is held
    property bool reveal: false
    readonly property var results: {
        if (!wallpapers)
            return Ui.launcherOpen ? Apps.search(input.text) : [];
        const query = input.text.trim().toLowerCase();
        return Wallpapers.list(page).filter(w => (w.listed || reveal) && Apps.score(w.name, query) > 0);
    }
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
        scrollToCurrent(view);
    }

    // The views never scroll to the selection by themselves, that fights the wheel
    function scrollToCurrent(view: var): void {
        scroll.stop();
        view.cancelFlick();
        const from = view.contentY;
        view.positionViewAtIndex(view.currentIndex, ListView.Contain);
        scroll.target = view;
        scroll.from = from;
        scroll.to = view.contentY;
        view.contentY = from;
        scroll.start();
    }

    function reset(): void {
        input.text = "";
        list.currentIndex = 0;
        list.positionViewAtBeginning();
        reveal = false;
        showPage(Wallpapers.theme);
        input.forceActiveFocus();
    }

    function showPage(theme: string): void {
        page = theme;
        grid.currentIndex = Math.max(0, results.findIndex(w => w.path === Wallpapers.current));
        // Once the new page is laid out
        Qt.callLater(() => grid.positionViewAtIndex(grid.currentIndex, GridView.Contain));
    }

    // Hiding wallpapers again can leave the selection past the end
    onResultsChanged: {
        if (wallpapers && grid.currentIndex >= results.length)
            grid.currentIndex = Math.max(0, results.length - 1);
    }

    Anim {
        id: scroll

        property: "contentY"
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
            root.reveal = false;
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
                        font.capitalization: Font.AllLowercase
                        onTextEdited: {
                            list.currentIndex = 0;
                            grid.currentIndex = 0;
                            grid.positionViewAtBeginning();
                        }

                        Keys.onPressed: event => {
                            const g = root.wallpapers;
                            event.accepted = true;
                            if (g && event.key === Qt.Key_S && (event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.ShiftModifier)) {
                                root.reveal = true;
                                return;
                            }
                            // Numbers pick a page, unless they are part of a search
                            const theme = Theme.names[event.key - Qt.Key_1];
                            if (g && theme && input.text === "") {
                                root.showPage(theme);
                                return;
                            }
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
                        Keys.onReleased: event => {
                            if (!event.isAutoRepeat && [Qt.Key_S, Qt.Key_Control, Qt.Key_Shift].includes(event.key))
                                root.reveal = false;
                        }
                        onActiveFocusChanged: root.reveal = false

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

            RowLayout {
                visible: root.wallpapers
                spacing: Theme.spacing

                Repeater {
                    model: Theme.names

                    TextButton {
                        required property string modelData
                        required property int index

                        text: `${index + 1}  ${Theme.palettes[modelData].label}`
                        active: root.page === modelData
                        onClicked: root.showPage(modelData)
                    }
                }
            }

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !root.wallpapers
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightFollowsCurrentItem: false
                highlight: Rectangle {
                    width: list.width
                    height: 44
                    y: list.currentItem?.y ?? 0
                    radius: Theme.radius
                    color: Theme.surface0

                    Behavior on y {
                        Anim {}
                    }
                }
                model: root.wallpapers ? [] : root.results

                // Selects what the pointer moves onto. Rows scrolling past a
                // resting pointer, or appearing under it, don't count.
                HoverHandler {
                    id: pointer

                    property point last
                    property bool known: false

                    onHoveredChanged: known = false
                    onPointChanged: {
                        const position = point.scenePosition;
                        if (!hovered || (known && position === last))
                            return;
                        const moved = known;
                        last = position;
                        known = true;
                        const at = list.contentItem.mapFromItem(null, position);
                        const index = list.indexAt(at.x, at.y);
                        if (moved && index >= 0)
                            list.currentIndex = index;
                    }
                }

                delegate: Item {
                    id: app

                    required property DesktopEntry modelData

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
                        cursorShape: Qt.PointingHandCursor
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
                model: ScriptModel {
                    objectProp: "path"
                    values: root.visible && root.wallpapers ? root.results : []
                }
                remove: Transition {
                    Anim {
                        property: "opacity"
                        to: 0
                    }
                }

                delegate: Item {
                    id: wall

                    required property var modelData
                    required property int index
                    readonly property bool current: GridView.isCurrentItem

                    width: grid.cellWidth
                    height: grid.cellHeight
                    // Fades in once the picture is there
                    opacity: picture.status === Image.Ready ? 1 : 0

                    Behavior on opacity {
                        Anim {
                            duration: Theme.themeDuration
                        }
                    }

                    ClippingRectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: Theme.radius
                        color: Theme.surface0
                        border.width: wall.current ? 2 : 0
                        border.color: Theme.accent
                        contentUnderBorder: true

                        Thumbnail {
                            id: picture

                            anchors.fill: parent
                            source: `file://${wall.modelData.preview}`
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
