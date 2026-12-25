import QtQuick

// Turns wheel events into whole notches. Touchpads and fine-grained wheels send
// many small deltas, which would otherwise each count as a full step.
QtObject {
    property real rest: 0

    function add(delta: real): int {
        if (delta * rest < 0)
            rest = 0;
        rest += delta;
        const steps = Math.trunc(rest / 120);
        rest -= steps * 120;
        return steps;
    }
}
