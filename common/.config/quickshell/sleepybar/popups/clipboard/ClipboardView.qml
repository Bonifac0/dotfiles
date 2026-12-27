import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs
import qs.services
import qs.components

FocusScope {
    id: root

    property int screenW: 1920
    property int screenH: 1080
    readonly property int defaultW: Math.min(960, Math.max(680, Math.round(screenW * 0.62)))
    readonly property int defaultH: Math.min(620, Math.max(460, Math.round(screenH * 0.62)))
    readonly property int minW: 580
    readonly property int minH: 380

    property string query: ""
    property bool confirmClear: false
    property int selectedIndex: 0

    signal closeRequested

    readonly property var filtered: {
        const list = Clipboard.entries;
        const q = query.trim().toLowerCase();
        if (!q)
            return list;
        return list.filter(e => {
            if (e.isImage)
                return ("image " + e.ext + " " + e.dims + " " + e.size + " " + e.text).toLowerCase().includes(q);
            return e.text.toLowerCase().includes(q);
        });
    }

    readonly property var selectedEntry: {
        const list = filtered;
        const idx = selectedIndex;
        return (idx >= 0 && idx < list.length) ? list[idx] : null;
    }

    onFilteredChanged: {
        Qt.callLater(() => {
            if (filtered.length === 0)
                selectedIndex = -1;
            else if (selectedIndex < 0)
                selectedIndex = 0;
            else if (selectedIndex >= filtered.length)
                selectedIndex = filtered.length - 1;
            updateFullText();
        });
    }

    onSelectedIndexChanged: {
        Qt.callLater(() => {
            if (selectedIndex >= 0 && listView.count > selectedIndex)
                listView.positionViewAtIndex(selectedIndex, ListView.Contain);
            updateFullText();
        });
    }

    function updateFullText() {
        const e = selectedEntry;
        if (e && !e.isImage)
            Clipboard.loadFullText(e);
        else
            Clipboard.loadFullText(null);
    }

    function reset() {
        query = "";
        searchInput.text = "";
        confirmClear = false;
        selectedIndex = filtered.length > 0 ? 0 : -1;
        focusSearch();
    }

    function focusSearch() {
        searchInput.forceActiveFocus();
    }

    function moveSelection(delta) {
        if (filtered.length === 0)
            return;
        const next = Math.max(0, Math.min(filtered.length - 1, selectedIndex + delta));
        selectedIndex = next;
    }

    function acceptSelected() {
        const e = selectedEntry;
        if (!e)
            return;
        Clipboard.copy(e.id);
        closeRequested();
    }

    function deleteSelected() {
        const e = selectedEntry;
        if (!e)
            return;
        Clipboard.remove(e.id);
    }

    Timer {
        id: confirmResetTimer
        interval: 3000
        onTriggered: root.confirmClear = false
    }

    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            if (query.length > 0) {
                query = "";
                searchInput.text = "";
            } else {
                closeRequested();
            }
            event.accepted = true;
            return true;
        }
        if (event.key === Qt.Key_Down || ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_N)) {
            moveSelection(1);
            event.accepted = true;
            return true;
        }
        if (event.key === Qt.Key_Up || ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_P)) {
            moveSelection(-1);
            event.accepted = true;
            return true;
        }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            acceptSelected();
            event.accepted = true;
            return true;
        }
        if (event.key === Qt.Key_Delete && ((event.modifiers & (Qt.ShiftModifier | Qt.ControlModifier)) || query.length === 0)) {
            deleteSelected();
            event.accepted = true;
            return true;
        }
        return false;
    }

    Keys.onPressed: event => handleKey(event)

    Rectangle {
        anchors.fill: parent
        color: Theme.container
        radius: Theme.radiusXl

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Header: search bar + count + clear button
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    height: 38
                    radius: Theme.radiusMd
                    color: Theme.containerHigh
                    border.width: searchInput.activeFocus ? 1 : 0
                    border.color: Theme.primary

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        Text {
                            text: "󰍉"
                            font.family: Theme.iconFont
                            font.pixelSize: Theme.iconSize
                            color: Theme.fgMuted
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Search clipboard history… (type 'image' or 'png' for images)"
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                                color: Theme.fgMuted
                                visible: searchInput.text.length === 0
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            TextInput {
                                id: searchInput
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fg
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                                selectionColor: Theme.accent
                                selectedTextColor: Theme.accentFg
                                clip: true
                                onTextChanged: root.query = text
                                Keys.onPressed: event => root.handleKey(event)
                            }
                        }

                        Text {
                            text: root.filtered.length + (root.filtered.length === 1 ? " item" : " items")
                            font.family: Theme.font
                            font.pixelSize: Math.max(10, Theme.fontSize - 2)
                            color: Theme.fgMuted
                        }
                    }
                }

                // Clear history button (two-click confirm)
                Rectangle {
                    height: 38
                    implicitWidth: clearRow.implicitWidth + 22
                    radius: Theme.radiusMd
                    color: root.confirmClear ? Theme.urgent : (clearMouse.containsMouse ? Theme.hoverBg : Theme.containerHigh)
                    visible: Clipboard.entries.length > 0

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }

                    RowLayout {
                        id: clearRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "󰆴"
                            font.family: Theme.iconFont
                            font.pixelSize: Theme.iconSize
                            color: root.confirmClear ? Theme.urgentFg : Theme.fgMuted
                        }

                        Text {
                            text: root.confirmClear ? "Confirm?" : "Clear"
                            font.family: Theme.font
                            font.pixelSize: Math.max(11, Theme.fontSize - 1)
                            color: root.confirmClear ? Theme.urgentFg : Theme.fg
                        }
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.confirmClear) {
                                root.confirmClear = false;
                                confirmResetTimer.stop();
                                Clipboard.clearAll();
                            } else {
                                root.confirmClear = true;
                                confirmResetTimer.restart();
                            }
                            root.focusSearch();
                        }
                    }
                }
            }

            // Main two-pane body: entry list + preview panel
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // Left pane: scrollable history list
                Rectangle {
                    Layout.preferredWidth: Math.round(root.width * 0.44)
                    Layout.minimumWidth: 220
                    Layout.fillHeight: true
                    radius: Theme.radiusLg
                    color: Theme.surface
                    clip: true

                    ListView {
                        id: listView
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 4
                        model: root.filtered
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }

                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index

                            readonly property bool isSelected: index === root.selectedIndex
                            readonly property bool isImage: modelData.isImage
                            readonly property string imgUrl: isImage ? Clipboard.previewUrl(modelData) : ""

                            width: listView.width
                            height: isImage ? 62 : 44
                            radius: Theme.radiusMd
                            color: isSelected ? Theme.accent : (rowMouse.containsMouse ? Theme.hoverBg : "transparent")

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.selectedIndex = row.index;
                                    root.acceptSelected();
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 8
                                spacing: 10

                                // Thumbnail for images, glyph for text
                                Item {
                                    Layout.preferredWidth: row.isImage ? 64 : 20
                                    Layout.preferredHeight: row.isImage ? 46 : 20
                                    Layout.alignment: Qt.AlignVCenter

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.radiusSm
                                        color: Theme.containerHighest
                                        visible: row.isImage
                                        clip: true

                                        Image {
                                            anchors.fill: parent
                                            source: row.imgUrl
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                            cache: true
                                            smooth: true
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰋩"
                                            font.family: Theme.iconFont
                                            font.pixelSize: Theme.iconSize + 2
                                            color: Theme.fgMuted
                                            visible: !row.imgUrl
                                        }
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰈚"
                                        font.family: Theme.iconFont
                                        font.pixelSize: Theme.iconSize
                                        color: row.isSelected ? Theme.accentFg : Theme.fgMuted
                                        visible: !row.isImage
                                    }
                                }

                                // Label
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: row.isImage ? ("Image · " + row.modelData.ext.toUpperCase()) : row.modelData.text
                                        font.family: Theme.font
                                        font.pixelSize: Theme.fontSize
                                        font.weight: row.isImage ? Font.Medium : Font.Normal
                                        color: row.isSelected ? Theme.accentFg : Theme.fg
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        visible: row.isImage
                                        text: (row.modelData.dims ? row.modelData.dims + " · " : "") + row.modelData.size
                                        font.family: Theme.font
                                        font.pixelSize: Math.max(10, Theme.fontSize - 2)
                                        color: row.isSelected ? Qt.alpha(Theme.accentFg, 0.78) : Theme.fgMuted
                                        elide: Text.ElideRight
                                    }
                                }

                                // Delete button
                                Rectangle {
                                    width: 24
                                    height: 24
                                    radius: Theme.radiusSm
                                    color: delMouse.containsMouse ? Theme.urgent : "transparent"
                                    visible: row.isSelected || rowMouse.containsMouse

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰅖"
                                        font.family: Theme.iconFont
                                        font.pixelSize: Math.max(12, Theme.iconSize - 2)
                                        color: delMouse.containsMouse ? Theme.urgentFg : (row.isSelected ? Theme.accentFg : Theme.fgMuted)
                                    }

                                    MouseArea {
                                        id: delMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: mouse => {
                                            mouse.accepted = true;
                                            Clipboard.remove(row.modelData.id);
                                            root.focusSearch();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Empty state
                    Text {
                        anchors.centerIn: parent
                        visible: root.filtered.length === 0
                        text: Clipboard.loading ? "Loading…" : (Clipboard.error ? Clipboard.error : (root.query ? "No matches" : "Clipboard is empty"))
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        color: Theme.fgMuted
                    }
                }

                // Right pane: full preview
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radiusLg
                    color: Theme.surface
                    clip: true

                    // Image preview
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10
                        visible: root.selectedEntry !== null && root.selectedEntry.isImage

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            readonly property string fullUrl: root.selectedEntry ? Clipboard.previewUrl(root.selectedEntry) : ""

                            Image {
                                anchors.fill: parent
                                source: parent.fullUrl
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                cache: true
                                smooth: true
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !parent.fullUrl
                                text: "Decoding image…"
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                                color: Theme.fgMuted
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: root.selectedEntry && root.selectedEntry.isImage
                                    ? (root.selectedEntry.ext.toUpperCase()
                                        + (root.selectedEntry.dims ? " · " + root.selectedEntry.dims : "")
                                        + " · " + root.selectedEntry.size)
                                    : ""
                                font.family: Theme.font
                                font.pixelSize: Math.max(10, Theme.fontSize - 2)
                                color: Theme.fgMuted
                            }

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                height: 28
                                implicitWidth: copyImgLabel.implicitWidth + 20
                                radius: Theme.radiusSm
                                color: copyImgMouse.containsMouse ? Theme.primary : Theme.accent

                                Text {
                                    id: copyImgLabel
                                    anchors.centerIn: parent
                                    text: "Copy image"
                                    font.family: Theme.font
                                    font.pixelSize: Math.max(10, Theme.fontSize - 2)
                                    color: copyImgMouse.containsMouse ? Theme.surface : Theme.accentFg
                                }

                                MouseArea {
                                    id: copyImgMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.acceptSelected()
                                }
                            }
                        }
                    }

                    // Text preview
                    ScrollView {
                        anchors.fill: parent
                        anchors.margins: 14
                        visible: root.selectedEntry !== null && !root.selectedEntry.isImage
                        clip: true

                        TextEdit {
                            width: parent.width
                            text: (root.selectedEntry && !root.selectedEntry.isImage)
                                ? (Clipboard.selectedTextId === root.selectedEntry.id ? Clipboard.selectedTextFull : root.selectedEntry.text)
                                : ""
                            readOnly: true
                            selectByMouse: true
                            wrapMode: TextEdit.Wrap
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            color: Theme.fg
                            selectionColor: Theme.accent
                            selectedTextColor: Theme.accentFg
                        }
                    }

                    // No selection
                    Text {
                        anchors.centerIn: parent
                        visible: root.selectedEntry === null
                        text: "Select an item to preview"
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        color: Theme.fgMuted
                    }
                }
            }

            // Footer hints
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "↑↓ Navigate   Enter Copy   Ctrl+Del Delete   Esc Close"
                    font.family: Theme.font
                    font.pixelSize: Math.max(10, Theme.fontSize - 2)
                    color: Theme.fgMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "cliphist"
                    font.family: Theme.font
                    font.pixelSize: Math.max(10, Theme.fontSize - 2)
                    color: Qt.alpha(Theme.fgMuted, 0.7)
                }
            }
        }
    }
}
