import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Window
import QtMultimedia

// Noct SDDM theme. Palette: bg 0A0A0A, fg F0EBFF, line 2A2A3A, dim 7A7A9A,
// periwinkle A0C4FF (accent), cyan 38D0FF, pink FF8FAB.
Rectangle {
    id: root
    color: "#0A0A0A"

    readonly property string fontFamily: config.fontFamily || "Fira Code"
    readonly property string wantedScreen: config.primaryScreen || ""

    function screenExists(name) {
        var screens = Qt.application.screens
        for (var i = 0; i < screens.length; i++) {
            if (screens[i].name === name)
                return true
        }
        return false
    }

    // The login box only appears on one screen. If the configured name matches
    // nothing, fall back to Qt's primary screen so a login box always exists.
    readonly property bool isPrimary: {
        var screens = Qt.application.screens
        if (screens.length <= 1)
            return true
        if (wantedScreen !== "" && screenExists(wantedScreen))
            return Screen.name === wantedScreen
        return Screen.name === screens[0].name
    }

    property date now: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    function doLogin() {
        sddm.login(userBox.currentText, password.text, sessionBox.currentIndex)
    }

    function power(action) {
        if (action === "suspend")
            sddm.suspend()
        else if (action === "reboot")
            sddm.reboot()
        else if (action === "poweroff")
            sddm.powerOff()
    }

    // Background: still poster underneath, video on top (primary screen only).
    // If video playback fails, the poster stays visible.
    Image {
        anchors.fill: parent
        source: "assets/poster.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    Loader {
        anchors.fill: parent
        active: root.isPrimary
        sourceComponent: Item {
            MediaPlayer {
                id: player
                source: Qt.resolvedUrl("assets/background.mp4")
                loops: MediaPlayer.Infinite
                videoOutput: video
                Component.onCompleted: play()
            }
            VideoOutput {
                id: video
                anchors.fill: parent
                fillMode: VideoOutput.PreserveAspectCrop
                visible: player.playbackState === MediaPlayer.PlayingState
            }
        }
    }

    // Darken the whole screen a little, more on the left where the card sits.
    Rectangle {
        anchors.fill: parent
        color: "#0A0A0A"
        opacity: 0.25
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#E60A0A0A" }
            GradientStop { position: 0.55; color: "#000A0A0A" }
        }
    }

    Rectangle {
        id: card
        visible: root.isPrimary
        width: 360
        height: content.implicitHeight + 48
        x: Math.round(root.width * 0.07)
        anchors.verticalCenter: parent.verticalCenter
        color: "#D90A0A0A"
        border.color: "#2A2A3A"
        border.width: 1
        radius: 3

        ColumnLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 12

            Text {
                text: Qt.formatTime(root.now, "HH:mm")
                color: "#F0EBFF"
                font.family: root.fontFamily
                font.pixelSize: 56
            }
            Text {
                text: Qt.formatDate(root.now, "dddd, d MMMM")
                color: "#7A7A9A"
                font.family: root.fontFamily
                font.pixelSize: 13
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 6
                Layout.bottomMargin: 6
                height: 1
                color: "#2A2A3A"
            }

            NoctComboBox {
                id: userBox
                Layout.fillWidth: true
                fontFamily: root.fontFamily
                model: userModel
                textRole: "name"
                currentIndex: userModel.lastIndex
            }

            TextField {
                id: password
                Layout.fillWidth: true
                implicitHeight: 32
                leftPadding: 10
                rightPadding: 10
                echoMode: TextInput.Password
                passwordCharacter: "•"
                placeholderText: "password"
                placeholderTextColor: "#7A7A9A"
                color: "#F0EBFF"
                selectionColor: "#A0C4FF"
                selectedTextColor: "#0A0A0A"
                font.family: root.fontFamily
                font.pixelSize: 13
                background: Rectangle {
                    color: "#0A0A0A"
                    border.color: password.activeFocus ? "#A0C4FF" : "#2A2A3A"
                    border.width: 1
                    radius: 3
                }
                onAccepted: root.doLogin()
            }

            Text {
                id: errorText
                visible: text !== ""
                text: ""
                color: "#FF8FAB"
                font.family: root.fontFamily
                font.pixelSize: 12
            }

            NoctComboBox {
                id: sessionBox
                Layout.fillWidth: true
                fontFamily: root.fontFamily
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex
            }

            RowLayout {
                Layout.topMargin: 8
                spacing: 18

                Repeater {
                    model: [
                        { label: "suspend",  action: "suspend" },
                        { label: "reboot",   action: "reboot" },
                        { label: "shutdown", action: "poweroff" }
                    ]
                    delegate: Text {
                        text: modelData.label
                        color: area.containsMouse
                               ? (modelData.action === "poweroff" ? "#FF8FAB" : "#A0C4FF")
                               : "#7A7A9A"
                        font.family: root.fontFamily
                        font.pixelSize: 12

                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.power(modelData.action)
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "log in ›"
                    color: loginArea.containsMouse ? "#38D0FF" : "#A0C4FF"
                    font.family: root.fontFamily
                    font.pixelSize: 12

                    MouseArea {
                        id: loginArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.doLogin()
                    }
                }
            }
        }

        Component.onCompleted: password.forceActiveFocus()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorText.text = "login failed"
            password.text = ""
            password.forceActiveFocus()
        }
        function onLoginSucceeded() {
            errorText.text = ""
        }
    }
}
