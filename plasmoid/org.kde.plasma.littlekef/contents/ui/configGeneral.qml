import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: configPage

    property alias cfg_speakerHost: hostField.text
    property string cfg_wakeSource: "usb"
    property alias cfg_volumeStep: stepSpin.value
    property alias cfg_pollInterval: pollSpin.value

    readonly property var sourceOptions: [
        { value: "usb", text: "USB" },
        { value: "wifi", text: "Wi-Fi" },
        { value: "bluetooth", text: "Bluetooth" },
        { value: "tv", text: "TV" },
        { value: "optic", text: "Optical" },
        { value: "coaxial", text: "Coaxial" },
        { value: "analog", text: "Analog" }
    ]

    Kirigami.FormLayout {
        QQC2.TextField {
            id: hostField
            Kirigami.FormData.label: "Speaker IP / Host:"
            placeholderText: "e.g. 192.168.8.212"
        }

        QQC2.ComboBox {
            id: wakeSourceCombo
            Kirigami.FormData.label: "Wake-up Input Source:"
            model: configPage.sourceOptions
            textRole: "text"
            valueRole: "value"
            currentIndex: {
                for (let i = 0; i < configPage.sourceOptions.length; ++i) {
                    if (configPage.sourceOptions[i].value === configPage.cfg_wakeSource) {
                        return i;
                    }
                }
                return 0;
            }
            onActivated: index => {
                configPage.cfg_wakeSource = configPage.sourceOptions[index].value;
            }
        }

        QQC2.SpinBox {
            id: stepSpin
            Kirigami.FormData.label: "Volume Step (%):"
            from: 1
            to: 20
        }

        QQC2.SpinBox {
            id: pollSpin
            Kirigami.FormData.label: "Refresh Interval (seconds):"
            from: 2
            to: 60
        }
    }
}
