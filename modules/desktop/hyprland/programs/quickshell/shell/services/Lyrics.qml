pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Synced lyrics from LRCLIB, looked up only while the media tab is open.
// Sends the artist and track name. Results are cached in ~/.cache/qs-solo.
Singleton {
    id: root

    property int users: 0
    readonly property var player: Players.active
    readonly property string track: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string key: users > 0 && track !== "" && artist !== "" ? Qt.md5(`${artist}\n${track}`) : ""

    // [{ time, text }]
    property var lines: []
    property string status: ""

    function show(lrc: string): void {
        const out = [];
        for (const line of lrc.split("\n")) {
            const text = line.replace(/\[[^\]]*\]/g, "").trim();
            for (const stamp of line.match(/\[\d+:\d+(\.\d+)?\]/g) ?? []) {
                const [minutes, seconds] = stamp.slice(1, -1).split(":").map(Number);
                out.push({
                    time: minutes * 60 + seconds,
                    text
                });
            }
        }
        lines = out.sort((a, b) => a.time - b.time);
        status = out.length > 0 ? "" : "No synced lyrics";
    }

    function get(url: string, wanted: string, done: var): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            // Ignore answers for a track that is no longer playing
            if (request.readyState !== XMLHttpRequest.DONE || wanted !== root.key)
                return;
            let body = null;
            try {
                body = JSON.parse(request.responseText);
            } catch (e) {}
            done(request.status, body);
        };
        request.open("GET", url);
        request.send();
    }

    function fetch(): void {
        const wanted = key;
        const query = `artist_name=${encodeURIComponent(artist)}&track_name=${encodeURIComponent(track)}`;
        get(`https://lrclib.net/api/get?${query}`, wanted, (code, body) => {
            if (code === 200 && body?.syncedLyrics) {
                save(body.syncedLyrics);
            } else if (code === 200 || code === 404) {
                get(`https://lrclib.net/api/search?${query}`, wanted, (searchCode, list) => {
                    if (searchCode === 200 && Array.isArray(list))
                        save(list.find(l => l.syncedLyrics)?.syncedLyrics ?? "");
                    else
                        status = "Could not load lyrics";
                });
            } else {
                status = "Could not load lyrics";
            }
        });
    }

    function save(lrc: string): void {
        show(lrc);
        cache.setText(lrc || "\n");
    }

    onKeyChanged: {
        lines = [];
        status = key !== "" ? "Loading..." : "";
    }

    FileView {
        id: cache

        path: root.key !== "" ? `${Quickshell.env("HOME")}/.cache/qs-solo/lyrics/${root.key}.lrc` : ""
        printErrors: false
        onLoaded: root.show(text())
        onLoadFailed: {
            if (root.key !== "")
                root.fetch();
        }
    }
}
