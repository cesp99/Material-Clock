import QtQuick 2.12
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.12
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore

PlasmoidItem {
    id: root

    property color colorPlasmoid: Plasmoid.configuration.colorHex
    property var currentDateTime: new Date()

    Plasmoid.backgroundHints: "NoBackground"

    FontLoader {
        id: poppinsThin
        source: Qt.resolvedUrl("../fonts/poppins-thin.ttf")
    }

    FontLoader {
        id: poppinsRegular
        source: Qt.resolvedUrl("../fonts/poppins-regular.ttf")
    }

    Item {
        id: wrapper
        anchors.fill: parent
        anchors.margins: 10

        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width
            spacing: 5

            Text {
                id: dateText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsThin.name
                font.pixelSize: root.height * 0.1
                
                // CORREÇÃO AQUI: Usando Qt.locale() para garantir a tradução correta
                text: Plasmoid.configuration.dateFormat === "" 
                      ? Qt.locale().toString(root.currentDateTime, Locale.LongFormat) 
                      : Qt.locale().toString(root.currentDateTime, Plasmoid.configuration.dateFormat)
                
                color: colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                id: timeText
                Layout.alignment: Qt.AlignHCenter
                font.family: poppinsRegular.name
                font.pixelSize: root.height * 0.4
                
                // CORREÇÃO AQUI: Mesmo ajuste para a hora
                text: Plasmoid.configuration.timeFormat === "" 
                      ? Qt.locale().toString(root.currentDateTime, Locale.ShortFormat) 
                      : Qt.locale().toString(root.currentDateTime, Plasmoid.configuration.timeFormat)
                
                color: colorPlasmoid
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.currentDateTime = new Date()
        }
    }
}