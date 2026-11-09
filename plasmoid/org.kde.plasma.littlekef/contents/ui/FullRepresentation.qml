import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.extras as PlasmaExtras

Item {
    id: fullRoot

    required property PlasmoidItem plasmoidItem

    readonly property color macBlack: "#000000"
    readonly property color macWhite: "#FFFFFF"
    readonly property string fontFamily: chicagoFont.status === FontLoader.Ready ? chicagoFont.name : "Chicago Kare"

    readonly property var sourcesModel: [
        { id: "wifi", label: "Wi-Fi" },
        { id: "bluetooth", label: "Bluetooth" },
        { id: "tv", label: "TV" },
        { id: "optic", label: "Optical" },
        { id: "coaxial", label: "Coaxial" },
        { id: "analog", label: "Analog" },
        { id: "usb", label: "USB" }
    ]

    implicitWidth: 292
    implicitHeight: Math.max(160, mainColumn.implicitHeight + 16)
    Layout.minimumWidth: 292
    Layout.preferredWidth: 292
    Layout.minimumHeight: Math.max(160, mainColumn.implicitHeight + 16)
    Layout.preferredHeight: Math.max(160, mainColumn.implicitHeight + 16)

    FontLoader {
        id: chicagoFont
        source: Qt.resolvedUrl("../fonts/ChicagoKare-Regular.ttf")
    }

    // Classic 1985 Macintosh System 1 Window Card
    Rectangle {
        id: cardContainer
        anchors.fill: parent
        anchors.margins: 4
        radius: 10
        color: fullRoot.macWhite
        border.color: fullRoot.macBlack
        border.width: 1
        implicitHeight: mainColumn.implicitHeight + 8

        ColumnLayout {
            id: mainColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 4
            spacing: 0

            // ==================== CLASSIC MAC TITLE BAR ====================
            Item {
                id: titleBar
                Layout.fillWidth: true
                Layout.preferredHeight: 34

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 0

                    // Classic Mac Close Box
                    Rectangle {
                        id: closeBox
                        Layout.preferredWidth: 12
                        Layout.preferredHeight: 12
                        Layout.rightMargin: 6
                        color: closeMouse.containsMouse || closeMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                        border.color: fullRoot.macBlack
                        border.width: 1

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                fullRoot.plasmoidItem.expanded = false;
                            }
                        }
                    }

                    // Left 6 horizontal stripes
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 14

                        Column {
                            anchors.fill: parent
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1.5
                            Repeater {
                                model: 6
                                Rectangle {
                                    width: parent.width
                                    height: 1
                                    color: fullRoot.macBlack
                                }
                            }
                        }
                    }

                    // Device Name Title
                    Rectangle {
                        Layout.preferredHeight: 22
                        Layout.preferredWidth: titleText.implicitWidth + 16
                        color: fullRoot.macWhite

                        Text {
                            id: titleText
                            anchors.centerIn: parent
                            text: fullRoot.plasmoidItem.deviceName
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 15
                            color: fullRoot.macBlack
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                fullRoot.plasmoidItem.showHostEditor = !fullRoot.plasmoidItem.showHostEditor;
                            }
                        }
                    }

                    // Right 6 horizontal stripes
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 14

                        Column {
                            anchors.fill: parent
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1.5
                            Repeater {
                                model: 6
                                Rectangle {
                                    width: parent.width
                                    height: 1
                                    color: fullRoot.macBlack
                                }
                            }
                        }
                    }
                }
            }

            // ==================== INLINE SPEAKER IP EDITOR (OPTIONAL) ====================
            Rectangle {
                visible: fullRoot.plasmoidItem.showHostEditor
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.bottomMargin: 6
                implicitHeight: hostRow.implicitHeight + 12
                color: fullRoot.macWhite
                border.color: fullRoot.macBlack
                border.width: 1

                RowLayout {
                    id: hostRow
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 6

                    Text {
                        text: "IP:"
                        font.family: fullRoot.fontFamily
                        font.pixelSize: 12
                        color: fullRoot.macBlack
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 24
                        color: fullRoot.macWhite
                        border.color: fullRoot.macBlack
                        border.width: 1

                        TextInput {
                            id: inlineHostInput
                            anchors.fill: parent
                            anchors.leftMargin: 6
                            anchors.rightMargin: 6
                            verticalAlignment: TextInput.AlignVCenter
                            text: fullRoot.plasmoidItem.effectiveHost
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 12
                            color: fullRoot.macBlack
                            selectByMouse: true
                            onAccepted: {
                                fullRoot.plasmoidItem.updateSpeakerHost(inlineHostInput.text);
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: saveBtnLabel.implicitWidth + 14
                        Layout.preferredHeight: 24
                        color: saveHostMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                        border.color: fullRoot.macBlack
                        border.width: 1

                        Text {
                            id: saveBtnLabel
                            anchors.centerIn: parent
                            text: "OK"
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 12
                            color: saveHostMouse.pressed ? fullRoot.macWhite : fullRoot.macBlack
                        }

                        MouseArea {
                            id: saveHostMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                fullRoot.plasmoidItem.updateSpeakerHost(inlineHostInput.text);
                            }
                        }
                    }
                }
            }

            // ==================== WINDOW CONTENT ====================
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 4
                Layout.bottomMargin: 10
                spacing: 0

                // --- 1. LOADING VIEW ---
                Item {
                    visible: fullRoot.plasmoidItem.isLoading
                    Layout.fillWidth: true
                    Layout.preferredHeight: 68

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Connecting to speaker..."
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 12
                            color: fullRoot.macBlack
                        }

                        Row {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 2
                            Repeater {
                                model: 8
                                Rectangle {
                                    width: 4
                                    height: 8
                                    color: fullRoot.macBlack
                                }
                            }
                        }
                    }
                }

                // --- 2. STANDBY VIEW ---
                Item {
                    visible: !fullRoot.plasmoidItem.isLoading && fullRoot.plasmoidItem.power === "standby"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 110

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        // Drawn power symbol
                        Canvas {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 26
                            Layout.preferredHeight: 26
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                ctx.strokeStyle = "#000000";
                                ctx.lineWidth = 2.2;
                                ctx.lineCap = "round";
                                ctx.beginPath();
                                ctx.arc(13, 14, 8, -Math.PI * 0.3, Math.PI * 1.3, false);
                                ctx.stroke();
                                ctx.beginPath();
                                ctx.moveTo(13, 3);
                                ctx.lineTo(13, 13);
                                ctx.stroke();
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Speaker is in standby."
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 12
                            color: fullRoot.macBlack
                        }

                        // Wake Up Button (MacDefaultButtonStyle: 2px border)
                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: wakeUpText.implicitWidth + 28
                            Layout.preferredHeight: wakeUpText.implicitHeight + 10
                            color: wakeUpMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                            border.color: fullRoot.macBlack
                            border.width: 2

                            Text {
                                id: wakeUpText
                                anchors.centerIn: parent
                                text: "Wake Up"
                                font.family: fullRoot.fontFamily
                                font.pixelSize: 14
                                font.bold: true
                                color: wakeUpMouse.pressed ? fullRoot.macWhite : fullRoot.macBlack
                            }

                            MouseArea {
                                id: wakeUpMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: fullRoot.plasmoidItem.togglePower()
                            }
                        }
                    }
                }

                // --- 3. ACTIVE SPEAKER CONTROLS ---
                ColumnLayout {
                    visible: !fullRoot.plasmoidItem.isLoading && fullRoot.plasmoidItem.power !== "standby"
                    Layout.fillWidth: true
                    spacing: 0

                    // -------- VOLUME SECTION --------
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        Layout.bottomMargin: 8
                        spacing: 8

                        // Volume label + percentage
                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: "Volume"
                                font.family: fullRoot.fontFamily
                                font.pixelSize: 14
                                color: fullRoot.macBlack
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: fullRoot.plasmoidItem.volume + "%"
                                font.family: fullRoot.fontFamily
                                font.pixelSize: 28
                                color: fullRoot.macBlack
                            }
                        }

                        // Classic Macintosh progress-bar style volume indicator
                        Rectangle {
                            id: classicVolumeBar
                            Layout.fillWidth: true
                            Layout.preferredHeight: 11
                            color: fullRoot.macWhite
                            border.color: fullRoot.macBlack
                            border.width: 1

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(0, Math.round(parent.width * (fullRoot.plasmoidItem.volume / 100.0)))
                                color: fullRoot.macBlack
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onPressed: mouse => {
                                    fullRoot.plasmoidItem.isDragging = true;
                                    const pct = Math.max(0, Math.min(100, Math.round((mouse.x / width) * 100)));
                                    fullRoot.plasmoidItem.volume = pct;
                                }
                                onPositionChanged: mouse => {
                                    if (pressed) {
                                        const pct = Math.max(0, Math.min(100, Math.round((mouse.x / width) * 100)));
                                        fullRoot.plasmoidItem.volume = pct;
                                    }
                                }
                                onReleased: mouse => {
                                    fullRoot.plasmoidItem.isDragging = false;
                                    fullRoot.plasmoidItem.setVolume(fullRoot.plasmoidItem.volume);
                                }
                            }
                        }

                        // Controls row: [speaker-]  ----O----  [speaker+]
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            // Volume Down Button
                            Rectangle {
                                id: volDownBtn
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 24
                                color: volDownMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                                border.color: fullRoot.macBlack
                                border.width: 1

                                Canvas {
                                    id: volDownCanvas
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 14
                                    property bool inverted: volDownMouse.pressed
                                    onInvertedChanged: requestPaint()
                                    onPaint: {
                                        const ctx = getContext("2d");
                                        ctx.reset();
                                        const c = inverted ? "#FFFFFF" : "#000000";
                                        ctx.strokeStyle = c;
                                        ctx.fillStyle = c;
                                        ctx.lineWidth = 1.2;
                                        // Speaker cone
                                        ctx.beginPath();
                                        ctx.moveTo(1, 5);
                                        ctx.lineTo(4, 5);
                                        ctx.lineTo(8, 2);
                                        ctx.lineTo(8, 12);
                                        ctx.lineTo(4, 9);
                                        ctx.lineTo(1, 9);
                                        ctx.closePath();
                                        ctx.stroke();
                                        // Minus sign
                                        ctx.beginPath();
                                        ctx.moveTo(11, 7);
                                        ctx.lineTo(16, 7);
                                        ctx.stroke();
                                    }
                                }

                                MouseArea {
                                    id: volDownMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: fullRoot.plasmoidItem.volumeDown()
                                }
                            }

                            // Slider matching resources/ui.png
                            QQC2.Slider {
                                id: volSlider
                                Layout.fillWidth: true
                                Layout.preferredHeight: 24
                                from: 0
                                to: 100
                                stepSize: 1
                                value: fullRoot.plasmoidItem.volume

                                onMoved: {
                                    fullRoot.plasmoidItem.volume = Math.round(volSlider.value);
                                }

                                onPressedChanged: {
                                    fullRoot.plasmoidItem.isDragging = volSlider.pressed;
                                    if (!volSlider.pressed) {
                                        fullRoot.plasmoidItem.setVolume(Math.round(volSlider.value));
                                    }
                                }

                                background: Item {
                                    x: volSlider.leftPadding
                                    y: volSlider.topPadding + volSlider.availableHeight / 2 - height / 2
                                    implicitWidth: 140
                                    implicitHeight: 16
                                    width: volSlider.availableWidth
                                    height: implicitHeight

                                    // Unfilled track
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width
                                        height: 5
                                        radius: 2.5
                                        color: "#E0E0E0"
                                    }

                                    // Filled black track
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: volSlider.visualPosition * parent.width
                                        height: 5
                                        radius: 2.5
                                        color: fullRoot.macBlack
                                    }

                                    // Subtle tick dots below track (like resources/ui.png)
                                    Row {
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        spacing: Math.max(1, (parent.width - 25) / 24)
                                        Repeater {
                                            model: 25
                                            Rectangle {
                                                width: 1
                                                height: 1.5
                                                color: "#B8B8B8"
                                            }
                                        }
                                    }
                                }

                                handle: Rectangle {
                                    x: volSlider.leftPadding + volSlider.visualPosition * (volSlider.availableWidth - width)
                                    y: volSlider.topPadding + volSlider.availableHeight / 2 - height / 2
                                    implicitWidth: 18
                                    implicitHeight: 18
                                    radius: 9
                                    color: fullRoot.macWhite
                                    border.color: "#CCCCCC"
                                    border.width: 1
                                }
                            }

                            // Volume Up Button
                            Rectangle {
                                id: volUpBtn
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 24
                                color: volUpMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                                border.color: fullRoot.macBlack
                                border.width: 1

                                Canvas {
                                    id: volUpCanvas
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 14
                                    property bool inverted: volUpMouse.pressed
                                    onInvertedChanged: requestPaint()
                                    onPaint: {
                                        const ctx = getContext("2d");
                                        ctx.reset();
                                        const c = inverted ? "#FFFFFF" : "#000000";
                                        ctx.strokeStyle = c;
                                        ctx.fillStyle = c;
                                        ctx.lineWidth = 1.2;
                                        // Speaker cone
                                        ctx.beginPath();
                                        ctx.moveTo(1, 5);
                                        ctx.lineTo(4, 5);
                                        ctx.lineTo(8, 2);
                                        ctx.lineTo(8, 12);
                                        ctx.lineTo(4, 9);
                                        ctx.lineTo(1, 9);
                                        ctx.closePath();
                                        ctx.stroke();
                                        // Plus sign
                                        ctx.beginPath();
                                        ctx.moveTo(11, 7);
                                        ctx.lineTo(16, 7);
                                        ctx.moveTo(13.5, 4.5);
                                        ctx.lineTo(13.5, 9.5);
                                        ctx.stroke();
                                    }
                                }

                                MouseArea {
                                    id: volUpMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: fullRoot.plasmoidItem.volumeUp()
                                }
                            }
                        }
                    }

                    // Divider
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        Layout.topMargin: 2
                        Layout.bottomMargin: 4
                        color: fullRoot.macBlack
                    }

                    // -------- PLAYBACK SECTION --------
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        Layout.bottomMargin: 6
                        spacing: 8

                        // Current track / active source title row
                        RowLayout {
                            visible: fullRoot.plasmoidItem.title.length > 0
                            Layout.fillWidth: true
                            spacing: 5

                            Canvas {
                                visible: fullRoot.plasmoidItem.playing
                                Layout.preferredWidth: 8
                                Layout.preferredHeight: 9
                                onPaint: {
                                    const ctx = getContext("2d");
                                    ctx.reset();
                                    ctx.fillStyle = "#000000";
                                    ctx.beginPath();
                                    ctx.moveTo(0, 0);
                                    ctx.lineTo(8, 4.5);
                                    ctx.lineTo(0, 9);
                                    ctx.closePath();
                                    ctx.fill();
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: {
                                    const t = fullRoot.plasmoidItem.title;
                                    const a = fullRoot.plasmoidItem.artist;
                                    return (a.length > 0 && a !== t) ? (t + " — " + a) : t;
                                }
                                font.family: fullRoot.fontFamily
                                font.pixelSize: 11
                                color: fullRoot.macBlack
                                elide: Text.ElideRight
                            }
                        }

                        // Transport Controls: [ |<< ]   [[ || / > ]]   [ >>| ]
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Item { Layout.fillWidth: true }

                            // Previous Track Button
                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 26
                                color: prevMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                                border.color: fullRoot.macBlack
                                border.width: 1

                                Canvas {
                                    anchors.centerIn: parent
                                    width: 16
                                    height: 10
                                    property bool inverted: prevMouse.pressed
                                    onInvertedChanged: requestPaint()
                                    onPaint: {
                                        const ctx = getContext("2d");
                                        ctx.reset();
                                        ctx.fillStyle = inverted ? "#FFFFFF" : "#000000";
                                        // Left bar
                                        ctx.fillRect(0, 1, 2, 8);
                                        // First left triangle
                                        ctx.beginPath();
                                        ctx.moveTo(2, 5);
                                        ctx.lineTo(9, 1);
                                        ctx.lineTo(9, 9);
                                        ctx.closePath();
                                        ctx.fill();
                                        // Second left triangle
                                        ctx.beginPath();
                                        ctx.moveTo(9, 5);
                                        ctx.lineTo(16, 1);
                                        ctx.lineTo(16, 9);
                                        ctx.closePath();
                                        ctx.fill();
                                    }
                                }

                                MouseArea {
                                    id: prevMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: fullRoot.plasmoidItem.previousTrack()
                                }
                            }

                            // Play / Pause Default Button (2px border)
                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 28
                                color: playMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                                border.color: fullRoot.macBlack
                                border.width: 2

                                Canvas {
                                    id: playPauseCanvas
                                    anchors.centerIn: parent
                                    width: 12
                                    height: 10
                                    property bool inverted: playMouse.pressed
                                    property bool isPlaying: fullRoot.plasmoidItem.playing
                                    onInvertedChanged: requestPaint()
                                    onIsPlayingChanged: requestPaint()
                                    onPaint: {
                                        const ctx = getContext("2d");
                                        ctx.reset();
                                        ctx.fillStyle = inverted ? "#FFFFFF" : "#000000";
                                        if (isPlaying) {
                                            // Pause bars
                                            ctx.fillRect(2, 1, 3, 8);
                                            ctx.fillRect(7, 1, 3, 8);
                                        } else {
                                            // Play triangle
                                            ctx.beginPath();
                                            ctx.moveTo(2, 0);
                                            ctx.lineTo(11, 5);
                                            ctx.lineTo(2, 10);
                                            ctx.closePath();
                                            ctx.fill();
                                        }
                                    }
                                }

                                MouseArea {
                                    id: playMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: fullRoot.plasmoidItem.togglePlayPause()
                                }
                            }

                            // Next Track Button
                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 26
                                color: nextMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                                border.color: fullRoot.macBlack
                                border.width: 1

                                Canvas {
                                    anchors.centerIn: parent
                                    width: 16
                                    height: 10
                                    property bool inverted: nextMouse.pressed
                                    onInvertedChanged: requestPaint()
                                    onPaint: {
                                        const ctx = getContext("2d");
                                        ctx.reset();
                                        ctx.fillStyle = inverted ? "#FFFFFF" : "#000000";
                                        // First right triangle
                                        ctx.beginPath();
                                        ctx.moveTo(0, 1);
                                        ctx.lineTo(7, 5);
                                        ctx.lineTo(0, 9);
                                        ctx.closePath();
                                        ctx.fill();
                                        // Second right triangle
                                        ctx.beginPath();
                                        ctx.moveTo(7, 1);
                                        ctx.lineTo(14, 5);
                                        ctx.lineTo(7, 9);
                                        ctx.closePath();
                                        ctx.fill();
                                        // Right bar
                                        ctx.fillRect(14, 1, 2, 8);
                                    }
                                }

                                MouseArea {
                                    id: nextMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: fullRoot.plasmoidItem.nextTrack()
                                }
                            }

                            Item { Layout.fillWidth: true }
                        }
                    }

                    // Divider
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        Layout.topMargin: 2
                        Layout.bottomMargin: 4
                        color: fullRoot.macBlack
                    }

                    // -------- INPUT SOURCE SECTION --------
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        Layout.bottomMargin: 6
                        spacing: 6

                        Text {
                            text: "Input Source"
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 14
                            color: fullRoot.macBlack
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: 4
                            columnSpacing: 12

                            Repeater {
                                model: fullRoot.sourcesModel

                                delegate: Item {
                                    id: srcDelegate
                                    required property var modelData
                                    readonly property bool isSelected: {
                                        const cur = fullRoot.plasmoidItem.source;
                                        if (cur === srcDelegate.modelData.id) return true;
                                        if (srcDelegate.modelData.id === "optic" && cur === "optical") return true;
                                        return false;
                                    }

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 18

                                    RowLayout {
                                        anchors.fill: parent
                                        spacing: 5

                                        // Classic Mac Radio Button
                                        Rectangle {
                                            Layout.preferredWidth: 12
                                            Layout.preferredHeight: 12
                                            radius: 6
                                            color: fullRoot.macWhite
                                            border.color: fullRoot.macBlack
                                            border.width: 1

                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: 6
                                                height: 6
                                                radius: 3
                                                visible: srcDelegate.isSelected
                                                color: fullRoot.macBlack
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: srcDelegate.modelData.label
                                            font.family: fullRoot.fontFamily
                                            font.pixelSize: 12
                                            color: fullRoot.macBlack
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            fullRoot.plasmoidItem.setSource(srcDelegate.modelData.id);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // -------- FOOTER DIVIDER & FOOTER --------
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    Layout.topMargin: 2
                    Layout.bottomMargin: 6
                    color: fullRoot.macBlack
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    // Error text if any (clicking opens inline IP editor)
                    Text {
                        visible: fullRoot.plasmoidItem.errorText.length > 0
                        Layout.fillWidth: true
                        text: "⚠ " + fullRoot.plasmoidItem.errorText
                        font.family: fullRoot.fontFamily
                        font.pixelSize: 10
                        color: fullRoot.macBlack
                        elide: Text.ElideRight

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                fullRoot.plasmoidItem.showHostEditor = true;
                            }
                        }
                    }

                    Item {
                        visible: fullRoot.plasmoidItem.errorText.length === 0
                        Layout.fillWidth: true
                    }

                    // Power / Shut Down Button
                    Rectangle {
                        Layout.preferredWidth: powerBtnText.implicitWidth + 24
                        Layout.preferredHeight: 26
                        color: powerBtnMouse.pressed ? fullRoot.macBlack : fullRoot.macWhite
                        border.color: fullRoot.macBlack
                        border.width: 1

                        Text {
                            id: powerBtnText
                            anchors.centerIn: parent
                            text: fullRoot.plasmoidItem.power === "standby" ? "Power On" : "Shut Down"
                            font.family: fullRoot.fontFamily
                            font.pixelSize: 13
                            color: powerBtnMouse.pressed ? fullRoot.macWhite : fullRoot.macBlack
                        }

                        MouseArea {
                            id: powerBtnMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: fullRoot.plasmoidItem.togglePower()
                        }
                    }
                }
            }
        }
    }
}
