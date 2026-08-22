import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property color colorPlasmoid: Plasmoid.configuration.colorHex
    property date now: new Date()
    // If the format shows seconds the clock must tick every second
    readonly property bool showSeconds: Plasmoid.configuration.timeFormat.indexOf("s") !== -1

    // Transparent background
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    FontLoader {
        id: poppinsThin
        source: Qt.resolvedUrl("../fonts/poppins-thin.ttf")
    }

    FontLoader {
        id: poppinsRegular
        source: Qt.resolvedUrl("../fonts/poppins-regular.ttf")
    }

    // Timer for updating time and date, aligned to the next
    // second/minute boundary so the display never lags
    Timer {
        running: true
        repeat: true
        interval: root.showSeconds
                  ? 1000 - root.now.getMilliseconds()
                  : 60000 - (root.now.getSeconds() * 1000 + root.now.getMilliseconds())
        onTriggered: root.now = new Date()
    }

    // Centered layout container
    Item {
        id: wrapper
        anchors.fill: parent
        anchors.margins: 10

        // Vertical layout for better alignment
        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width
            spacing: 5

            // Date Text (small, centered)
            Text {
                id: dateText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsThin.name
                font.pixelSize: root.height * 0.1
                text: Qt.formatDateTime(root.now, Plasmoid.configuration.dateFormat).toLowerCase()
                color: root.colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }

            // Time Text (large, centered)
            Text {
                id: timeText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsRegular.name
                font.pixelSize: root.height * 0.4
                text: Qt.formatDateTime(root.now, Plasmoid.configuration.timeFormat)
                color: root.colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
