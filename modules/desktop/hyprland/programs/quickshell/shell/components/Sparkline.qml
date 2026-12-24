pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.config

// Line graph that scrolls steadily instead of stepping. The newest point starts
// just outside the right edge and slides in until the next one arrives.
Item {
    id: root

    property var values: []
    property int slots: 40
    // Time between two values
    property int interval: 2000
    // 0 scales to the highest value
    property real max: 0

    // Eased, so a new peak doesn't make the whole graph jump
    property real peak: max || Math.max(...values, 1)
    readonly property real step: width / (slots - 2)

    readonly property string line: {
        if (values.length < 2 || width <= 0)
            return "";
        const x = i => width + step - (values.length - 1 - i) * step;
        const y = v => height - 1 - Math.min(1, v / peak) * (height - 3);
        let path = `M ${x(0)} ${y(values[0])}`;
        for (let i = 1; i < values.length; i++) {
            const middle = (x(i - 1) + x(i)) / 2;
            path += ` C ${middle} ${y(values[i - 1])} ${middle} ${y(values[i])} ${x(i)} ${y(values[i])}`;
        }
        return path;
    }
    readonly property string area: line === "" ? "" : `${line} L ${width + step} ${height} L ${width + step - (values.length - 1) * step} ${height} Z`

    implicitHeight: 40
    clip: true

    Behavior on peak {
        Anim {
            duration: Theme.meterDuration
        }
    }

    onValuesChanged: {
        // The line just moved one step left, so continue from the same spot
        const from = Math.min(step, graph.x + step);
        scroll.stop();
        graph.x = from;
        scroll.from = from;
        scroll.start();
    }
    onStepChanged: {
        scroll.stop();
        graph.x = -step;
    }

    NumberAnimation {
        id: scroll

        target: graph
        property: "x"
        to: -root.step
        duration: root.interval
    }

    Shape {
        id: graph

        width: root.width + root.step
        height: root.height
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Qt.alpha(Theme.accent, 0.15)

            PathSvg {
                path: root.area
            }
        }

        ShapePath {
            strokeWidth: 2
            strokeColor: Theme.accent
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.line
            }
        }
    }
}
