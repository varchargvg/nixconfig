import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

Scope {
    id: root

    // illogical-impulse "Hug" layout x Nothing palette (#AARRGGBB for alpha)
    readonly property int barHeight: 32
    readonly property int cornerRadius: 14
    readonly property bool useCornerScoops: true

    readonly property color bgBar: "#e80c0c0c"
    readonly property color bgPill: "#1a1a1a"
    readonly property color bgWsOcc: "#2d2d2d"
    readonly property color bgHover: "#282828"
    readonly property color fgPrimary: "#f0f0f0"
    readonly property color fgSecondary: "#c8c8c8"
    readonly property color fgMuted: "#6c6c6c"
    readonly property color wsDotEmpty: "#525252"
    readonly property color fgOnLight: "#0a0a0a"
    readonly property color accentRed: "#D71921"
    readonly property color accentGreen: "#30d158"
    readonly property color bgRedTint: "#28D71921"

    // Set to root.accentRed / root.fgPrimary for a red active workspace pill
    readonly property color activeWsBg: root.fgPrimary
    readonly property color activeWsFg: root.fgOnLight

    readonly property string fontText: "Noto Sans"
    readonly property string fontIcon: "Material Symbols Rounded"

    property int vol: 0
    property bool muted: false
    property int bri: 0
    property bool hasBri: false
    property string wifiState: "disconnected"
    property string btState: "off"
    property int batPct: 0
    property string batState: "none"
    property int notifCount: 0
    property int cpuPct: 0
    property int ramPct: 0
    property int swapPct: 0
    property bool hasSwap: false
    property bool mediaPlaying: false
    property string mediaText: ""

    readonly property int activeWsId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
    readonly property var activeWin: ToplevelManager.activeToplevel
    readonly property string winClass: (activeWin && activeWin.appId)
        ? activeWin.appId
        : "workspace " + (root.activeWsId > 0 ? root.activeWsId : "")
    readonly property string winTitle: (activeWin && activeWin.title)
        ? activeWin.title
        : "Desktop"

    readonly property var wsState: {
        const vals = Hyprland.workspaces.values;
        const occ = {};
        const urg = {};
        const ids = {};
        for (let w = 1; w <= 5; w++) ids[w] = true;
        if (vals) {
            for (let i = 0; i < vals.length; i++) {
                const ws = vals[i];
                if (ws && ws.id > 0) {
                    ids[ws.id] = true;
                    occ[ws.id] = true;
                    if (ws.urgent === true) urg[ws.id] = true;
                }
            }
        }
        if (root.activeWsId > 0) {
            ids[root.activeWsId] = true;
            occ[root.activeWsId] = true;
        }
        const keys = Object.keys(ids).map(k => parseInt(k, 10)).sort((a, b) => a - b);
        const items = [];
        let activeIdx = -1;
        for (let j = 0; j < keys.length; j++) {
            const id = keys[j];
            if (id === root.activeWsId) activeIdx = j;
            items.push({ id: id, occupied: occ[id] === true, urgent: urg[id] === true });
        }
        return { items: items, activeIdx: activeIdx };
    }

    function wifiIcon() {
        if (wifiState === "ethernet") return "settings_ethernet";
        if (wifiState === "connected") return "wifi";
        return "wifi_off";
    }

    function btIcon() {
        if (btState === "connected") return "bluetooth_connected";
        if (btState === "on") return "bluetooth";
        return "bluetooth_disabled";
    }

    function volIcon() {
        if (muted || vol <= 0) return "volume_off";
        if (vol < 35) return "volume_mute";
        if (vol < 70) return "volume_down";
        return "volume_up";
    }

    function briIcon() {
        if (bri < 35) return "brightness_low";
        if (bri < 70) return "brightness_medium";
        return "brightness_high";
    }

    function refreshSoon() {
        pollDebounce.restart();
    }

    component RingGauge: Canvas {
        property real pct: 0
        property color trackColor: "#333333"
        property color fillColor: "#e6e6e6"
        width: 14
        height: 14
        onPctChanged: requestPaint()
        onFillColorChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const cx = width / 2;
            const cy = height / 2;
            const r = Math.min(width, height) / 2 - 1.8;
            ctx.lineWidth = 2.0;
            ctx.lineCap = "round";
            ctx.beginPath();
            ctx.strokeStyle = trackColor;
            ctx.arc(cx, cy, r, 0, Math.PI * 2, false);
            ctx.stroke();
            const frac = Math.max(0, Math.min(1, pct / 100));
            if (frac > 0.01) {
                ctx.beginPath();
                ctx.strokeStyle = fillColor;
                ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * frac, false);
                ctx.stroke();
            }
        }
    }

    component BatLabel: Row {
        property color inkColor: "#f0f0f0"
        property bool charging: false
        property int pct: 0
        spacing: 0

        Text {
            visible: charging
            anchors.verticalCenter: parent.verticalCenter
            text: "bolt"
            font.family: root.fontIcon
            font.pixelSize: 11
            color: inkColor
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String(pct)
            font.family: root.fontText
            font.pixelSize: 10
            font.weight: Font.Bold
            color: inkColor
        }
    }

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    Process {
        id: statusProc
        command: ["sh", Quickshell.shellPath("status.sh")]
        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split("|");
                if (parts.length < 14) return;
                root.vol = parseInt(parts[0], 10) || 0;
                root.muted = parts[1] === "1";
                root.bri = parseInt(parts[2], 10) || 0;
                root.hasBri = parts[3] === "1";
                root.wifiState = parts[4];
                root.btState = parts[5];
                root.batPct = parseInt(parts[6], 10) || 0;
                root.batState = parts[7];
                root.notifCount = parseInt(parts[8], 10) || 0;
                root.cpuPct = parseInt(parts[9], 10) || 0;
                root.ramPct = parseInt(parts[10], 10) || 0;
                root.swapPct = parseInt(parts[11], 10) || 0;
                root.hasSwap = parts[12] === "1";
                const rawMedia = parts.slice(13).join("|");
                const sep = rawMedia.indexOf("~");
                if (sep !== -1) {
                    root.mediaPlaying = rawMedia.slice(0, sep) === "Playing";
                    root.mediaText = rawMedia.slice(sep + 1).trim();
                } else {
                    root.mediaPlaying = false;
                    root.mediaText = "";
                }
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!statusProc.running) statusProc.running = true
    }

    Timer {
        id: pollDebounce
        interval: 150
        repeat: false
        onTriggered: if (!statusProc.running) statusProc.running = true
    }

    Process {
        id: caffeineProc
        command: ["systemd-inhibit", "--what=idle", "--who=quickshell-bar", "--why=Caffeine", "sleep", "infinity"]
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: root.barHeight + (root.useCornerScoops ? root.cornerRadius : 0)
            exclusiveZone: root.barHeight
            color: "transparent"
            mask: Region { item: barFrame }

            Rectangle {
                id: barFrame
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                height: root.barHeight
                color: root.bgBar

                // ── LEFT: Stacked active window (click opens rofi) ──
                Column {
                    anchors {
                        left: parent.left
                        leftMargin: 14
                        right: centerLeftRow.left
                        rightMargin: 14
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: -2

                    Text {
                        width: parent.width
                        text: root.winClass
                        font.family: root.fontText
                        font.pixelSize: 9
                        font.weight: Font.Normal
                        color: root.fgMuted
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: root.winTitle
                        font.family: root.fontText
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: root.fgPrimary
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                        right: centerLeftRow.left
                    }
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["rofi", "-show", "drun"])
                }

                // ── CENTER-LEFT: Resources 3-ring pill + Media readout ──
                RowLayout {
                    id: centerLeftRow
                    anchors {
                        right: wsPill.left
                        rightMargin: 16
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: resRow.implicitWidth + 14
                        Layout.preferredHeight: 22
                        radius: 11
                        color: resMouse.containsMouse ? root.bgHover : root.bgPill
                        Behavior on color { ColorAnimation { duration: 130 } }

                        RowLayout {
                            id: resRow
                            anchors.centerIn: parent
                            spacing: 8

                            RowLayout {
                                spacing: 4
                                RingGauge {
                                    pct: root.cpuPct
                                    fillColor: root.cpuPct >= 85 ? root.accentRed : root.fgPrimary
                                }
                                Text {
                                    text: String(root.cpuPct)
                                    font.family: root.fontText
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    color: root.cpuPct >= 85 ? root.accentRed : root.fgSecondary
                                }
                            }

                            RowLayout {
                                spacing: 4
                                RingGauge {
                                    pct: root.ramPct
                                    fillColor: root.ramPct >= 85 ? root.accentRed : root.fgPrimary
                                }
                                Text {
                                    text: String(root.ramPct)
                                    font.family: root.fontText
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    color: root.ramPct >= 85 ? root.accentRed : root.fgSecondary
                                }
                            }

                            RowLayout {
                                visible: root.hasSwap
                                spacing: 4
                                RingGauge {
                                    pct: root.swapPct
                                    fillColor: root.swapPct >= 85 ? root.accentRed : root.fgSecondary
                                }
                                Text {
                                    text: String(root.swapPct)
                                    font.family: root.fontText
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    color: root.swapPct >= 85 ? root.accentRed : root.fgSecondary
                                }
                            }
                        }

                        MouseArea {
                            id: resMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["kitty", "-e", "btop"])
                        }
                    }

                    Item {
                        Layout.preferredWidth: root.mediaText.length > 0
                            ? Math.min(mediaInner.implicitWidth, 140)
                            : noMediaLabel.implicitWidth
                        Layout.preferredHeight: 22
                        clip: true

                        Text {
                            id: noMediaLabel
                            visible: root.mediaText.length === 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: "No media"
                            font.family: root.fontText
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            color: root.fgMuted
                        }

                        RowLayout {
                            id: mediaInner
                            visible: root.mediaText.length > 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            spacing: 4

                            Text {
                                text: root.mediaPlaying ? "graphic_eq" : "pause"
                                font.family: root.fontIcon
                                font.pixelSize: 13
                                color: root.mediaPlaying ? root.fgPrimary : root.fgMuted
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.mediaText
                                font.family: root.fontText
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: root.fgSecondary
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: mouse => {
                                if (root.mediaText.length === 0) return;
                                Quickshell.execDetached(["playerctl", mouse.button === Qt.RightButton ? "next" : "play-pause"]);
                                root.refreshSoon();
                            }
                            onWheel: event => {
                                if (root.mediaText.length === 0) return;
                                Quickshell.execDetached(["playerctl", event.angleDelta.y > 0 ? "previous" : "next"]);
                                root.refreshSoon();
                            }
                        }
                    }
                }

                // ── DEAD CENTER: Borderless Workspaces Pill ──
                Rectangle {
                    id: wsPill
                    readonly property int slotW: 22
                    anchors.centerIn: parent
                    implicitWidth: root.wsState.items.length * slotW + 8
                    implicitHeight: 22
                    radius: 11
                    color: root.bgPill

                    WheelHandler {
                        onWheel: event => {
                            Hyprland.dispatch(event.angleDelta.y > 0 ? "workspace e-1" : "workspace e+1");
                        }
                    }

                    Item {
                        anchors.centerIn: parent
                        width: root.wsState.items.length * wsPill.slotW
                        height: 18

                        Row {
                            anchors.fill: parent
                            spacing: 0
                            z: 0

                            Repeater {
                                model: root.wsState.items

                                Item {
                                    required property var modelData
                                    required property int index
                                    readonly property bool prevOcc: index > 0
                                        && modelData.occupied
                                        && root.wsState.items[index - 1].occupied
                                    readonly property bool nextOcc: index < root.wsState.items.length - 1
                                        && modelData.occupied
                                        && root.wsState.items[index + 1].occupied

                                    width: wsPill.slotW
                                    height: 18

                                    Rectangle {
                                        visible: prevOcc
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width / 2
                                        height: 16
                                        color: root.bgWsOcc
                                    }

                                    Rectangle {
                                        visible: nextOcc
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width / 2
                                        height: 16
                                        color: root.bgWsOcc
                                    }

                                    Rectangle {
                                        visible: modelData.occupied
                                        anchors.centerIn: parent
                                        width: 18
                                        height: 16
                                        radius: 8
                                        color: root.bgWsOcc
                                    }

                                    Rectangle {
                                        visible: !modelData.occupied
                                        anchors.centerIn: parent
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: root.wsDotEmpty
                                    }
                                }
                            }
                        }

                        Rectangle {
                            visible: root.wsState.activeIdx >= 0
                            z: 1
                            y: 1
                            x: Math.max(0, root.wsState.activeIdx) * wsPill.slotW + 2
                            width: 18
                            height: 16
                            radius: 8
                            color: root.activeWsBg

                            Behavior on x {
                                NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
                            }
                        }

                        Row {
                            anchors.fill: parent
                            spacing: 0
                            z: 2

                            Repeater {
                                model: root.wsState.items

                                Item {
                                    required property var modelData
                                    required property int index
                                    readonly property bool isActive: modelData.id === root.activeWsId

                                    width: wsPill.slotW
                                    height: 18

                                    Rectangle {
                                        visible: modelData.urgent && !isActive
                                        anchors.centerIn: parent
                                        width: 16
                                        height: 16
                                        radius: 8
                                        color: root.accentRed
                                    }

                                    Text {
                                        visible: modelData.occupied || isActive || modelData.urgent
                                        anchors.centerIn: parent
                                        text: modelData.id
                                        font.family: root.fontText
                                        font.pixelSize: 10
                                        font.weight: isActive ? Font.Bold : Font.Medium
                                        color: isActive ? root.activeWsFg
                                             : modelData.urgent ? root.fgPrimary
                                             : root.fgSecondary
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Hyprland.dispatch("workspace " + modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }

                // ── CENTER-RIGHT: Bare Clock & Date ──
                Text {
                    id: clockText
                    anchors {
                        left: wsPill.right
                        leftMargin: 16
                        verticalCenter: parent.verticalCenter
                    }
                    text: Qt.formatDateTime(sysClock.date, "HH:mm · ddd, dd/MM")
                    font.family: root.fontText
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: root.fgPrimary
                }

                // ── RIGHT: Minimal Icons + Samsung Battery Pill + Power ──
                RowLayout {
                    anchors {
                        left: clockText.right
                        leftMargin: 12
                        right: parent.right
                        rightMargin: 10
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 10

                    Item { Layout.fillWidth: true }

                    // Subtle borderless status controls
                    RowLayout {
                        spacing: 9

                        Text {
                            text: root.wifiIcon()
                            font.family: root.fontIcon
                            font.pixelSize: 15
                            color: root.wifiState === "connected" || root.wifiState === "ethernet"
                                ? root.fgPrimary : root.fgMuted
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Quickshell.execDetached(["kitty", "-e", "nmtui"])
                            }
                        }

                        Text {
                            text: root.btIcon()
                            font.family: root.fontIcon
                            font.pixelSize: 15
                            color: root.btState === "connected" ? root.fgPrimary
                                : root.btState === "on" ? root.fgSecondary
                                : root.fgMuted
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Quickshell.execDetached([
                                    "sh", "-c",
                                    "command -v blueman-manager >/dev/null && exec blueman-manager || exec kitty -e bluetoothctl"
                                ])
                            }
                        }

                        RowLayout {
                            spacing: 2
                            Text {
                                text: root.volIcon()
                                font.family: root.fontIcon
                                font.pixelSize: 15
                                color: root.muted ? root.fgMuted : root.fgPrimary
                            }
                            Text {
                                text: String(root.vol)
                                font.family: root.fontText
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: root.muted ? root.fgMuted : root.fgSecondary
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
                                    root.refreshSoon();
                                }
                                onWheel: event => {
                                    Quickshell.execDetached([
                                        "wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@",
                                        event.angleDelta.y > 0 ? "5%+" : "5%-"
                                    ]);
                                    root.refreshSoon();
                                }
                            }
                        }

                        RowLayout {
                            visible: root.hasBri
                            spacing: 2
                            Text {
                                text: root.briIcon()
                                font.family: root.fontIcon
                                font.pixelSize: 15
                                color: root.fgPrimary
                            }
                            Text {
                                text: String(root.bri)
                                font.family: root.fontText
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: root.fgSecondary
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onWheel: event => {
                                    Quickshell.execDetached([
                                        "brightnessctl", "-c", "backlight", "set",
                                        event.angleDelta.y > 0 ? "+5%" : "5%-"
                                    ]);
                                    root.refreshSoon();
                                }
                            }
                        }

                        Text {
                            text: "coffee"
                            font.family: root.fontIcon
                            font.pixelSize: 15
                            color: caffeineProc.running ? root.accentRed : root.fgMuted
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: caffeineProc.running = !caffeineProc.running
                            }
                        }

                        Item {
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            Text {
                                anchors.centerIn: parent
                                text: "notifications"
                                font.family: root.fontIcon
                                font.pixelSize: 15
                                color: root.notifCount > 0 ? root.fgPrimary : root.fgMuted
                            }
                            Rectangle {
                                visible: root.notifCount > 0
                                width: 5
                                height: 5
                                radius: 2.5
                                color: root.accentRed
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.topMargin: 1
                                anchors.rightMargin: 1
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["swaync-client", "-t", "-sw"]);
                                    root.refreshSoon();
                                }
                            }
                        }
                    }

                    // Samsung One UI horizontal battery pill
                    Item {
                        id: batPill
                        visible: root.batState !== "none"
                        readonly property bool isCharging: root.batState === "Charging"
                        readonly property bool isLow: !isCharging && root.batPct <= 20
                        readonly property color fillColor: isLow ? root.accentRed
                            : isCharging ? root.accentGreen
                            : root.fgPrimary
                        readonly property color trackColor: "#363636"
                        readonly property color fgTrack: root.fgPrimary
                        readonly property color fgFill: isLow ? root.fgPrimary : root.fgOnLight
                        readonly property real targetFillW: Math.max(0, Math.min(width, width * (root.batPct / 100)))
                        property real displayFillW: targetFillW

                        Behavior on displayFillW {
                            NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                        }

                        Layout.preferredWidth: Math.max(36, batLabelLight.implicitWidth + 13)
                        Layout.preferredHeight: 18
                        Layout.alignment: Qt.AlignVCenter

                        onDisplayFillWChanged: batCanvas.requestPaint()
                        onWidthChanged: batCanvas.requestPaint()
                        onHeightChanged: batCanvas.requestPaint()
                        onFillColorChanged: batCanvas.requestPaint()
                        onTrackColorChanged: batCanvas.requestPaint()

                        Canvas {
                            id: batCanvas
                            anchors.fill: parent
                            Component.onCompleted: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                const w = width;
                                const h = height;
                                if (w <= 0 || h <= 0) return;
                                ctx.clearRect(0, 0, w, h);

                                const r = Math.min(w, h) / 2;
                                ctx.beginPath();
                                ctx.moveTo(r, 0);
                                ctx.lineTo(w - r, 0);
                                ctx.arc(w - r, r, r, -Math.PI / 2, Math.PI / 2, false);
                                ctx.lineTo(r, h);
                                ctx.arc(r, r, r, Math.PI / 2, -Math.PI / 2, false);
                                ctx.closePath();
                                ctx.save();
                                ctx.clip();

                                ctx.fillStyle = batPill.trackColor;
                                ctx.fillRect(0, 0, w, h);

                                if (batPill.displayFillW > 0.2) {
                                    ctx.fillStyle = batPill.fillColor;
                                    ctx.fillRect(0, 0, batPill.displayFillW, h);
                                }
                                ctx.restore();
                            }
                        }

                        BatLabel {
                            id: batLabelLight
                            anchors.centerIn: parent
                            inkColor: batPill.fgTrack
                            charging: batPill.isCharging
                            pct: root.batPct
                        }

                        Item {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: batPill.displayFillW
                            clip: true

                            Item {
                                width: batPill.width
                                height: batPill.height

                                BatLabel {
                                    anchors.centerIn: parent
                                    inkColor: batPill.fgFill
                                    charging: batPill.isCharging
                                    pct: root.batPct
                                }
                            }
                        }
                    }

                    // Minimal power button
                    Rectangle {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22
                        radius: 11
                        color: pwrMouse.containsMouse ? root.bgRedTint : "transparent"
                        Behavior on color { ColorAnimation { duration: 130 } }

                        Text {
                            anchors.centerIn: parent
                            text: "power_settings_new"
                            font.family: root.fontIcon
                            font.pixelSize: 15
                            color: pwrMouse.containsMouse ? root.accentRed : root.fgSecondary
                        }

                        MouseArea {
                            id: pwrMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["wlogout", "-b", "4"])
                        }
                    }
                }
            }

            // Concave bottom-left corner scoop
            Canvas {
                visible: root.useCornerScoops
                anchors.top: barFrame.bottom
                anchors.left: parent.left
                width: root.cornerRadius
                height: root.cornerRadius
                Component.onCompleted: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = root.bgBar;
                    ctx.beginPath();
                    ctx.moveTo(0, 0);
                    ctx.lineTo(width, 0);
                    ctx.arc(width, height, height, -Math.PI / 2, Math.PI, true);
                    ctx.closePath();
                    ctx.fill();
                }
            }

            // Concave bottom-right corner scoop
            Canvas {
                visible: root.useCornerScoops
                anchors.top: barFrame.bottom
                anchors.right: parent.right
                width: root.cornerRadius
                height: root.cornerRadius
                Component.onCompleted: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = root.bgBar;
                    ctx.beginPath();
                    ctx.moveTo(width, 0);
                    ctx.lineTo(0, 0);
                    ctx.arc(0, height, height, -Math.PI / 2, 0, false);
                    ctx.closePath();
                    ctx.fill();
                }
            }
        }
    }
}
