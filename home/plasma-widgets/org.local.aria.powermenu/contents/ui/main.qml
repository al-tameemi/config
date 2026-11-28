import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.sessions

// One panel button; clicking it opens a popup with Sleep / Log out / Restart / Shut down.
// The actions go through Plasma's own session module and use its default confirmation prompt.
PlasmoidItem {
    id: root

    Plasmoid.icon: "system-shutdown"
    toolTipMainText: i18n("Power")

    SessionManagement { id: session }

    compactRepresentation: Item {
        id: compact
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height)
            height: width
            source: "system-shutdown"
            active: mouse.containsMouse
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: ColumnLayout {
        spacing: 0
        Layout.minimumWidth: Kirigami.Units.gridUnit * 11
        Layout.preferredWidth: Kirigami.Units.gridUnit * 11

        PlasmaComponents3.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("Sleep")
            icon.name: "system-suspend"
            enabled: session.canSuspend
            onClicked: { root.expanded = false; session.suspend(); }
        }
        PlasmaComponents3.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("Log out")
            icon.name: "system-log-out"
            enabled: session.canLogout
            onClicked: { root.expanded = false; session.requestLogout(); }
        }
        PlasmaComponents3.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("Restart")
            icon.name: "system-reboot"
            enabled: session.canReboot
            onClicked: { root.expanded = false; session.requestReboot(); }
        }
        PlasmaComponents3.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("Shut down")
            icon.name: "system-shutdown"
            enabled: session.canShutdown
            onClicked: { root.expanded = false; session.requestShutdown(); }
        }
    }
}
