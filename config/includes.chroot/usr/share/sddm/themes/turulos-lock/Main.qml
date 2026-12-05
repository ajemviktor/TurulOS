import QtQuick 2.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#05070c"

    property date currentTime: new Date()
    property bool showHint: false
    property string statusMessage: ""
    property bool isError: false
    property int sessionIdx: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    readonly property var huDays: ["vas", "hé", "ke", "sze", "csü", "pé", "szo"]
    readonly property var huMonths: ["jan.", "feb.", "márc.", "ápr.", "máj.", "jún.", "júl.", "aug.", "szept.", "okt.", "nov.", "dec."]

    function formatHuDate(d) {
        return huDays[d.getDay()] + ", " + huMonths[d.getMonth()] + " " + d.getDate() + "."
    }

    function formatTime(d) {
        var h = d.getHours()
        var m = d.getMinutes()
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m
    }

    function activeUsername() {
        if (userList.currentItem && userList.currentItem.uName !== "")
            return userList.currentItem.uName
        if (userModel.lastUser && userModel.lastUser !== "")
            return userModel.lastUser
        return "user"
    }

    function activeDisplayName() {
        if (userList.currentItem && userList.currentItem.uReal !== "")
            return userList.currentItem.uReal
        if (userList.currentItem && userList.currentItem.uName !== "")
            return userList.currentItem.uName
        return "TurulOS"
    }

    function doLogin() {
        isError = false
        statusMessage = ""
        sddm.login(activeUsername(), passwordInput.text, sessionIdx)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    ListView {
        id: userList
        visible: false
        width: 1
        height: 1
        model: userModel
        currentIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
        delegate: Item {
            property string uName: name ? name : ""
            property string uReal: realName ? realName : ""
            property string uIcon: icon ? icon : ""
        }
    }

    ListView {
        id: sessionList
        visible: false
        width: 1
        height: 1
        model: sessionModel
        currentIndex: root.sessionIdx
        delegate: Item {
            property string sName: name ? name : "XFCE"
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.isError = true
            root.statusMessage = "Hibás jelszó, próbáld újra"
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
            shakeAnim.restart()
        }
        function onLoginSucceeded() {
            root.isError = false
            root.statusMessage = ""
        }
        function onInformationMessage(message) {
            root.statusMessage = message
        }
    }

    // Obsidian wallpaper background
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background ? config.background : "turulos-obsidian.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Subtle top & bottom gradient vignettes for legibility without obscuring wallpaper
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.round(parent.height * 0.34)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#5504060b" }
            GradientStop { position: 1.0; color: "#0004060b" }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.round(parent.height * 0.34)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0004060b" }
            GradientStop { position: 1.0; color: "#8804060b" }
        }
    }

    // Top-right minimal macOS-like status/power cluster
    Row {
        id: topControls
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 16
        anchors.rightMargin: 22
        spacing: 10

        // Keyboard layout / HU badge
        Rectangle {
            height: 26
            width: kbText.implicitWidth + 18
            radius: 13
            color: kbMouse.containsMouse ? "#38ffffff" : "#1effffff"
            border.color: "#22ffffff"
            border.width: 1

            Text {
                id: kbText
                anchors.centerIn: parent
                text: keyboard && keyboard.layouts && keyboard.currentLayout < keyboard.layouts.length
                      ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase()
                      : "HU"
                color: "#f1f5f9"
                font.family: config.font || "Inter"
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
            MouseArea {
                id: kbMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (keyboard && keyboard.layouts && keyboard.layouts.length > 1) {
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
                    }
                }
            }
        }

        // Session switcher pill
        Rectangle {
            height: 26
            width: sessText.implicitWidth + 18
            radius: 13
            color: sessMouse.containsMouse ? "#38ffffff" : "#1effffff"
            border.color: "#22ffffff"
            border.width: 1
            visible: sessionList.count > 0

            Text {
                id: sessText
                anchors.centerIn: parent
                text: sessionList.currentItem ? sessionList.currentItem.sName : "XFCE"
                color: "#e2e8f0"
                font.family: config.font || "Inter"
                font.pixelSize: 11
                font.weight: Font.Medium
            }
            MouseArea {
                id: sessMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (sessionList.count > 1) {
                        root.sessionIdx = (root.sessionIdx + 1) % sessionList.count
                    }
                }
            }
        }

        // Reboot button
        Rectangle {
            width: 26
            height: 26
            radius: 13
            color: rebootMouse.containsMouse ? "#38ffffff" : "#1effffff"
            border.color: "#22ffffff"
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "↻"
                color: "#f1f5f9"
                font.pixelSize: 14
                font.weight: Font.Bold
            }
            MouseArea {
                id: rebootMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        // Poweroff button
        Rectangle {
            width: 26
            height: 26
            radius: 13
            color: powerMouse.containsMouse ? "#55ef4444" : "#1effffff"
            border.color: powerMouse.containsMouse ? "#88ef4444" : "#22ffffff"
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "⏻"
                color: "#f8fafc"
                font.pixelSize: 12
                font.weight: Font.Bold
            }
            MouseArea {
                id: powerMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }
    }

    // Top-center macOS lockscreen date + giant frosted clock
    Column {
        id: clockBlock
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: Math.max(48, Math.round(parent.height * 0.085))
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.formatHuDate(root.currentTime)
            color: "#eef2ff"
            opacity: 0.88
            font.family: config.font || "Inter"
            font.pixelSize: Math.max(18, Math.round(root.height * 0.023))
            font.weight: Font.DemiBold
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.formatTime(root.currentTime)
            color: "#f8fafc"
            opacity: 0.86
            font.family: config.font || "Inter"
            font.pixelSize: Math.max(76, Math.round(root.height * 0.115))
            font.weight: Font.Bold
        }
    }

    // Bottom-center circular avatar, name, frosted pill password box
    Column {
        id: loginColumn
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: Math.max(42, Math.round(parent.height * 0.075))
        spacing: 10

        // Circular user avatar (TurulOS emblem)
        Rectangle {
            id: avatarFrame
            anchors.horizontalCenter: parent.horizontalCenter
            width: 60
            height: 60
            radius: 30
            color: "#cc0b1120"
            border.color: avatarMouse.containsMouse ? "#9938bdf8" : "#55ffffff"
            border.width: 1.5

            Image {
                anchors.centerIn: parent
                width: 40
                height: 40
                source: config.avatar ? config.avatar : "turulos-logo.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            MouseArea {
                id: avatarMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: userList.count > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (userList.count > 1) {
                        userList.currentIndex = (userList.currentIndex + 1) % userList.count
                        passwordInput.forceActiveFocus()
                    }
                }
            }
        }

        // User display name
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.activeDisplayName()
            color: "#f8fafc"
            font.family: config.font || "Inter"
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }

        // Frosted pill password bar + ? help circle
        Row {
            id: inputRow
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: inputRow; property: "anchors.horizontalCenterOffset"; from: 0; to: -9; duration: 45 }
                NumberAnimation { target: inputRow; property: "anchors.horizontalCenterOffset"; to: 9; duration: 45 }
                NumberAnimation { target: inputRow; property: "anchors.horizontalCenterOffset"; to: -6; duration: 45 }
                NumberAnimation { target: inputRow; property: "anchors.horizontalCenterOffset"; to: 0; duration: 45 }
            }

            Item { width: 24; height: 24 } // balance symmetry with right-side ? icon

            Rectangle {
                id: passwordBox
                width: 214
                height: 34
                radius: 17
                color: "#4494a3b8"
                border.color: passwordInput.activeFocus ? "#88ffffff" : "#44ffffff"
                border.width: 1

                TextInput {
                    id: passwordInput
                    anchors.left: parent.left
                    anchors.right: submitCircle.visible ? submitCircle.left : parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 16
                    anchors.rightMargin: submitCircle.visible ? 6 : 16
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: "#ffffff"
                    selectionColor: "#38bdf8"
                    font.family: config.font || "Inter"
                    font.pixelSize: 13
                    horizontalAlignment: text.length === 0 ? TextInput.AlignHCenter : TextInput.AlignLeft
                    focus: true
                    clip: true

                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: "Jelszó megadása"
                        color: "#ccffffff"
                        font.family: config.font || "Inter"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        visible: passwordInput.text.length === 0
                    }
                }

                Rectangle {
                    id: submitCircle
                    anchors.right: parent.right
                    anchors.rightMargin: 5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: 12
                    visible: passwordInput.text.length > 0
                    color: submitMouse.containsMouse ? "#55ffffff" : "#30ffffff"

                    Text {
                        anchors.centerIn: parent
                        text: "→"
                        color: "#ffffff"
                        font.pixelSize: 13
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: submitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.doLogin()
                    }
                }
            }

            // macOS-style ? hint circle
            Rectangle {
                width: 24
                height: 24
                radius: 12
                anchors.verticalCenter: parent.verticalCenter
                color: hintMouse.containsMouse || root.showHint ? "#44ffffff" : "#1cffffff"
                border.color: "#55ffffff"
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "?"
                    color: "#f1f5f9"
                    font.family: config.font || "Inter"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: hintMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.showHint = !root.showHint
                        passwordInput.forceActiveFocus()
                    }
                }
            }
        }

        // Caption / Error / Hint below pill
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.statusMessage !== ""
                  ? root.statusMessage
                  : (root.showHint
                     ? "Felhasználó: " + root.activeUsername() + "  •  Live jelszó: live"
                     : "A bejelentkezéshez adja meg a jelszót")
            color: root.isError ? "#fca5a5" : (root.showHint ? "#7dd3fc" : "#cbd5e1")
            opacity: root.isError || root.showHint ? 0.95 : 0.78
            font.family: config.font || "Inter"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Component.onCompleted: {
        passwordInput.forceActiveFocus()
    }
}
