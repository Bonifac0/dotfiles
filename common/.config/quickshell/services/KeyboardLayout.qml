pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Active keyboard layout, read from Hyprland (`hyprctl devices -j`) and updated on `activelayout` events.
// Clicking the bar indicator calls `nextLayout()` to cycle through the configured layouts.
Singleton {
    id: root

    property string mainKeyboard: ""
    property var layouts: []
    property int activeIndex: 0
    property string keymap: ""
    readonly property string shortName: {
        const code = root.layouts[root.activeIndex] ?? "";
        if (code !== "")
            return code.toUpperCase();
        return root.keymap.slice(0, 2).toUpperCase();
    }

    function refresh() {
        if (!query.running)
            query.running = true;
    }

    function nextLayout() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", root.mainKeyboard || "all", "next"]);
    }

    function applyDevices(jsonText) {
        try {
            const data = JSON.parse(jsonText);
            const kbs = data.keyboards ?? [];
            if (kbs.length === 0)
                return;
            const kb = kbs.find(k => k.main) ?? kbs[0];
            root.mainKeyboard = kb.name ?? "";
            root.layouts = String(kb.layout ?? "").split(",").map(s => s.trim()).filter(s => s !== "");
            root.activeIndex = kb.active_layout_index ?? 0;
            root.keymap = kb.active_keymap ?? "";
        } catch (e) {
            console.warn("KeyboardLayout: could not parse hyprctl devices: " + e);
        }
    }

    Process {
        id: query
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.applyDevices(text)
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "activelayout")
                root.refresh();
        }
    }
}
