import QtQuick
import QtQuick.Controls.Basic

// Dark, flat ComboBox in the Noct palette.
ComboBox {
    id: control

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
            color: item.highlighted ? "#0A0A0A" : "#EEFFFF"
            font: control.font
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            leftPadding: 8
        }
        background: Rectangle {
            color: item.highlighted ? "#CDB4FF" : "transparent"
        }
    }

    indicator: Text {
        x: control.width - width - 10
        y: (control.height - height) / 2
        text: "▾"
        color: "#7A7A9A"
        font.pixelSize: 12
    }

    contentItem: Text {
        leftPadding: 10
        rightPadding: 28
        text: control.displayText
        font: control.font
        color: "#EEFFFF"
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        color: "#0A0A0A"
        border.color: (control.activeFocus || control.popup.visible) ? "#CDB4FF" : "#3D3D6B"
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
            color: "#0A0A0A"
            border.color: "#3D3D6B"
            border.width: 1
            radius: 3
        }
    }
}
