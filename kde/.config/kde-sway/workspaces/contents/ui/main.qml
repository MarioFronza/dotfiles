import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.plasma.workspace.dbus as DBus

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    property var occupied: ({})

    function refresh() {
        const found = {};
        for (let i = 0; i < windows.count; i++) {
            const w = windows.objectAt(i);
            if (!w || !w.isWindow || w.everywhere) continue;
            for (const id of w.desktops) found[String(id)] = true;
        }
        occupied = found;
    }

    function activate(number) {
        DBus.SessionBus.asyncCall({
            service: "org.kde.KWin", path: "/KWin", iface: "org.kde.KWin",
            member: "setCurrentDesktop", arguments: [new DBus.int32(number)]
        }, () => {}, error => console.warn("workspaces: switch failed", error));
    }

    TaskManager.VirtualDesktopInfo { id: info }
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: false
        filterByActivity: false
        filterByScreen: false
    }
    Instantiator {
        id: windows
        model: tasks
        delegate: QtObject {
            required property var model
            readonly property bool isWindow: model.IsWindow === true
            readonly property bool everywhere: model.IsOnAllVirtualDesktops === true
            readonly property var desktops: model.VirtualDesktops || []
            onIsWindowChanged: Qt.callLater(root.refresh)
            onEverywhereChanged: Qt.callLater(root.refresh)
            onDesktopsChanged: Qt.callLater(root.refresh)
        }
        onObjectAdded: Qt.callLater(root.refresh)
        onObjectRemoved: Qt.callLater(root.refresh)
    }

    fullRepresentation: RowLayout {
        spacing: 0
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Repeater {
            model: info.desktopIds
            delegate: MouseArea {
                id: item
                required property var modelData
                required property int index
                readonly property bool current: String(info.currentDesktop) === String(modelData)
                visible: root.occupied[String(modelData)] === true
                Layout.fillHeight: true
                implicitWidth: label.implicitWidth + 15
                onClicked: root.activate(item.index + 1)
                Text {
                    id: label
                    anchors.centerIn: parent
                    text: item.index + 1
                    font.family: "AdwaitaMono Nerd Font Propo"
                    font.pixelSize: 15
                    color: item.current ? "#7aa2f7" : Kirigami.Theme.textColor
                    opacity: item.current ? 1 : 0.6
                }
            }
        }
    }
}
