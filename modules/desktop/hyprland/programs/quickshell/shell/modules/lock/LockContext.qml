import QtQuick
import Quickshell
import Quickshell.Services.Pam
import qs.config

// Authentication shared by the lock surfaces on every monitor. Password and
// fingerprint are separate PAM services so that neither waits for the other.
Scope {
    id: root

    property string password: ""
    property string message: ""
    readonly property bool checking: passwordAuth.active
    readonly property bool fingerprintReady: fingerprintAuth.active && fingerprintAuth.message !== ""

    // Both are defined in ../../../default.nix
    property string passwordService: "qs-solo"
    property string fingerprintService: "qs-solo-fingerprint"

    property int fingerprintFailures: 0
    property real fingerprintStarted: 0

    // Authenticated, the cards are fading out
    property bool leaving: false

    signal unlocked

    function begin(): void {
        end();
        leaving = false;
        fingerprintFailures = 0;
        startFingerprint();
    }

    function end(): void {
        fingerprintRetry.stop();
        passwordAuth.abort();
        fingerprintAuth.abort();
        password = "";
        message = "";
    }

    function leave(): void {
        leaving = true;
        leaveTimer.start();
    }

    function startFingerprint(): void {
        fingerprintStarted = Date.now();
        fingerprintAuth.start();
    }

    function key(event: KeyEvent): void {
        if (checking || leaving)
            return;
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (password !== "") {
                message = "";
                passwordAuth.start();
            }
        } else if (event.key === Qt.Key_Escape || (event.modifiers & Qt.ControlModifier && [Qt.Key_U, Qt.Key_Backspace].includes(event.key))) {
            password = "";
        } else if (event.key === Qt.Key_Backspace) {
            password = [...password].slice(0, -1).join("");
        } else if (event.text !== "" && !/[\x00-\x1f\x7f]/.test(event.text)) {
            password += event.text;
            message = "";
        }
    }

    PamContext {
        id: passwordAuth

        config: root.passwordService

        onResponseRequiredChanged: {
            if (responseRequired) {
                respond(root.password);
                root.password = "";
            }
        }

        // Success is the only result that unlocks
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success)
                root.leave();
            else
                root.message = result === PamResult.Failed ? "Wrong password" : result === PamResult.MaxTries ? "Too many attempts" : "Could not check the password";
        }
    }

    PamContext {
        id: fingerprintAuth

        config: root.fingerprintService

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.leave();
                return;
            }
            // The reader gives up when nobody touches it, which is not a failure
            if (Date.now() - root.fingerprintStarted < 10000)
                root.fingerprintFailures++;
            if (root.fingerprintFailures < 5)
                fingerprintRetry.restart();
        }
    }

    Timer {
        id: leaveTimer

        interval: Theme.lockDuration
        onTriggered: root.unlocked()
    }

    Timer {
        id: fingerprintRetry

        interval: 1000
        onTriggered: root.startFingerprint()
    }
}
