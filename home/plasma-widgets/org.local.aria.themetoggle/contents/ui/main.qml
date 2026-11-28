import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

// One panel button: clicking it runs plasma-toggle.nu, which flips Aria light <-> dark.
PlasmoidItem {
    id: root

    Plasmoid.icon: "contrast"
    toolTipMainText: i18n("Switch light/dark theme")

    property bool busy: false

    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            root.busy = false
        }
    }

    // A plain button, shown inline in the panel (like Show Desktop): no popup to expand
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.iconSizes.medium + Kirigami.Units.smallSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height)
            height: width
            source: "contrast"
            active: mouse.containsMouse
            opacity: root.busy ? 0.5 : 1
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: !root.busy
            onClicked: {
                root.busy = true
                runner.connectSource("nu /config/home/plasma-toggle.nu")
            }
        }
    }
}
