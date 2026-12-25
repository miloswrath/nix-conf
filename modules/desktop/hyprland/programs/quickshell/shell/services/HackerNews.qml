pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property int users: 0
    property var stories: []
    property string error: ""
    property real fetchedAt: 0

    function refresh(): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE)
                return;
            try {
                root.stories = JSON.parse(request.responseText).hits.map(h => ({
                            title: h.title,
                            points: h.points,
                            comments: h.num_comments ?? 0,
                            discussion: `https://news.ycombinator.com/item?id=${h.objectID}`,
                            url: h.url || `https://news.ycombinator.com/item?id=${h.objectID}`
                        }));
                root.fetchedAt = Date.now();
                root.error = "";
            } catch (e) {
                root.error = "Could not load Hacker News";
            }
        };
        request.open("GET", "https://hn.algolia.com/api/v1/search?tags=front_page&hitsPerPage=30");
        request.send();
    }

    Timer {
        running: root.users > 0
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (Date.now() - root.fetchedAt > 15 * 60000)
                root.refresh();
        }
    }
}
