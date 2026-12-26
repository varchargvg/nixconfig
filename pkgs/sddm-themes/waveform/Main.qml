import QtQuick

Rectangle {
    id: root
    width: 1920; height: 1080
    color: "#000000"

    readonly property real u: height / 1080
    readonly property color ink: "#eeeeee"
    readonly property color dim: "#808080"
    readonly property color sig: failed ? "#ff6b6b" : "#f2c14e"
    readonly property string mono: "Maple Mono NF"
    property bool failed: false
    property int session: sessionModel.lastIndex
    property date now: new Date()

    function login() { sddm.login(user.text, pass.text, session) }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    // faint oscilloscope graticule
    Repeater {
        model: Math.ceil(root.width / (96 * root.u))
        Rectangle { x: index * 96 * root.u; width: 1; height: root.height; color: "#000000" }
    }
    Repeater {
        model: Math.ceil(root.height / (96 * root.u))
        Rectangle { y: index * 96 * root.u; height: 1; width: root.width; color: "#000000" }
    }

    Column {
        x: 192 * u; y: 150 * u
        Text { text: Qt.formatTime(root.now, "HH:mm"); color: ink; font.family: mono; font.pixelSize: 190 * u }
        Text { text: Qt.formatDate(root.now, "dddd, d MMMM"); color: dim; font.family: mono; font.pixelSize: 30 * u }
    }

    Column {
        x: 192 * u; y: 570 * u; spacing: 28 * u

        TextInput {
            id: user
            text: userModel.lastUser
            color: ink; font.family: mono; font.pixelSize: 36 * u
            KeyNavigation.tab: pass
            onAccepted: pass.forceActiveFocus()
        }

        Item {
            width: root.width - 384 * u; height: 110 * u

            Canvas {
                id: wave
                anchors.fill: parent
                onPaint: {
                    var c = getContext("2d"), step = 40 * root.u
                    var hi = 15 * root.u, lo = height - 15 * root.u, y = lo, x = 0
                    c.reset()
                    c.strokeStyle = root.sig
                    c.lineWidth = 4 * root.u
                    c.beginPath(); c.moveTo(0, y)
                    for (var i = 0; i < pass.text.length && x + step < width; i++) {
                        y = (y === lo) ? hi : lo
                        c.lineTo(x, y); x += step; c.lineTo(x, y)
                    }
                    c.lineTo(width, y); c.stroke()
                }
            }

            // invisible field; the waveform is its display
            TextInput {
                id: pass
                anchors.fill: parent
                echoMode: TextInput.Password
                opacity: 0
                focus: true
                KeyNavigation.tab: user
                onTextChanged: { if (text.length) root.failed = false; wave.requestPaint() }
                onAccepted: root.login()
            }
            MouseArea { anchors.fill: parent; onClicked: pass.forceActiveFocus() }
        }

        Text {
            text: root.failed ? "Wrong password. Try again."
                : keyboard.capsLock ? "Caps Lock is on"
                : "Type your password, then press Enter"
            color: root.failed || keyboard.capsLock ? root.sig : dim
            font.family: mono; font.pixelSize: 24 * u
        }
    }

    component Action: Text {
        signal used()
        color: area.containsMouse ? ink : dim
        font.family: mono; font.pixelSize: 24 * u
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.used() }
    }

    Repeater {
        id: names
        model: sessionModel
        Item { property string title: model.name }
    }
    Action {
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 192 * u; bottomMargin: 80 * u }
        text: names.count > 0 && names.itemAt(root.session) ? names.itemAt(root.session).title : ""
        onUsed: root.session = (root.session + 1) % names.count
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 192 * u; bottomMargin: 80 * u }
        spacing: 48 * u
        Action { text: "Suspend"; onUsed: sddm.suspend() }
        Action { text: "Restart"; onUsed: sddm.reboot() }
        Action { text: "Shut down"; onUsed: sddm.powerOff() }
    }

    Connections {
        target: sddm
        function onLoginFailed() { pass.text = ""; root.failed = true; wave.requestPaint(); pass.forceActiveFocus() }
    }
    onFailedChanged: wave.requestPaint()
    Component.onCompleted: pass.forceActiveFocus()
}
