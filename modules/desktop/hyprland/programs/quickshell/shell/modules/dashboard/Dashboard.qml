pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// Opens when the pointer rests at the top centre of a screen. Both windows are
// on the Top layer, so a fullscreen window covers the strip and disables it.
Scope {
    id: root

    required property ShellScreen screen
    property bool open: false
    property int tab: 0
    readonly property bool hovered: stripHover.hovered || panelHover.hovered
    readonly property var tabs: [["\u{f02dc}", "Home"], ["\u{f075a}", "Media"], ["\u{f029a}", "Performance"], ["\u{f046b}", "Feed"]]

    // Used by the IPC handler, stays open until the pointer has visited it
    function show(index: int): void {
        tab = index;
        open = true;
    }

    onHoveredChanged: {
        if (hovered) {
            closeTimer.stop();
            if (!open)
                openTimer.restart();
        } else {
            openTimer.stop();
            closeTimer.restart();
        }
    }

    // Out of the way of the calendar editor
    Connections {
        function onCalendarDayChanged(): void {
            if (Ui.calendarDay !== "")
                root.open = false;
        }

        target: Ui
    }

    Timer {
        id: openTimer

        interval: 150
        onTriggered: root.open = true
    }
    Timer {
        id: closeTimer

        interval: Theme.hoverCloseDelay
        onTriggered: root.open = false
    }

    PanelWindow {
        WlrLayershell.namespace: "qs-solo-dashboard-strip"
        WlrLayershell.layer: WlrLayer.Top
        screen: root.screen
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        anchors.top: true
        implicitWidth: 400
        implicitHeight: 2

        // A handler directly in a window needs an item to cover it
        Item {
            anchors.fill: parent

            HoverHandler {
                id: stripHover
            }
        }
    }

    PanelWindow {
        id: panel

        WlrLayershell.namespace: "qs-solo-dashboard"
        WlrLayershell.layer: WlrLayer.Top
        screen: root.screen
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        visible: root.open || card.opacity > 0
        anchors.top: true
        implicitWidth: card.width
        implicitHeight: card.height + Theme.gap

        Item {
            anchors.fill: parent

            HoverHandler {
                id: panelHover
            }

            Rectangle {
                id: card

                y: root.open ? Theme.gap : Theme.gap - Theme.slide
                width: 860
                height: 470
                radius: Theme.radius
                color: Theme.base
                opacity: root.open ? 1 : 0

                Behavior on y {
                    Anim {}
                }
                Behavior on opacity {
                    Anim {}
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Theme.padding
                    spacing: Theme.padding

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacing

                        Repeater {
                            model: root.tabs

                            Rectangle {
                                id: tabButton

                                required property var modelData
                                required property int index
                                readonly property bool current: root.tab === index

                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                implicitHeight: 34
                                radius: Theme.radius
                                color: current ? Theme.accent : tabHover.hovered ? Theme.surface0 : Theme.mantle

                                Behavior on color {
                                    ColorAnim {}
                                }

                                Label {
                                    anchors.centerIn: parent
                                    text: `${tabButton.modelData[0]}  ${tabButton.modelData[1]}`
                                    color: tabButton.current ? Theme.crust : Theme.text
                                }

                                HoverHandler {
                                    id: tabHover

                                    cursorShape: Qt.PointingHandCursor
                                }
                                TapHandler {
                                    onTapped: root.tab = tabButton.index
                                }
                            }
                        }
                    }

                    // Only the open tab exists, which is what stops the polling
                    Loader {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        active: panel.visible
                        sourceComponent: [home, media, performance, feed][root.tab]
                    }

                    Component {
                        id: home

                        HomeTab {}
                    }
                    Component {
                        id: media

                        MediaTab {}
                    }
                    Component {
                        id: performance

                        PerformanceTab {}
                    }
                    Component {
                        id: feed

                        FeedTab {}
                    }
                }
            }
        }
    }
}
