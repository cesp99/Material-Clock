import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "TimeZoneData.js" as TimeZoneData

Item {
    id: configRoot

    // Properties for configuration
    property alias cfg_colorHex: colorhex.text
    property alias cfg_dateFormat: dateFormatField.text
    property alias cfg_timeFormat: timeFormatField.text
    property string cfg_selectedTimeZone: "Local"

    signal configurationChanged

    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing * 2

        // Color Selector
        ColumnLayout {
            Label {
                text: i18n("Color")
            }
            TextField {
                id: colorhex
                Layout.preferredWidth: 200
                text: cfg_colorHex
                onTextChanged: configurationChanged()
            }
        }

        // Date Format Selector
        ColumnLayout {
            Label {
                text: i18n("Date Format")
            }
            ComboBox {
                id: dateFormatPresets
                Layout.fillWidth: true
                model: [
                    { text: "Weekday, Date Month (e.g., mon, 15 jan)", value: "ddd, d MMM" },
                    { text: "Full Weekday, Date Month (e.g., monday, 15 january)", value: "dddd, d MMMM" },
                    { text: "Numeric Short (e.g., 15/01/2024)", value: "dd/MM/yyyy" },
                    { text: "Numeric Long (e.g., 15 january 2024)", value: "d MMMM yyyy" },
                    { text: "Custom...", value: "custom" }
                ]
                textRole: "text"
                valueRole: "value"

                // Reflect the saved value without clobbering it on dialog load
                Component.onCompleted: {
                    for (var i = 0; i < model.length; i++) {
                        if (model[i].value === dateFormatField.text) {
                            currentIndex = i
                            dateFormatField.readOnly = true
                            return
                        }
                    }
                    currentIndex = model.length - 1
                    dateFormatField.readOnly = false
                }

                onActivated: {
                    if (currentValue !== "custom") {
                        dateFormatField.text = currentValue
                        dateFormatField.readOnly = true
                    } else {
                        dateFormatField.readOnly = false
                        dateFormatField.text = ""
                        dateFormatField.focus = true
                    }
                    configurationChanged()
                }
            }

            // Custom Date Format Input
            TextField {
                id: dateFormatField
                Layout.fillWidth: true
                placeholderText: i18n("Enter custom date format")
                onTextChanged: configurationChanged()
            }
        }

        // Time Format Selector
        ColumnLayout {
            Label {
                text: i18n("Time Format")
            }
            ComboBox {
                id: timeFormatPresets
                Layout.fillWidth: true
                model: [
                    { text: "24-Hour (e.g., 15:45)", value: "HH:mm" },
                    { text: "12-Hour with AM/PM (e.g., 3:45 PM)", value: "h:mm AP" },
                    { text: "Custom...", value: "custom" }
                ]
                textRole: "text"
                valueRole: "value"

                // Reflect the saved value without clobbering it on dialog load
                Component.onCompleted: {
                    for (var i = 0; i < model.length; i++) {
                        if (model[i].value === timeFormatField.text) {
                            currentIndex = i
                            timeFormatField.readOnly = true
                            return
                        }
                    }
                    currentIndex = model.length - 1
                    timeFormatField.readOnly = false
                }

                onActivated: {
                    if (currentValue !== "custom") {
                        timeFormatField.text = currentValue
                        timeFormatField.readOnly = true
                    } else {
                        timeFormatField.readOnly = false
                        timeFormatField.text = ""
                        timeFormatField.focus = true
                    }
                    configurationChanged()
                }
            }

            // Custom Time Format Input
            TextField {
                id: timeFormatField
                Layout.fillWidth: true
                placeholderText: i18n("Enter custom time format")
                onTextChanged: configurationChanged()
            }
        }

        // Time Zone Selector
        ColumnLayout {
            Label {
                text: i18n("Time Zone")
            }
            ComboBox {
                id: timeZoneComboBox
                Layout.fillWidth: true
                // Curated list of major timezones
                model: TimeZoneData.timeZones
                textRole: "text"
                valueRole: "value"
                
                // Helper to safely find index
                function getTimeZoneIndex(val) {
                    for (var i = 0; i < TimeZoneData.timeZones.length; i++) {
                        if (TimeZoneData.timeZones[i].value === val) {
                            return i;
                        }
                    }
                    return 0; // Default to Local (index 0) if not found
                }

                currentIndex: getTimeZoneIndex(cfg_selectedTimeZone)
                
                onActivated: {
                    cfg_selectedTimeZone = currentValue
                    configurationChanged()
                }
            }
        }

        // Tip Text
        Label {
            text: i18n("Format Help: Use Qt date formatting codes (ddd, MMM, HH, mm, etc.)")
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }
    }
}
