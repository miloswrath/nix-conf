pragma Singleton

import Quickshell

// Window class (lower case) to Nerd Font glyph. Apps not listed here use their
// own desktop icon. Find a class with: hyprctl clients | grep class
Singleton {
    readonly property var glyphs: ({
            "kitty": "\u{f018d}",
            "terminalfilemanager": "\u{f024b}",
            "thunar": "\u{f024b}",
            "brave-browser": "\u{f059f}",
            "firefox": "\u{f059f}",
            "zen": "\u{f059f}",
            "tor browser": "\u{f059f}",
            "code": "\u{f0a1e}",
            "code-url-handler": "\u{f0a1e}",
            "cursor": "\u{f0a1e}",
            "spotify": "\u{f04c7}",
            "discord": "",
            "vesktop": "",
            "obsidian": "\u{f082e}",
            "org.telegram.desktop": "\u{f048a}",
            "signal": "\u{f0361}",
            "bitwarden": "\u{f099d}",
            "steam": "\u{f04d3}",
            "mpv": "\u{f0567}",
            "zoom": "\u{f0567}",
            "org.pwmt.zathura": "\u{f05da}",
            "com.github.johnfactotum.foliate": "\u{f05da}"
        })

    function glyph(windowClass: string): string {
        return glyphs[windowClass.toLowerCase()] ?? "";
    }

    function image(windowClass: string): string {
        const entry = DesktopEntries.heuristicLookup(windowClass);
        return Quickshell.iconPath(entry?.icon || windowClass.toLowerCase(), "application-x-executable");
    }
}
