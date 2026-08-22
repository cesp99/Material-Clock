import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid
import "TimeZoneData.js" as TimeZoneData

PlasmoidItem {
    id: root

    property color colorPlasmoid: Plasmoid.configuration.colorHex
    property date now: new Date()
    // If the format shows seconds the clock must tick every second
    readonly property bool showSeconds: Plasmoid.configuration.timeFormat.indexOf("s") !== -1

    // Time zone handling
    readonly property string activeTimeZone: Plasmoid.configuration.selectedTimeZone || "Local"
    readonly property bool useLocalTime: activeTimeZone === "Local"
    // Seconds east of UTC for the selected zone, provided by the time dataengine
    property int timeZoneOffset: 0
    property bool offsetKnown: false

    // Shift "now" so that formatting it in the local zone renders the remote
    // wall-clock time: shifted = now + (remoteOffset - localOffset)
    readonly property date displayDateTime: {
        if (useLocalTime) {
            return now
        }
        var localOffsetSeconds = -now.getTimezoneOffset() * 60
        return new Date(now.getTime() + (timeZoneOffset - localOffsetSeconds) * 1000)
    }

    onActiveTimeZoneChanged: offsetKnown = false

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

    // Supplies the UTC offset of the selected zone and tracks DST changes;
    // only connected when a non-local zone is selected
    Plasma5Support.DataSource {
        id: timeSource
        engine: "time"
        connectedSources: root.useLocalTime ? [] : [root.activeTimeZone]
        interval: 60000
        onNewData: function (sourceName, data) {
            if (sourceName === root.activeTimeZone && data.Offset !== undefined) {
                root.timeZoneOffset = data.Offset
                root.offsetKnown = true
            }
        }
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
            // Hide until the zone offset is known to avoid flashing a wrong time
            visible: root.useLocalTime || root.offsetKnown

            // Date Text (small, centered)
            Text {
                id: dateText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsThin.name
                font.pixelSize: root.height * 0.1
                text: Qt.formatDateTime(root.displayDateTime, Plasmoid.configuration.dateFormat).toLowerCase()
                color: root.colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }

            // Time Text (large, centered)
            Text {
                id: timeText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsRegular.name
                font.pixelSize: root.height * 0.4
                text: Qt.formatDateTime(root.displayDateTime, Plasmoid.configuration.timeFormat)
                color: root.colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }

            // Time Zone Label (only for non-local zones)
            Text {
                id: timeZoneText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsThin.name
                font.pixelSize: root.height * 0.07
                visible: !root.useLocalTime
                // City name only — the UTC offsets in the config labels
                // shift with DST, so they are not repeated here
                text: {
                    if (root.useLocalTime) {
                        return ""
                    }
                    for (var i = 0; i < TimeZoneData.timeZones.length; i++) {
                        if (TimeZoneData.timeZones[i].value === root.activeTimeZone) {
                            var label = TimeZoneData.timeZones[i].text
                            var m = label.match(/\(([^)]+)\)/)
                            return (m ? m[1] : label).toLowerCase()
                        }
                    }
                    return root.activeTimeZone.toLowerCase()
                }
                color: root.colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
