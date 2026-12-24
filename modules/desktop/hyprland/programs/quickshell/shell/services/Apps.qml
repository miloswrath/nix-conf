pragma Singleton

import Quickshell

Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values.filter(a => !a.noDisplay)

    // Higher is better, 0 means no match
    function score(text: string, query: string): real {
        const t = text.toLowerCase();
        if (t.startsWith(query))
            return 100;
        const at = t.indexOf(query);
        if (at > 0)
            return /[\s\-_.]/.test(t[at - 1]) ? 80 : 60;
        let from = 0;
        for (const c of query) {
            from = t.indexOf(c, from) + 1;
            if (from === 0)
                return 0;
        }
        return 20;
    }

    function search(input: string): var {
        const query = input.trim().toLowerCase();
        const uses = Store.launches;
        const ranked = [];
        for (const app of all) {
            // Loose letter matches only count for the name itself
            const other = Math.max(score(app.genericName, query), ...[...app.keywords].map(k => score(k, query)));
            const match = query === "" ? 1 : Math.max(score(app.name, query), other > 20 ? other / 2 : 0);
            if (match > 0)
                ranked.push({
                    app: app,
                    rank: match + Math.min(uses[app.id] ?? 0, 30) / 2
                });
        }
        return ranked.sort((a, b) => b.rank - a.rank || a.app.name.localeCompare(b.app.name)).map(r => r.app);
    }

    function launch(app: DesktopEntry): void {
        Store.launches = Object.assign({}, Store.launches, {
            [app.id]: (Store.launches[app.id] ?? 0) + 1
        });
        if (app.runInTerminal)
            Launch.terminal([...app.command]);
        else
            Launch.run([...app.command], app.workingDirectory);
    }
}
