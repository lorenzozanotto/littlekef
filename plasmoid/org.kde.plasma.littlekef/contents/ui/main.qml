import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    switchWidth: Kirigami.Units.gridUnit * 10
    switchHeight: Kirigami.Units.gridUnit * 10

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.status: root.power === "standby" ? PlasmaCore.Types.PassiveStatus : PlasmaCore.Types.ActiveStatus
    Plasmoid.icon: Qt.resolvedUrl("../images/palm-tree.png")

    // Speaker state matching SpeakerState.swift
    property int volume: 0
    property string source: "unknown"
    property string power: "unknown"
    property bool playing: false
    property string title: ""
    property string artist: ""
    property string deviceName: "KEF Speaker"
    property bool isLoading: true
    property string errorText: ""
    property bool isDragging: false
    property bool showHostEditor: false

    readonly property string effectiveHost: {
        const h = (Plasmoid.configuration.speakerHost || "").trim();
        return h.length > 0 ? h : "192.168.8.212";
    }

    readonly property int volumeStep: Math.max(1, Plasmoid.configuration.volumeStep || 1)
    readonly property string wakeSource: (Plasmoid.configuration.wakeSource || "usb").trim()

    toolTipMainText: root.deviceName
    toolTipSubText: {
        if (root.errorText.length > 0) {
            return root.errorText;
        }
        if (root.power === "standby") {
            return "Standby — Click to open or wake";
        }
        let line = "Volume: " + root.volume + "% • Source: " + root.sourceLabel(root.source);
        if (root.playing && root.title.length > 0) {
            line += "\n▶ " + root.title + (root.artist.length > 0 ? " — " + root.artist : "");
        }
        return line;
    }

    function sourceLabel(src) {
        switch (src) {
        case "wifi": return "Wi-Fi";
        case "bluetooth": return "Bluetooth";
        case "tv": return "TV";
        case "optic":
        case "optical": return "Optical";
        case "coaxial": return "Coaxial";
        case "analog": return "Analog";
        case "usb": return "USB";
        default: return src;
        }
    }

    function kefGet(path, onSuccess, onError) {
        const xhr = new XMLHttpRequest();
        const url = "http://" + root.effectiveHost + "/api/getData?path=" + encodeURIComponent(path) + "&roles=value";
        xhr.timeout = 3000;
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) {
                return;
            }
            if (xhr.status === 200) {
                try {
                    const parsed = JSON.parse(xhr.responseText);
                    if (Array.isArray(parsed) && parsed.length > 0) {
                        if (onSuccess) onSuccess(parsed[0]);
                    } else if (onError) {
                        onError("Empty response");
                    }
                } catch (e) {
                    if (onError) onError("Parse error");
                }
            } else {
                if (onError) onError("Cannot reach " + root.effectiveHost);
            }
        };
        xhr.open("GET", url, true);
        xhr.send();
    }

    function kefSet(path, role, valueObj, onSuccess, onError) {
        const xhr = new XMLHttpRequest();
        const url = "http://" + root.effectiveHost + "/api/setData";
        xhr.timeout = 4000;
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) {
                return;
            }
            if (xhr.status === 200) {
                root.errorText = "";
                if (onSuccess) onSuccess();
            } else {
                const msg = "Command failed (" + root.effectiveHost + ")";
                root.errorText = msg;
                if (onError) onError(msg);
            }
        };
        xhr.open("POST", url, true);
        xhr.setRequestHeader("Content-Type", "application/json");
        xhr.send(JSON.stringify({
            path: path,
            roles: role,
            value: valueObj
        }));
    }

    function fetchDeviceName() {
        kefGet("settings:/deviceName", function(val) {
            if (val && typeof val.string_ === "string" && val.string_.length > 0) {
                root.deviceName = val.string_;
            }
        });
    }

    function refresh() {
        kefGet("settings:/kef/host/speakerStatus", function(statusVal) {
            if (statusVal && statusVal.kefSpeakerStatus) {
                root.power = statusVal.kefSpeakerStatus;
            }
            root.errorText = "";
            root.isLoading = false;

            if (root.deviceName === "KEF Speaker") {
                root.fetchDeviceName();
            }

            kefGet("settings:/kef/play/physicalSource", function(srcVal) {
                if (srcVal && srcVal.kefPhysicalSource) {
                    root.source = srcVal.kefPhysicalSource;
                }
            });

            kefGet("player:volume", function(volVal) {
                if (!root.isDragging && volVal && typeof volVal.i32_ === "number") {
                    root.volume = Math.max(0, Math.min(100, volVal.i32_));
                }
            });

            kefGet("player:player/data", function(pdVal) {
                if (pdVal) {
                    root.playing = (pdVal.state === "playing");
                    if (pdVal.trackRoles) {
                        root.title = pdVal.trackRoles.title || "";
                        if (pdVal.trackRoles.mediaData && pdVal.trackRoles.mediaData.metaData) {
                            root.artist = pdVal.trackRoles.mediaData.metaData.artist || "";
                        } else {
                            root.artist = "";
                        }
                    } else {
                        root.title = "";
                        root.artist = "";
                    }
                }
            });
        }, function(errMsg) {
            root.errorText = errMsg;
            root.isLoading = false;
        });
    }

    function setVolume(newVolume) {
        const clamped = Math.max(0, Math.min(100, Math.round(newVolume)));
        root.volume = clamped;
        kefSet("player:volume", "value", {
            type: "i32_",
            i32_: clamped
        });
    }

    function volumeUp() {
        setVolume(root.volume + root.volumeStep);
    }

    function volumeDown() {
        setVolume(root.volume - root.volumeStep);
    }

    function setSource(src) {
        const apiSrc = (src === "optical") ? "optic" : src;
        root.source = apiSrc;
        kefSet("settings:/kef/play/physicalSource", "value", {
            type: "kefPhysicalSource",
            kefPhysicalSource: apiSrc
        }, function() {
            delayedRefreshTimer.restart();
        });
    }

    function togglePlayPause() {
        kefSet("player:player/control", "activate", {
            control: "pause"
        }, function() {
            delayedRefreshTimer.restart();
        });
    }

    function nextTrack() {
        kefSet("player:player/control", "activate", {
            control: "next"
        }, function() {
            delayedRefreshTimer.restart();
        });
    }

    function previousTrack() {
        kefSet("player:player/control", "activate", {
            control: "previous"
        }, function() {
            delayedRefreshTimer.restart();
        });
    }

    function togglePower() {
        if (root.power === "standby") {
            const targetSrc = (root.wakeSource === "optical") ? "optic" : root.wakeSource;
            kefSet("settings:/kef/play/physicalSource", "value", {
                type: "kefPhysicalSource",
                kefPhysicalSource: "powerOn"
            }, function() {
                root.power = "powerOn";
                root.source = targetSrc;
                kefSet("settings:/kef/play/physicalSource", "value", {
                    type: "kefPhysicalSource",
                    kefPhysicalSource: targetSrc
                });
                wakeRetryTimer.restart();
            });
        } else {
            kefSet("settings:/kef/play/physicalSource", "value", {
                type: "kefPhysicalSource",
                kefPhysicalSource: "standby"
            }, function() {
                root.power = "standby";
                delayedRefreshTimer.restart();
            });
        }
    }

    function updateSpeakerHost(newHost) {
        const cleaned = (newHost || "").trim();
        if (cleaned.length > 0) {
            Plasmoid.configuration.speakerHost = cleaned;
            root.deviceName = "KEF Speaker";
            root.isLoading = true;
            root.showHostEditor = false;
            root.fetchDeviceName();
            root.refresh();
        }
    }

    Timer {
        id: pollTimer
        interval: Math.max(2, Plasmoid.configuration.pollInterval || 5) * 1000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: delayedRefreshTimer
        interval: 500
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        id: wakeRetryTimer
        interval: 1000
        repeat: false
        onTriggered: {
            const targetSrc = (root.wakeSource === "optical") ? "optic" : root.wakeSource;
            root.kefSet("settings:/kef/play/physicalSource", "value", {
                type: "kefPhysicalSource",
                kefPhysicalSource: targetSrc
            }, function() {
                root.refresh();
            });
        }
    }

    Connections {
        target: Plasmoid.configuration
        function onSpeakerHostChanged() {
            root.deviceName = "KEF Speaker";
            root.fetchDeviceName();
            root.refresh();
        }
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.playing ? "Pause Playback" : "Play / Toggle Playback"
            icon.name: root.playing ? "media-playback-pause" : "media-playback-start"
            onTriggered: root.togglePlayPause()
        },
        PlasmaCore.Action {
            text: "Next Track"
            icon.name: "media-skip-forward"
            onTriggered: root.nextTrack()
        },
        PlasmaCore.Action {
            text: "Previous Track"
            icon.name: "media-skip-backward"
            onTriggered: root.previousTrack()
        },
        PlasmaCore.Action {
            text: "Switch to USB"
            icon.name: "audio-card"
            onTriggered: root.setSource("usb")
        },
        PlasmaCore.Action {
            text: "Switch to Bluetooth"
            icon.name: "network-bluetooth"
            onTriggered: root.setSource("bluetooth")
        },
        PlasmaCore.Action {
            text: "Switch to Wi-Fi"
            icon.name: "network-wireless"
            onTriggered: root.setSource("wifi")
        },
        PlasmaCore.Action {
            text: root.power === "standby" ? "Wake Up Speaker" : "Shut Down Speaker"
            icon.name: "system-shutdown"
            onTriggered: root.togglePower()
        },
        PlasmaCore.Action {
            text: "Refresh Status"
            icon.name: "view-refresh"
            onTriggered: root.refresh()
        }
    ]

    compactRepresentation: CompactRepresentation {
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        plasmoidItem: root
    }

    Component.onCompleted: {
        root.fetchDeviceName();
        root.refresh();
    }
}
