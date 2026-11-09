import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

Item {
    id: compactRoot

    required property PlasmoidItem plasmoidItem

    Layout.fillHeight: true
    Layout.minimumWidth: Math.max(22, height)
    Layout.preferredWidth: Math.max(22, height)
    Layout.maximumWidth: Math.max(22, height)
    Layout.minimumHeight: 22

    property int wheelDelta: 0

    // Icon container (matches KefBarApp.swift 22x22 layout: palm tree on top, volume bar at bottom)
    Item {
        id: iconCanvas
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width

        Image {
            id: palmImg
            source: Qt.resolvedUrl("../images/palm-tree.png")
            width: Math.round(parent.width * 0.74)
            height: width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Math.round(parent.height * 0.04)
            sourceSize.width: 64
            sourceSize.height: 64
            smooth: true
            visible: false
        }

        MultiEffect {
            anchors.fill: palmImg
            source: palmImg
            colorization: 1.0
            colorizationColor: Kirigami.Theme.textColor
            opacity: compactRoot.plasmoidItem.power === "standby" ? 0.45 : 1.0
        }

        // Volume progress bar underneath (when speaker is powered on)
        Rectangle {
            id: barBorder
            visible: compactRoot.plasmoidItem.power !== "standby"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.max(1, Math.round(parent.height * 0.05))
            width: Math.round(parent.width * 0.88)
            height: Math.max(3, Math.round(parent.height * 0.13))
            color: "transparent"
            border.color: Kirigami.Theme.textColor
            border.width: 1

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 1
                width: Math.max(0, Math.round((parent.width - 2) * (compactRoot.plasmoidItem.volume / 100.0)))
                color: Kirigami.Theme.textColor
            }
        }

        // Diagonal slash when in standby (matching KefBarApp.swift)
        Canvas {
            id: standbySlash
            anchors.fill: parent
            visible: compactRoot.plasmoidItem.power === "standby"
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = Kirigami.Theme.textColor;
                ctx.lineWidth = 1.6;
                ctx.beginPath();
                ctx.moveTo(width * 0.18, height * 0.85);
                ctx.lineTo(width * 0.82, height * 0.15);
                ctx.stroke();
            }
            Connections {
                target: Kirigami.Theme
                function onTextColorChanged() {
                    standbySlash.requestPaint();
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        hoverEnabled: true

        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                compactRoot.plasmoidItem.togglePlayPause();
            } else {
                compactRoot.plasmoidItem.expanded = !compactRoot.plasmoidItem.expanded;
            }
        }

        onWheel: wheel => {
            if (compactRoot.plasmoidItem.power === "standby") {
                return;
            }
            compactRoot.wheelDelta += (wheel.angleDelta.y || wheel.angleDelta.x);
            while (compactRoot.wheelDelta >= 120) {
                compactRoot.wheelDelta -= 120;
                compactRoot.plasmoidItem.volumeUp();
            }
            while (compactRoot.wheelDelta <= -120) {
                compactRoot.wheelDelta += 120;
                compactRoot.plasmoidItem.volumeDown();
            }
        }
    }
}
