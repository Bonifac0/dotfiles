import QtQuick
import qs
import qs.components
import qs.services

// Active keyboard layout (e.g. US, CZ) on the right island; click to switch to the next layout.
BarButton {
    inset: true
    glyph: 0xF030C
    glyphFirst: true
    hpad: 6
    text: KeyboardLayout.shortName
    readonly property bool shown: KeyboardLayout.shortName !== ""
    onClicked: KeyboardLayout.nextLayout()
}
