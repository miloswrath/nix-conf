pragma Singleton

import Quickshell

// Starts programs in their own systemd unit. As children of the shell they
// would be killed whenever the shell service stops or restarts.
Singleton {
    function run(command: var, workingDirectory: string): void {
        const dir = workingDirectory ? [`--working-directory=${workingDirectory}`] : [];
        Quickshell.execDetached(["systemd-run", "--user", "--quiet", "--collect", "--slice=app.slice", "--property=ExitType=cgroup", ...dir, "--", ...command]);
    }

    function terminal(command: var): void {
        run(["kitty", ...command], "");
    }

    function open(url: string): void {
        run(["xdg-open", url], "");
    }
}
