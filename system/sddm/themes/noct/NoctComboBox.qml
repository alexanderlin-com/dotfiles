import QtQuick
import QtQuick.Controls.Basic

// Flat ComboBox. Its colors come from Main.qml, as c.
ComboBox {
    id: control

    required property QtObject c
    property string fontFamily: "Fira Code"

    implicitHeight: 32
    font.family: fontFamily
    font.pixelSize: 13

    delegate: ItemDelegate {
        id: item
        width: control.width
        height: 30
        text: control.textAt(index)
        highlighted: control.highlightedIndex === index

        contentItem: Text {
            text: item.text
            color: item.highlighted ? control.c.bg : control.c.fg
            font: control.font
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            leftPadding: 8
        }
        background: Rectangle {
            color: item.highlighted ? control.c.accent : "transparent"
        }
    }

    indicator: Text {
        x: control.width - width - 10
        y: (control.height - height) / 2
        text: "▾"
        color: control.c.dim
        font.pixelSize: 12
    }

    contentItem: Text {
        leftPadding: 10
        rightPadding: 28
        text: control.displayText
        font: control.font
        color: control.c.fg
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        color: control.c.bg
        border.color: (control.activeFocus || control.popup.visible) ? control.c.accent : control.c.line
        border.width: 1
        radius: 3
    }

    popup: Popup {
        y: control.height + 2
        width: control.width
        implicitHeight: Math.min(contentItem.implicitHeight + 2, 220)
        padding: 1

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
        }
        background: Rectangle {
            color: control.c.bg
            border.color: control.c.line
            border.width: 1
            radius: 3
        }
    }
}
