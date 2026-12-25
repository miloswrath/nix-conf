import QtQuick
import QtQuick.Controls.Basic
import qs.config

// Plain text editor that colours Markdown. QML has no syntax highlighter, so the
// text itself is invisible and a coloured copy lies on top. The font is monospace
// and only colour and weight change, which keeps both in the same place.
TextArea {
    id: root

    function escapeHtml(text: string): string {
        return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function span(text: string, color: color, style: string): string {
        return `<span style="color:${color};${style ?? ""}">${text}</span>`;
    }

    function inline(text: string): string {
        return escapeHtml(text).replace(/(`[^`]+`)|(\*\*[^*]+\*\*)|(~~[^~]+~~)|(\[[^\]]+\]\([^)]+\)|https?:\/\/[^\s)]+)/g, (match, code, bold, strike) => code ? span(match, Theme.green, "") : bold ? span(match, Theme.text, "font-weight:bold") : strike ? span(match, Theme.overlay0, "text-decoration:line-through") : span(match, Theme.accent, ""));
    }

    function highlight(markdown: string): string {
        let fenced = false;
        const lines = markdown.split("\n").map(line => {
            const fence = /^\s*```/.test(line);
            if (fence)
                fenced = !fenced;
            if (fence || fenced)
                return span(escapeHtml(line), Theme.green, "");
            if (/^#{1,6} /.test(line))
                return span(escapeHtml(line), Theme.accent, "font-weight:bold");
            if (/^\s*(>|(-{3,}|\*{3,})\s*$)/.test(line))
                return span(escapeHtml(line), Theme.overlay0, "");
            const [, marker, box, rest] = line.match(/^(\s*(?:[-*+]|\d+[.)]) )?(\[[ xX]\] )?(.*)$/);
            if (marker && box && box[1] !== " ")
                return span(escapeHtml(marker + box), Theme.overlay0, "") + span(escapeHtml(rest), Theme.overlay0, "text-decoration:line-through");
            return span(escapeHtml((marker ?? "") + (box ?? "")), Theme.accent, "") + inline(rest);
        });
        return lines.map(line => `<p style="margin:0;white-space:pre-wrap">${line || "<br>"}</p>`).join("");
    }

    // Start and text of the line around a position
    function lineAt(position: int): var {
        const start = text.lastIndexOf("\n", position - 1) + 1;
        const end = text.indexOf("\n", position);
        return {
            start,
            text: text.slice(start, end < 0 ? text.length : end)
        };
    }

    function toggleTask(position: int): void {
        const line = lineAt(position);
        const match = line.text.match(/^(\s*[-*+] \[)([ xX])\]/);
        if (!match)
            return;
        const cursor = cursorPosition;
        const mark = line.start + match[1].length;
        insert(mark + 1, match[2] === " " ? "x" : " ");
        remove(mark, mark + 1);
        cursorPosition = cursor;
    }

    // Enter continues a list, and ends it on an empty item
    function continueList(): bool {
        const line = lineAt(cursorPosition);
        const match = line.text.match(/^(\s*[-*+] )(\[[ xX]\] )?/);
        if (!match || selectedText !== "" || cursorPosition < line.start + match[0].length)
            return false;
        if (line.text === match[0])
            remove(line.start, cursorPosition);
        else
            insert(cursorPosition, `\n${match[1]}${match[2] ? "[ ] " : ""}`);
        return true;
    }

    padding: 0
    background: null
    color: "transparent"
    selectionColor: Theme.surface1
    selectedTextColor: "transparent"
    selectByMouse: true
    textFormat: TextEdit.PlainText
    wrapMode: TextEdit.Wrap
    font.family: Theme.font
    font.pixelSize: Theme.fontNormal

    cursorDelegate: Rectangle {
        visible: root.activeFocus
        width: 2
        color: Theme.accent
    }

    Keys.onPressed: event => {
        const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
        if (enter && event.modifiers & Qt.ControlModifier) {
            toggleTask(cursorPosition);
            event.accepted = true;
        } else if (enter && event.modifiers === Qt.NoModifier) {
            event.accepted = continueList();
        } else if (event.key === Qt.Key_Tab) {
            insert(lineAt(cursorPosition).start, "  ");
            event.accepted = true;
        }
    }

    TextEdit {
        width: root.width
        enabled: false
        readOnly: true
        textFormat: TextEdit.RichText
        wrapMode: root.wrapMode
        font: root.font
        color: Theme.text
        text: root.highlight(root.text)
    }

    // Clicking a checkbox ticks it
    TapHandler {
        onTapped: point => {
            const position = root.positionAt(point.position.x, point.position.y);
            const line = root.lineAt(position);
            const box = line.text.match(/^\s*[-*+] \[[ xX]\]/);
            if (box && position >= line.start + box[0].length - 3 && position < line.start + box[0].length)
                root.toggleTask(position);
        }
    }
}
