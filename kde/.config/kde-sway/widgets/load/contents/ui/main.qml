import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.private.battery as Battery

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 2000 }
    Sensors.Sensor { id: memory; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000 }

    Battery.BatteryControlModel { id: battery }

    Plasma5Support.DataSource {
        id: launcher
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    fullRepresentation: MouseArea {
        implicitWidth: row.implicitWidth + 16
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        onClicked: launcher.connectSource("konsole -e zsh -ic btop")
        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 20
            Repeater {
                // The battery widget comes next in the bar and is its own icon.
                model: [
                    { percent: cpu.value, icon: " \uf2db" },
                    { percent: memory.value, icon: " \uf0c9" },
                    { percent: battery.percent, icon: "", hidden: !battery.hasCumulative }
                ]
                delegate: Text {
                    required property var modelData
                    visible: !modelData.hidden
                    text: Math.round(modelData.percent || 0) + "%" + modelData.icon
                    font.family: "AdwaitaMono Nerd Font Propo"
                    font.pixelSize: 15
                    color: Kirigami.Theme.textColor
                }
            }
        }
    }
}
