import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

// Live download and upload speed on the right island (services/NetSpeed.qml).
RowLayout {
    id: root
    implicitHeight: Theme.buttonHeight
    spacing: Theme.gap

    TextMetrics {
        id: widest
        font.family: Theme.font
        font.pixelSize: Theme.barFontSize
        text: "999K/s"
    }

    Row {
        spacing: 2
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: Math.ceil(widest.width) + spacing + Math.max(Theme.iconCell, Theme.barIconSize + 4)

        Text {
            width: Math.ceil(widest.width)
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: NetSpeed.rxText
            font.family: Theme.font
            font.pixelSize: Theme.barFontSize
            color: Theme.fg
        }

        Glyph {
            cp: 0xF0045
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: Theme.iconNudge
            font.pixelSize: Theme.barIconSize
        }
    }

    Row {
        spacing: 2
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: Math.ceil(widest.width) + spacing + Math.max(Theme.iconCell, Theme.barIconSize + 4)

        Text {
            width: Math.ceil(widest.width)
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: NetSpeed.txText
            font.family: Theme.font
            font.pixelSize: Theme.barFontSize
            color: Theme.fg
        }

        Glyph {
            cp: 0xF005D
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: Theme.iconNudge
            font.pixelSize: Theme.barIconSize
        }
    }
}
