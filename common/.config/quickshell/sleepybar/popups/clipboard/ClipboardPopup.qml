import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs
import qs.services

// Clipboard history picker with full image previews.
// Follows the same FloatingWindow + Popouts pattern as CalendarPopup.qml:
// Hyprland's window rule in sleepyshell.lua matches class org.quickshell and title "Clipboard"
// to float and center it.
// Opened by `sleepyshell:toggle:clipboard` or `qs -c sleepyshell ipc call sleepybar toggle clipboard`.
Scope {
    id: root
    property string name: "clipboard"
    property bool open: false
    readonly property var bar: null

    Component.onCompleted: Popouts.register(name, root)
    Component.onDestruction: Popouts.unregister(name, root)

    onOpenChanged: {
        if (open) {
            const mon = Hyprland.focusedMonitor;
            const scr = Quickshell.screens.find(s => mon && s.name === mon.name) ?? Quickshell.screens[0];
            view.screenW = scr.width;
            view.screenH = scr.height;
            Popouts.opened(root);
            Clipboard.active = true;
            view.reset();
            raise.restart();
        } else {
            raise.stop();
            Clipboard.active = false;
            Popouts.closed(root);
        }
    }

    Timer {
        id: raise
        interval: 120
        onTriggered: {
            if (!root.open)
                return;
            view.focusSearch();
        }
    }

    FloatingWindow {
        id: win
        title: "Clipboard"
        visible: root.open
        color: Theme.container
        implicitWidth: view.defaultW
        implicitHeight: view.defaultH
        minimumSize: Qt.size(view.minW, view.minH)

        onVisibleChanged: {
            if (visible)
                view.focusSearch();
            else
                root.open = false;
        }

        ClipboardView {
            id: view
            width: win.width
            height: win.height
            onCloseRequested: root.open = false
        }
    }
}
