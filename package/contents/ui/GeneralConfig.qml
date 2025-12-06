import QtQuick 2.12
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.11
import org.kde.plasma.core 2.0 as PlasmaCore

Item {
    id: configRoot

    property alias cfg_colorHex: colorhex.text
    property alias cfg_dateFormat: dateFormatField.text
    property alias cfg_timeFormat: timeFormatField.text

    signal configurationChanged

    ColumnLayout {
        spacing: units.smallSpacing * 2

        ColumnLayout {
            Label {
                text: i18n("Color")
            }
            TextField {
                id: colorhex
                width: 200
                text: cfg_colorHex
                onTextChanged: configurationChanged()
            }
        }

        ColumnLayout {
            Label {
                text: i18n("Date Format")
            }
            ComboBox {
                id: dateFormatPresets
                Layout.fillWidth: true
                model: [
                    { text: i18n("System Default"), value: "" },
                    { text: i18n("Weekday, Date Month (e.g. Mon, 15 Jan)"), value: "ddd, d MMM" },
                    { text: i18n("Full Weekday, Date Month (e.g. Monday, 15 January)"), value: "dddd, d MMMM" },
                    { text: i18n("Numeric Short (e.g. 15/01/2024)"), value: "dd/MM/yyyy" },
                    { text: i18n("Numeric Long (e.g. 15 January 2024)"), value: "d MMMM yyyy" },
                    { text: i18n("Custom..."), value: "custom" }
                ]
                textRole: "text"
                valueRole: "value"

                currentIndex: {
                    var index = 0;
                    for (var i = 0; i < model.length; i++) {
                        if (model[i].value === cfg_dateFormat) {
                            index = i;
                            break;
                        }
                    }
                    if (index === 0 && cfg_dateFormat !== "") return model.length - 1; 
                    return index;
                }

                onActivated: {
                    if (currentValue !== "custom") {
                        dateFormatField.text = currentValue
                        dateFormatField.readOnly = true
                    } else {
                        dateFormatField.readOnly = false
                        dateFormatField.focus = true
                        if (dateFormatField.text === "") dateFormatField.text = "dd/MM/yyyy"
                    }
                    configurationChanged()
                }
            }

            TextField {
                id: dateFormatField
                Layout.fillWidth: true
                readOnly: dateFormatPresets.currentValue !== "custom"
                visible: dateFormatPresets.currentValue === "custom"
                placeholderText: i18n("Enter custom date format")
                onTextChanged: configurationChanged()
            }
        }

        ColumnLayout {
            Label {
                text: i18n("Time Format")
            }
            ComboBox {
                id: timeFormatPresets
                Layout.fillWidth: true
                model: [
                    { text: i18n("System Default"), value: "" },
                    { text: i18n("24-Hour (e.g. 15:45)"), value: "HH:mm" },
                    { text: i18n("12-Hour with AM/PM (e.g. 3:45 PM)"), value: "h:mm AP" },
                    { text: i18n("Custom..."), value: "custom" }
                ]
                textRole: "text"
                valueRole: "value"

                currentIndex: {
                    var index = 0;
                    for (var i = 0; i < model.length; i++) {
                        if (model[i].value === cfg_timeFormat) {
                            index = i;
                            break;
                        }
                    }
                    if (index === 0 && cfg_timeFormat !== "") return model.length - 1;
                    return index;
                }

                onActivated: {
                    if (currentValue !== "custom") {
                        timeFormatField.text = currentValue
                        timeFormatField.readOnly = true
                    } else {
                        timeFormatField.readOnly = false
                        timeFormatField.focus = true
                    }
                    configurationChanged()
                }
            }

            TextField {
                id: timeFormatField
                Layout.fillWidth: true
                readOnly: timeFormatPresets.currentValue !== "custom"
                visible: timeFormatPresets.currentValue === "custom"
                placeholderText: i18n("Enter custom time format")
                onTextChanged: configurationChanged()
            }
        }

        Label {
            text: i18n("Leave options as 'System Default' to use your KDE Regional Settings.")
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            opacity: 0.6
        }
    }
}