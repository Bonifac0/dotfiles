import QtQuick
import Quickshell
import qs.components
import qs.services

// Clipboard history popup (cliphist + wl-copy, with image previews), or walker as a fallback.
// Both backends are optional: the button is left off the right island while neither is installed.
BarButton {
    inset: true
    glyph: 0xF014D
    readonly property bool hasCliphist: Deps.has("cliphist") && Deps.has("wl-copy")
    readonly property bool shown: hasCliphist || Deps.has("walker")
    onClicked: {
        if (hasCliphist)
            Popouts.toggle("clipboard");
        else
            Quickshell.execDetached(["walker", "-m", "clipboard"]);
    }
}
