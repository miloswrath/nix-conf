import QtQuick
import Quickshell.Io

// Google Calendar events of a range of days, for as long as this item exists.
// Reads the local copy through khal and stays empty until that is set up, see
// docs/feat/qs-solo/04-google-calendar.md
Item {
    id: root

    // YYYY-MM-DD
    property string first
    property int days: 1
    // One list per day, starting at `first`: [{ title, time, location }]
    property var byDay: []
    readonly property list<string> command: ["sh", "-c", 'command -v khal >/dev/null || exit 0; exec khal list --json title --json start-time --json location "$1" "$2"', "sh", first, `${days}d`]

    visible: false
    onCommandChanged: {
        byDay = [];
        poll.restart();
    }

    Timer {
        id: poll

        // The short first wait skips months that are only scrolled past
        interval: 150
        running: true
        onTriggered: {
            interval = 5 * 60000;
            khal.exec(root.command);
            restart();
        }
    }

    Process {
        id: khal

        stdout: StdioCollector {
            onStreamFinished: {
                // One JSON array per line, one line per day
                root.byDay = text.split("\n").filter(line => line.startsWith("[")).map(line => JSON.parse(line).map(event => ({
                                title: event.title,
                                // khal prints HH:mm, set in modules/programs/misc/google-calendar
                                time: event["start-time"] ? new Date(`2000-01-01T${event["start-time"]}`).toLocaleTimeString(Qt.locale(), Locale.ShortFormat) : "",
                                location: event.location
                            })));
            }
        }
    }
}
