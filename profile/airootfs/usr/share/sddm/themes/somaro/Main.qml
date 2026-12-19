// SoMaro OS 1.00.1 Early Access - SDDM login theme
// Dark glass panel, logo top, clock, avatar with glowing red ring, yellow focus line.
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: root
    width: 1920
    height: 1080

    property int sessionIndex: sessionModel.lastIndex
    property string currentUser: (typeof userModel !== "undefined" && userModel.count > 0 && userModel.lastUser) ? userModel.lastUser : "somaro"

    function doLogin() {
        if (passField.text.length === 0) return;
        errorText.text = "";
        sddm.login(root.currentUser, passField.text, root.sessionIndex);
    }

    Image {
        id: bg
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#9907070A" }
            GradientStop { position: 0.5; color: "#B307070A" }
            GradientStop { position: 1.0; color: "#F207070A" }
        }
    }

    // thin red line at the very top
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 3
        color: "#E11D2E"
    }

    // brand top center
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: root.height * 0.045
        spacing: 6

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "logo.png"
            width: 64; height: 64
            fillMode: Image.PreserveAspectFit
            sourceSize.width: 128; sourceSize.height: 128
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "SoMaro OS"
            color: "#F5F5F2"
            font.family: "Montserrat"
            font.pixelSize: 26
            font.bold: true
            font.letterSpacing: 5
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "1.00.1  EARLY ACCESS"
            color: "#FFD60A"
            font.family: "JetBrains Mono"
            font.pixelSize: 11
            font.letterSpacing: 3
        }
    }

    // dark glass login card
    Rectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.height * 0.09
        width: 440
        height: 430
        radius: 16
        color: "#D90B0B10"
        border.color: "#3A3A46"
        border.width: 1

        // subtle top highlight
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: "#55FFD60A"
            radius: 1
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 24
            spacing: 6

            Text {
                id: clockText
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#FFFFFF"
                font.family: "Montserrat"
                font.pixelSize: 64
                font.bold: true
                text: Qt.formatTime(new Date(), "HH:mm")
            }
            Text {
                id: dateText
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#9A9AA3"
                font.family: "Inter"
                font.pixelSize: 15
                text: Qt.formatDate(new Date(), "dddd, d MMMM yyyy")
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                clockText.text = Qt.formatTime(new Date(), "HH:mm");
                dateText.text = Qt.formatDate(new Date(), "dddd, d MMMM yyyy");
            }
        }

        // avatar with glowing red ring
        Item {
            id: avatar
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 150
            width: 104; height: 104

            Rectangle {
                anchors.centerIn: parent
                width: 118; height: 118
                radius: 59
                color: "transparent"
                border.color: "#55E11D2E"
                border.width: 3
            }
            Rectangle {
                anchors.centerIn: parent
                width: 104; height: 104
                radius: 52
                color: "transparent"
                border.color: "#E11D2E"
                border.width: 3
            }
            Rectangle {
                anchors.centerIn: parent
                width: 92; height: 92
                radius: 46
                color: "#12121A"
                Text {
                    anchors.centerIn: parent
                    text: root.currentUser.length > 0 ? root.currentUser.charAt(0).toUpperCase() : "S"
                    color: "#F5F5F2"
                    font.family: "Montserrat"
                    font.pixelSize: 36
                    font.bold: true
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: avatar.bottom
            anchors.topMargin: 10
            text: root.currentUser
            color: "#F5F5F2"
            font.family: "Montserrat"
            font.pixelSize: 17
            font.weight: Font.DemiBold
            font.letterSpacing: 1
        }

        TextField {
            id: passField
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: avatar.bottom
            anchors.topMargin: 150
            width: 320; height: 46
            placeholderText: qsTr("Password")
            placeholderTextColor: "#6A6A75"
            echoMode: TextInput.Password
            color: "#F5F5F2"
            font.family: "JetBrains Mono"
            font.pixelSize: 15
            selectByMouse: true
            horizontalAlignment: TextInput.AlignHCenter
            background: Rectangle {
                color: "#101017"
                radius: 10
                border.width: passField.activeFocus ? 2 : 1
                border.color: passField.activeFocus ? "#FFD60A" : "#2A2A33"
            }
            onAccepted: root.doLogin()
        }

        Text {
            id: errorText
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: passField.bottom
            anchors.topMargin: 8
            color: "#FF2D3F"
            font.family: "Inter"
            font.pixelSize: 12
            text: ""
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            text: "HYPRLAND SESSION"
            color: "#6A6A75"
            font.family: "JetBrains Mono"
            font.pixelSize: 10
            font.letterSpacing: 2
        }
    }

    // icon power buttons bottom right
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 36
        anchors.bottomMargin: 30
        spacing: 12

        Rectangle {
            width: 46; height: 46; radius: 23
            color: "#CC0B0B10"
            border.color: rebootArea.containsMouse ? "#FFD60A" : "#3A3A46"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "\u21BB"
                color: "#F5F5F2"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 20
            }
            MouseArea {
                id: rebootArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        Rectangle {
            width: 46; height: 46; radius: 23
            color: "#CC0B0B10"
            border.color: powerArea.containsMouse ? "#E11D2E" : "#3A3A46"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "\u23FB"
                color: "#F5F5F2"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 20
            }
            MouseArea {
                id: powerArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }
    }

    // footer left
    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 36
        anchors.bottomMargin: 40
        text: "SOMARO OS 1.00.1  |  CYBER RED · DEEP BLACK · ELECTRIC YELLOW"
        color: "#6A6A75"
        font.family: "JetBrains Mono"
        font.pixelSize: 10
        font.letterSpacing: 1.5
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorText.text = qsTr("Wrong password. Try again.");
            passField.text = "";
            passField.forceActiveFocus();
        }
        function onLoginSucceeded() {
            errorText.text = "";
        }
    }

    Component.onCompleted: passField.forceActiveFocus()
}
