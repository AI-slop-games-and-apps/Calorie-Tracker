import QtQuick
import QtQuick.Layouts
import CalorieLink

Rectangle {
    id: root

    property bool compact: false
    property string mealFilter: "all"
    signal openAddFoodRequested()

    function formatInt(val) {
        return Math.round(val).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    function formatServings(s) {
        if (Math.abs(s - Math.round(s)) < 0.01) {
            return Math.round(s) + "×";
        }
        return s.toFixed(1) + "×";
    }

    readonly property var allEntries: CalorieTrackerModel.selectedDayEntries
    readonly property var filteredEntries: {
        if (mealFilter === "all") return allEntries;
        var out = [];
        for (var i = 0; i < allEntries.length; ++i) {
            if (allEntries[i].mealType === mealFilter) {
                out.push(allEntries[i]);
            }
        }
        return out;
    }

    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderColor
    border.width: 1
    radius: 16
    implicitHeight: mainCol.implicitHeight

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        // Header + Meal filter tabs
        Item {
            Layout.fillWidth: true
            implicitHeight: headerCol.implicitHeight + (root.compact ? 24 : 32)

            ColumnLayout {
                id: headerCol
                anchors.fill: parent
                anchors.leftMargin: root.compact ? 14 : 20
                anchors.rightMargin: root.compact ? 14 : 20
                anchors.topMargin: root.compact ? 12 : 16
                anchors.bottomMargin: root.compact ? 12 : 16
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 2

                        Text {
                            text: "Eaten on " + CalorieTrackerModel.selectedDateLabel
                            font.pixelSize: 15
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: root.allEntries.length === 0
                                  ? "No foods logged yet for this day"
                                  : root.allEntries.length + " " + (root.allEntries.length === 1 ? "item" : "items")
                                    + " · " + root.formatInt(CalorieTrackerModel.selectedDayCalories) + " kcal · "
                                    + CalorieTrackerModel.selectedDayProtein.toFixed(1) + "g protein"
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                // Meal filter chips (single clean row, zero overflow/wrapping)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: root.compact ? 4 : 6

                    Repeater {
                        model: [
                            { id: "all", label: "All Meals" },
                            { id: "Breakfast", label: "Breakfast" },
                            { id: "Lunch", label: "Lunch" },
                            { id: "Dinner", label: "Dinner" },
                            { id: "Snack", label: "Snack" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.mealFilter === modelData.id
                            Layout.fillWidth: root.compact
                            implicitHeight: 30
                            implicitWidth: chipTxt.implicitWidth + (root.compact ? 10 : 20)
                            radius: 8
                            color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                            border.color: selected ? ThemeManager.accentBorderColor : ThemeManager.borderColor
                            border.width: 1

                            Text {
                                id: chipTxt
                                anchors.centerIn: parent
                                text: (modelData.id === "all" && root.compact) ? "All" : modelData.label
                                font.pixelSize: root.compact ? 10 : 11
                                font.weight: selected ? Font.DemiBold : Font.Medium
                                color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.mealFilter = modelData.id
                            }
                        }
                    }

                    Item {
                        visible: !root.compact
                        Layout.fillWidth: true
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor
        }

        // Empty state
        Item {
            visible: root.filteredEntries.length === 0
            Layout.fillWidth: true
            implicitHeight: emptyCol.implicitHeight + 48

            ColumnLayout {
                id: emptyCol
                anchors.centerIn: parent
                width: Math.min(parent.width - 32, 340)
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.allEntries.length === 0 ? "Nothing logged yet" : "No items in this meal"
                    font.pixelSize: 14
                    font.bold: true
                    color: ThemeManager.textPrimaryColor
                }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: root.allEntries.length === 0
                          ? "Add South Indian dishes, KFC meals, Coca-Cola, Pepsi, or a custom food to start filling your rings."
                          : "Switch to All Meals or log a new item under " + root.mealFilter + "."
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 6
                    implicitHeight: 40
                    implicitWidth: ctaRow.implicitWidth + 28
                    radius: 10
                    color: ctaArea.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor

                    RowLayout {
                        id: ctaRow
                        anchors.centerIn: parent
                        spacing: 6

                        AppIcon {
                            name: "plus"
                            implicitWidth: 15
                            implicitHeight: 15
                            color: ThemeManager.onAccentColor
                        }
                        Text {
                            text: root.allEntries.length === 0 ? "Add first meal" : "Add food"
                            font.pixelSize: 12
                            font.bold: true
                            color: ThemeManager.onAccentColor
                        }
                    }

                    MouseArea {
                        id: ctaArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.openAddFoodRequested()
                    }
                }
            }
        }

        // Hairline-divided entry list
        ColumnLayout {
            visible: root.filteredEntries.length > 0
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: root.filteredEntries

                delegate: ColumnLayout {
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    spacing: 0

                    Rectangle {
                        visible: index > 0
                        Layout.fillWidth: true
                        height: 1
                        color: ThemeManager.borderColor
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: rowCol.implicitHeight + 22
                        color: rowHover.containsMouse ? ThemeManager.surfaceSubtleColor : "transparent"

                        MouseArea {
                            id: rowHover
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.NoButton
                        }

                        ColumnLayout {
                            id: rowCol
                            anchors.fill: parent
                            anchors.leftMargin: root.compact ? 14 : 20
                            anchors.rightMargin: root.compact ? 14 : 20
                            anchors.topMargin: 11
                            anchors.bottomMargin: 11
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: ThemeManager.textPrimaryColor
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.mealType + " · " + modelData.categoryLabel + " · "
                                              + root.formatServings(modelData.servings) + " " + modelData.servingLabel
                                        font.pixelSize: 11
                                        color: ThemeManager.textMutedColor
                                        elide: Text.ElideRight
                                    }
                                }

                                // Desktop inline controls
                                RowLayout {
                                    visible: !root.compact
                                    spacing: 12

                                    // Serving stepper
                                    Rectangle {
                                        implicitWidth: 96
                                        implicitHeight: 32
                                        radius: 8
                                        color: ThemeManager.surfaceSubtleColor
                                        border.color: ThemeManager.borderColor
                                        border.width: 1

                                        RowLayout {
                                            anchors.fill: parent
                                            spacing: 0

                                            Item {
                                                Layout.preferredWidth: 30
                                                Layout.fillHeight: true
                                                AppIcon {
                                                    anchors.centerIn: parent
                                                    name: "minus"
                                                    implicitWidth: 13
                                                    implicitHeight: 13
                                                    color: ThemeManager.textSecondaryColor
                                                }
                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: CalorieTrackerModel.updateEntryServings(modelData.id, modelData.servings - 0.5)
                                                }
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                text: root.formatServings(modelData.servings)
                                                font.pixelSize: 11
                                                font.bold: true
                                                color: ThemeManager.textPrimaryColor
                                            }
                                            Item {
                                                Layout.preferredWidth: 30
                                                Layout.fillHeight: true
                                                AppIcon {
                                                    anchors.centerIn: parent
                                                    name: "plus"
                                                    implicitWidth: 13
                                                    implicitHeight: 13
                                                    color: ThemeManager.textSecondaryColor
                                                }
                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: CalorieTrackerModel.updateEntryServings(modelData.id, modelData.servings + 0.5)
                                                }
                                            }
                                        }
                                    }

                                    Column {
                                        width: 78
                                        Text {
                                            width: parent.width
                                            horizontalAlignment: Text.AlignRight
                                            text: root.formatInt(modelData.calories) + " kcal"
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: ThemeManager.textPrimaryColor
                                        }
                                        Text {
                                            width: parent.width
                                            horizontalAlignment: Text.AlignRight
                                            text: modelData.protein.toFixed(1) + "g P"
                                            font.pixelSize: 11
                                            font.weight: Font.DemiBold
                                            color: ThemeManager.proteinColor
                                        }
                                    }

                                    Rectangle {
                                        implicitWidth: 34
                                        implicitHeight: 34
                                        radius: 8
                                        color: delDeskArea.containsMouse ? ThemeManager.dangerTonalColor : "transparent"

                                        AppIcon {
                                            anchors.centerIn: parent
                                            name: "trash"
                                            implicitWidth: 15
                                            implicitHeight: 15
                                            color: delDeskArea.containsMouse ? ThemeManager.dangerColor : ThemeManager.textMutedColor
                                        }
                                        MouseArea {
                                            id: delDeskArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: CalorieTrackerModel.removeEntry(modelData.id)
                                        }
                                    }
                                }
                            }

                            // Compact mobile second line (stepper + nutrition + trash)
                            RowLayout {
                                visible: root.compact
                                Layout.fillWidth: true
                                spacing: 8

                                Rectangle {
                                    implicitWidth: 96
                                    implicitHeight: 32
                                    radius: 8
                                    color: ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        spacing: 0

                                        Item {
                                            Layout.preferredWidth: 30
                                            Layout.fillHeight: true
                                            AppIcon {
                                                anchors.centerIn: parent
                                                name: "minus"
                                                implicitWidth: 13
                                                implicitHeight: 13
                                                color: ThemeManager.textSecondaryColor
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: CalorieTrackerModel.updateEntryServings(modelData.id, modelData.servings - 0.5)
                                            }
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            horizontalAlignment: Text.AlignHCenter
                                            text: root.formatServings(modelData.servings)
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: ThemeManager.textPrimaryColor
                                        }
                                        Item {
                                            Layout.preferredWidth: 30
                                            Layout.fillHeight: true
                                            AppIcon {
                                                anchors.centerIn: parent
                                                name: "plus"
                                                implicitWidth: 13
                                                implicitHeight: 13
                                                color: ThemeManager.textSecondaryColor
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: CalorieTrackerModel.updateEntryServings(modelData.id, modelData.servings + 0.5)
                                            }
                                        }
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: root.formatInt(modelData.calories) + " kcal"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                }
                                Text {
                                    text: "· " + modelData.protein.toFixed(1) + "g P"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.proteinColor
                                }

                                Rectangle {
                                    implicitWidth: 34
                                    implicitHeight: 34
                                    radius: 8
                                    color: delMobArea.pressed ? ThemeManager.dangerTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    border.width: 1

                                    AppIcon {
                                        anchors.centerIn: parent
                                        name: "trash"
                                        implicitWidth: 14
                                        implicitHeight: 14
                                        color: ThemeManager.dangerColor
                                    }
                                    MouseArea {
                                        id: delMobArea
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: CalorieTrackerModel.removeEntry(modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
