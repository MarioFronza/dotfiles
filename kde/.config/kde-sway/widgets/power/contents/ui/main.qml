import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.dbus as DBus

PlasmoidItem {
    preferredRepresentation: fullRepresentation

    fullRepresentation: MouseArea {
        implicitWidth: icon.implicitWidth + 16
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        onClicked: DBus.SessionBus.asyncCall({
            service: "org.kde.LogoutPrompt", path: "/LogoutPrompt", iface: "org.kde.LogoutPrompt",
            member: "promptAll", arguments: []
        }, () => {}, error => console.warn("power: prompt failed", error))
        Text {
            id: icon
            anchors.centerIn: parent
            text: "\uf011"
            font.family: "AdwaitaMono Nerd Font Propo"
            font.pixelSize: 15
            color: Kirigami.Theme.textColor
        }
    }
}
