import Quickshell.Io
import qs.services

// The Markdown note of one day. Each "- [ ]" line in it is a task.
FileView {
    id: root

    // YYYY-MM-DD
    property string day
    readonly property string content: text()
    // [{ line, done, title }]
    readonly property var tasks: content.split("\n").map((text, line) => {
        const match = text.match(/^\s*[-*+] \[([ xX])\] (.*\S)/);
        return match && {
            line,
            done: match[1] !== " ",
            title: match[2]
        };
    }).filter(task => task)

    function toggle(line: int): void {
        const lines = content.split("\n");
        lines[line] = lines[line].replace(/\[([ xX])\]/, (box, mark) => mark === " " ? "[x]" : "[ ]");
        setText(lines.join("\n"));
    }

    path: day !== "" ? `${Calendar.directory}/${day}.md` : ""
    blockLoading: true
    watchChanges: true
    // Most days have no note
    printErrors: false
    onFileChanged: reload()
}
