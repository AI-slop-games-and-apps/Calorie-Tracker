import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import CalorieLink

ApplicationWindow {
    id: window
    width: 980
    height: 760
    minimumWidth: 360
    minimumHeight: 620
    visible: true
    title: qsTr("CalorieLink")

    Material.theme: ThemeManager.effectiveDarkMode ? Material.Dark : Material.Light
    Material.primary: ThemeManager.accentColor
    Material.accent: ThemeManager.accentColor
    Material.background: ThemeManager.canvasColor

    color: ThemeManager.canvasColor

    property int mainTabIndex: 0 // 0: Home, 1: History
    property int homeSubTabIndex: 0 // 0: Overview, 1: Add Calorie
    property string selectedMealType: "Lunch"
    property real selectedServings: 1.0

    header: ToolBar {
        height: 58
        background: Rectangle {
            color: ThemeManager.surfaceColor
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: ThemeManager.borderColor
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            RowLayout {
                spacing: 10
                Rectangle {
                    width: 32
                    height: 32
                    radius: 9
                    color: ThemeManager.accentColor

                    DualRingCanvas {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        calorieRatio: 0.75
                        proteinRatio: 0.68
                        calorieColor: "#FFFFFF"
                        proteinColor: "#93C5FD"
                        trackColor: "#48FFFFFF"
                        outerStrokeWidth: 2.8
                        innerStrokeWidth: 2.2
                        ringGap: 1.5
                    }
                }

                ColumnLayout {
                    spacing: 0
                    Label {
                        text: qsTr("CalorieLink")
                        font.pixelSize: 16
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                    }
                    Label {
                        text: qsTr("Calorie & Protein Tracker")
                        font.pixelSize: 11
                        color: ThemeManager.textMutedColor
                        visible: window.width >= 520
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Main view switcher (Home | History)
            Rectangle {
                radius: 10
                color: ThemeManager.surfaceSubtleColor
                border.color: ThemeManager.borderColor
                border.width: 1
                implicitHeight: 36
                implicitWidth: navRow.implicitWidth + 8

                RowLayout {
                    id: navRow
                    anchors.centerIn: parent
                    spacing: 4

                    Repeater {
                        model: [
                            { label: qsTr("Home"), idx: 0 },
                            { label: qsTr("History"), idx: 1 }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool active: window.mainTabIndex === modelData.idx
                            radius: 7
                            color: active ? ThemeManager.accentColor : "transparent"
                            implicitHeight: 28
                            implicitWidth: navLabel.implicitWidth + 24

                            Label {
                                id: navLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 13
                                font.weight: active ? Font.DemiBold : Font.Medium
                                color: active ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: window.mainTabIndex = modelData.idx
                            }
                        }
                    }
                }
            }

            Button {
                visible: CalorieTrackerModel.showHeaderDemoButton
                text: qsTr("Disable Demo")
                flat: false
                font.pixelSize: 12
                onClicked: CalorieTrackerModel.disableDemo()
            }

            Button {
                text: ThemeManager.effectiveDarkMode ? qsTr("Light") : qsTr("Dark")
                flat: true
                font.pixelSize: 12
                onClicked: ThemeManager.toggleDarkMode()
            }

            Button {
                text: qsTr("Settings")
                highlighted: true
                font.pixelSize: 12
                onClicked: {
                    calorieGoalField.text = String(CalorieTrackerModel.calorieGoal)
                    proteinGoalField.text = String(CalorieTrackerModel.proteinGoal)
                    settingsDialog.open()
                }
            }
        }
    }

    StackLayout {
        anchors.fill: parent
        currentIndex: window.mainTabIndex

        // ===================== HOME VIEW =====================
        ScrollView {
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                width: Math.min(parent.width - 32, 860)
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 16
                spacing: 16

                // Date bar + Home sub-tabs (Overview | Add Calorie)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        radius: 10
                        color: ThemeManager.surfaceColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: 40
                        implicitWidth: dateControls.implicitWidth + 12

                        RowLayout {
                            id: dateControls
                            anchors.centerIn: parent
                            spacing: 4

                            ToolButton {
                                text: "‹"
                                font.pixelSize: 18
                                onClicked: CalorieTrackerModel.shiftDay(-1)
                            }
                            Label {
                                text: CalorieTrackerModel.selectedDateLabel
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                color: ThemeManager.textPrimaryColor
                                horizontalAlignment: Text.AlignHCenter
                                Layout.minimumWidth: 96
                            }
                            ToolButton {
                                text: "›"
                                font.pixelSize: 18
                                onClicked: CalorieTrackerModel.shiftDay(1)
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: 40
                        implicitWidth: subTabRow.implicitWidth + 8

                        RowLayout {
                            id: subTabRow
                            anchors.centerIn: parent
                            spacing: 4

                            Repeater {
                                model: [
                                    { label: qsTr("Overview"), idx: 0 },
                                    { label: qsTr("Add Calorie"), idx: 1 }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool active: window.homeSubTabIndex === modelData.idx
                                    radius: 7
                                    color: active ? ThemeManager.surfaceColor : "transparent"
                                    border.color: active ? ThemeManager.borderColor : "transparent"
                                    border.width: active ? 1 : 0
                                    implicitHeight: 32
                                    implicitWidth: subLbl.implicitWidth + 24

                                    Label {
                                        id: subLbl
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        font.pixelSize: 13
                                        font.weight: active ? Font.DemiBold : Font.Medium
                                        color: active ? ThemeManager.textPrimaryColor : ThemeManager.textSecondaryColor
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: window.homeSubTabIndex = modelData.idx
                                    }
                                }
                            }
                        }
                    }
                }

                // -------- Overview Card --------
                Rectangle {
                    visible: window.homeSubTabIndex === 0
                    Layout.fillWidth: true
                    radius: 16
                    color: ThemeManager.surfaceColor
                    border.color: ThemeManager.borderColor
                    border.width: 1
                    implicitHeight: overviewLayout.implicitHeight + 40

                    GridLayout {
                        id: overviewLayout
                        anchors.fill: parent
                        anchors.margins: 20
                        columns: window.width >= 640 ? 2 : 1
                        columnSpacing: 28
                        rowSpacing: 20

                        Item {
                            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                            implicitWidth: 210
                            implicitHeight: 210

                            DualRingCanvas {
                                anchors.fill: parent
                                calorieRatio: CalorieTrackerModel.selectedDayCalories / Math.max(1, CalorieTrackerModel.calorieGoal)
                                proteinRatio: CalorieTrackerModel.selectedDayProtein / Math.max(1, CalorieTrackerModel.proteinGoal)
                                calorieColor: CalorieTrackerModel.selectedDayCalories > CalorieTrackerModel.calorieGoal
                                              ? ThemeManager.dangerColor
                                              : ThemeManager.accentColor
                                proteinColor: ThemeManager.proteinColor
                                trackColor: ThemeManager.surfaceMutedColor
                                outerStrokeWidth: 14
                                innerStrokeWidth: 11
                                ringGap: 7
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 2

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: String(CalorieTrackerModel.selectedDayCalories)
                                    font.pixelSize: 28
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                }
                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: qsTr("of %1 kcal").arg(CalorieTrackerModel.calorieGoal)
                                    font.pixelSize: 12
                                    color: ThemeManager.textSecondaryColor
                                }
                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: qsTr("%1g / %2g protein")
                                          .arg(CalorieTrackerModel.selectedDayProtein.toFixed(1))
                                          .arg(CalorieTrackerModel.proteinGoal)
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.proteinColor
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 14

                            Label {
                                text: qsTr("Daily Nutrition Summary")
                                font.pixelSize: 17
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                radius: 12
                                color: ThemeManager.surfaceSubtleColor
                                border.color: ThemeManager.borderColor
                                implicitHeight: 68

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    ColumnLayout {
                                        spacing: 2
                                        Label {
                                            text: qsTr("Calories")
                                            font.pixelSize: 12
                                            color: ThemeManager.textSecondaryColor
                                        }
                                        Label {
                                            text: qsTr("%1 / %2 kcal")
                                                  .arg(CalorieTrackerModel.selectedDayCalories)
                                                  .arg(CalorieTrackerModel.calorieGoal)
                                            font.pixelSize: 16
                                            font.bold: true
                                            color: ThemeManager.textPrimaryColor
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                    Label {
                                        readonly property int rem: CalorieTrackerModel.calorieGoal - CalorieTrackerModel.selectedDayCalories
                                        text: rem >= 0 ? qsTr("%1 left").arg(rem) : qsTr("%1 over").arg(-rem)
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        color: rem >= 0 ? ThemeManager.accentColor : ThemeManager.dangerColor
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                radius: 12
                                color: ThemeManager.surfaceSubtleColor
                                border.color: ThemeManager.borderColor
                                implicitHeight: 68

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    ColumnLayout {
                                        spacing: 2
                                        Label {
                                            text: qsTr("Protein")
                                            font.pixelSize: 12
                                            color: ThemeManager.textSecondaryColor
                                        }
                                        Label {
                                            text: qsTr("%1g / %2g")
                                                  .arg(CalorieTrackerModel.selectedDayProtein.toFixed(1))
                                                  .arg(CalorieTrackerModel.proteinGoal)
                                            font.pixelSize: 16
                                            font.bold: true
                                            color: ThemeManager.proteinColor
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                    Label {
                                        readonly property real remP: Math.max(0, CalorieTrackerModel.proteinGoal - CalorieTrackerModel.selectedDayProtein)
                                        text: remP > 0 ? qsTr("%1g to goal").arg(remP.toFixed(1)) : qsTr("Goal met")
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        color: ThemeManager.proteinColor
                                    }
                                }
                            }

                            Button {
                                text: qsTr("+ Log South Indian, KFC, Coke or Pepsi")
                                highlighted: true
                                Layout.fillWidth: true
                                onClicked: window.homeSubTabIndex = 1
                            }
                        }
                    }
                }

                // -------- Add Calorie Card --------
                Rectangle {
                    visible: window.homeSubTabIndex === 1
                    Layout.fillWidth: true
                    radius: 16
                    color: ThemeManager.surfaceColor
                    border.color: ThemeManager.borderColor
                    border.width: 1
                    implicitHeight: addCalorieLayout.implicitHeight + 36

                    ColumnLayout {
                        id: addCalorieLayout
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 14

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            TextField {
                                id: searchInput
                                Layout.fillWidth: true
                                placeholderText: qsTr("Search Idli, Masala Dosa, KFC Zinger, Coca-Cola, Pepsi...")
                                text: CalorieTrackerModel.searchQuery
                                onTextChanged: CalorieTrackerModel.searchQuery = text
                            }

                            ComboBox {
                                id: mealBox
                                model: ["Breakfast", "Lunch", "Dinner", "Snack"]
                                currentIndex: 1
                                onCurrentTextChanged: window.selectedMealType = currentText
                            }
                        }

                        // Category filter row
                        Flow {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: [
                                    { id: "all", label: qsTr("All Foods") },
                                    { id: "south-indian", label: qsTr("South Indian") },
                                    { id: "fast-food", label: qsTr("KFC & Fast Food") },
                                    { id: "drinks", label: qsTr("Coke, Pepsi & Drinks") },
                                    { id: "staples", label: qsTr("High-Protein Staples") }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: CalorieTrackerModel.categoryFilter === modelData.id
                                    radius: 8
                                    color: selected ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                    border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                                    implicitHeight: 32
                                    implicitWidth: catLbl.implicitWidth + 20

                                    Label {
                                        id: catLbl
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: selected ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: CalorieTrackerModel.categoryFilter = modelData.id
                                    }
                                }
                            }
                        }

                        // Catalog list
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: CalorieTrackerModel.catalogItems
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    radius: 11
                                    color: ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    implicitHeight: itemRow.implicitHeight + 18

                                    RowLayout {
                                        id: itemRow
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 10

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Label {
                                                text: modelData.name
                                                font.pixelSize: 14
                                                font.weight: Font.DemiBold
                                                color: ThemeManager.textPrimaryColor
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                            Label {
                                                text: qsTr("%1 • %2 kcal • %3g protein")
                                                      .arg(modelData.servingLabel)
                                                      .arg(modelData.calories)
                                                      .arg(modelData.protein)
                                                font.pixelSize: 12
                                                color: ThemeManager.textSecondaryColor
                                            }
                                        }

                                        Button {
                                            text: qsTr("+ Add")
                                            highlighted: true
                                            font.pixelSize: 12
                                            onClicked: CalorieTrackerModel.addFood(modelData.id, window.selectedMealType, window.selectedServings)
                                        }
                                    }
                                }
                            }
                        }

                        // Quick Custom Entry
                        Rectangle {
                            Layout.fillWidth: true
                            radius: 12
                            color: ThemeManager.surfaceSubtleColor
                            border.color: ThemeManager.borderColor
                            implicitHeight: customCol.implicitHeight + 24

                            ColumnLayout {
                                id: customCol
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Label {
                                    text: qsTr("Quick Custom Food")
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.textPrimaryColor
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    TextField {
                                        id: customNameField
                                        Layout.fillWidth: true
                                        placeholderText: qsTr("Food name")
                                    }
                                    TextField {
                                        id: customCalField
                                        Layout.preferredWidth: 90
                                        placeholderText: qsTr("kcal")
                                        inputMethodHints: Qt.ImhDigitsOnly
                                    }
                                    TextField {
                                        id: customProField
                                        Layout.preferredWidth: 90
                                        placeholderText: qsTr("protein g")
                                        inputMethodHints: Qt.ImhFormattedNumbersOnly
                                    }
                                    Button {
                                        text: qsTr("Add")
                                        highlighted: true
                                        onClicked: {
                                            var cals = parseInt(customCalField.text)
                                            var pro = parseFloat(customProField.text)
                                            if (customNameField.text.trim().length > 0 && !isNaN(cals)) {
                                                CalorieTrackerModel.addCustomFood(
                                                    customNameField.text,
                                                    cals,
                                                    isNaN(pro) ? 0.0 : pro,
                                                    window.selectedMealType
                                                )
                                                customNameField.text = ""
                                                customCalField.text = ""
                                                customProField.text = ""
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // -------- Below: List of things eaten on that day --------
                Rectangle {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 24
                    radius: 16
                    color: ThemeManager.surfaceColor
                    border.color: ThemeManager.borderColor
                    border.width: 1
                    implicitHeight: eatenCol.implicitHeight + 36

                    ColumnLayout {
                        id: eatenCol
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                text: qsTr("Eaten on %1").arg(CalorieTrackerModel.selectedDateLabel)
                                font.pixelSize: 16
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }
                            Item { Layout.fillWidth: true }
                            Label {
                                text: qsTr("%1 items • %2 kcal • %3g protein")
                                      .arg(CalorieTrackerModel.selectedDayEntries.length)
                                      .arg(CalorieTrackerModel.selectedDayCalories)
                                      .arg(CalorieTrackerModel.selectedDayProtein.toFixed(1))
                                font.pixelSize: 12
                                color: ThemeManager.textSecondaryColor
                            }
                        }

                        Label {
                            visible: CalorieTrackerModel.selectedDayEntries.length === 0
                            text: qsTr("No food logged for this date yet. Open Add Calorie above to log a meal.")
                            font.pixelSize: 13
                            color: ThemeManager.textMutedColor
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Repeater {
                            model: CalorieTrackerModel.selectedDayEntries
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                radius: 11
                                color: ThemeManager.surfaceSubtleColor
                                border.color: ThemeManager.borderColor
                                implicitHeight: entryRow.implicitHeight + 16

                                RowLayout {
                                    id: entryRow
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 10

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Label {
                                            text: modelData.name
                                            font.pixelSize: 14
                                            font.weight: Font.DemiBold
                                            color: ThemeManager.textPrimaryColor
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Label {
                                            text: qsTr("%1 • %2 × %3")
                                                  .arg(modelData.mealType)
                                                  .arg(modelData.servings)
                                                  .arg(modelData.servingLabel)
                                            font.pixelSize: 12
                                            color: ThemeManager.textSecondaryColor
                                        }
                                    }

                                    ColumnLayout {
                                        spacing: 1
                                        Label {
                                            Layout.alignment: Qt.AlignRight
                                            text: qsTr("%1 kcal").arg(modelData.calories)
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: ThemeManager.textPrimaryColor
                                        }
                                        Label {
                                            Layout.alignment: Qt.AlignRight
                                            text: qsTr("%1g protein").arg(modelData.protein)
                                            font.pixelSize: 11
                                            color: ThemeManager.proteinColor
                                        }
                                    }

                                    ToolButton {
                                        text: "✕"
                                        font.pixelSize: 13
                                        onClicked: CalorieTrackerModel.removeEntry(modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ===================== HISTORY CALENDAR VIEW =====================
        ScrollView {
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                width: Math.min(parent.width - 32, 900)
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 16
                spacing: 16

                Rectangle {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 24
                    radius: 16
                    color: ThemeManager.surfaceColor
                    border.color: ThemeManager.borderColor
                    border.width: 1
                    implicitHeight: calendarCol.implicitHeight + 36

                    ColumnLayout {
                        id: calendarCol
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 14

                        RowLayout {
                            Layout.fillWidth: true
                            ToolButton {
                                text: "‹"
                                font.pixelSize: 20
                                onClicked: CalorieTrackerModel.shiftMonth(-1)
                            }
                            Label {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: CalorieTrackerModel.historyMonthTitle
                                font.pixelSize: 18
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }
                            ToolButton {
                                text: "›"
                                font.pixelSize: 20
                                onClicked: CalorieTrackerModel.shiftMonth(1)
                            }
                        }

                        // Weekday headers
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 7
                            columnSpacing: 6

                            Repeater {
                                model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                                delegate: Label {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.textMutedColor
                                }
                            }
                        }

                        // Monthly calendar grid: circle graph above, date anchored at bottom
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 7
                            columnSpacing: 6
                            rowSpacing: 6

                            Repeater {
                                model: CalorieTrackerModel.monthCalendarCells
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool isSelected: modelData.dateKey === CalorieTrackerModel.selectedDateKey
                                    Layout.fillWidth: true
                                    implicitHeight: window.width >= 600 ? 94 : 74
                                    radius: 11
                                    opacity: modelData.inCurrentMonth ? 1.0 : 0.42
                                    color: isSelected
                                           ? ThemeManager.accentTonalColor
                                           : ThemeManager.surfaceSubtleColor
                                    border.color: isSelected
                                                  ? ThemeManager.accentColor
                                                  : (modelData.isToday ? ThemeManager.accentBorderColor : ThemeManager.borderColor)
                                    border.width: isSelected ? 2 : 1

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 6
                                        spacing: 4

                                        Item {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true

                                            DualRingCanvas {
                                                anchors.centerIn: parent
                                                width: Math.min(parent.width, parent.height, 52)
                                                height: width
                                                calorieRatio: modelData.calorieRatio
                                                proteinRatio: modelData.proteinRatio
                                                calorieColor: modelData.overCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                                                proteinColor: ThemeManager.proteinColor
                                                trackColor: ThemeManager.surfaceMutedColor
                                                outerStrokeWidth: 5
                                                innerStrokeWidth: 4
                                                ringGap: 2.5
                                            }
                                        }

                                        // Date anchored at the bottom of the cell
                                        Label {
                                            Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
                                            text: String(modelData.dayNumber)
                                            font.pixelSize: 12
                                            font.weight: (isSelected || modelData.isToday) ? Font.Bold : Font.Medium
                                            color: isSelected ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            CalorieTrackerModel.selectedDateKey = modelData.dateKey
                                            window.mainTabIndex = 0
                                        }
                                    }
                                }
                            }
                        }

                        // Legend
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 16
                            Label {
                                text: qsTr("Outer ring: Calories (max %1 kcal)").arg(CalorieTrackerModel.calorieGoal)
                                font.pixelSize: 12
                                color: ThemeManager.accentColor
                            }
                            Label {
                                text: qsTr("Inner ring: Protein (max %1g)").arg(CalorieTrackerModel.proteinGoal)
                                font.pixelSize: 12
                                color: ThemeManager.proteinColor
                            }
                        }
                    }
                }
            }
        }
    }

    // ===================== SETTINGS DIALOG =====================
    Dialog {
        id: settingsDialog
        title: qsTr("CalorieLink Settings")
        modal: true
        anchors.centerIn: parent
        width: Math.min(window.width - 32, 460)
        standardButtons: Dialog.Close

        ColumnLayout {
            width: parent.width
            spacing: 14

            Label {
                text: qsTr("Theme Mode")
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: ThemeManager.textPrimaryColor
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: [
                        { id: "system", label: qsTr("System") },
                        { id: "light", label: qsTr("Light") },
                        { id: "dark", label: qsTr("Dark") }
                    ]
                    delegate: Button {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.label
                        highlighted: ThemeManager.themeMode === modelData.id
                        onClicked: ThemeManager.themeMode = modelData.id
                    }
                }
            }

            Label {
                text: qsTr("Accent Color")
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: ThemeManager.textPrimaryColor
            }

            Flow {
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: [
                        { id: "system", label: qsTr("System") },
                        { id: "cobalt", label: qsTr("Cobalt") },
                        { id: "teal", label: qsTr("Deep Teal") },
                        { id: "sage", label: qsTr("Pine Sage") },
                        { id: "indigo", label: qsTr("Slate Indigo") }
                    ]
                    delegate: Button {
                        required property var modelData
                        text: modelData.label
                        highlighted: ThemeManager.accentId === modelData.id
                        onClicked: ThemeManager.accentId = modelData.id
                    }
                }
            }

            Label {
                text: qsTr("Daily Goals (Ring Max Values)")
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: ThemeManager.textPrimaryColor
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                ColumnLayout {
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("Calories (kcal)")
                        font.pixelSize: 11
                        color: ThemeManager.textSecondaryColor
                    }
                    TextField {
                        id: calorieGoalField
                        Layout.fillWidth: true
                        inputMethodHints: Qt.ImhDigitsOnly
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("Protein (g)")
                        font.pixelSize: 11
                        color: ThemeManager.textSecondaryColor
                    }
                    TextField {
                        id: proteinGoalField
                        Layout.fillWidth: true
                        inputMethodHints: Qt.ImhDigitsOnly
                    }
                }
            }

            Button {
                Layout.fillWidth: true
                text: qsTr("Save Daily Goals")
                highlighted: true
                onClicked: {
                    var c = parseInt(calorieGoalField.text)
                    var p = parseInt(proteinGoalField.text)
                    if (!isNaN(c) && !isNaN(p)) {
                        CalorieTrackerModel.setGoals(c, p)
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label {
                        text: qsTr("Demo Data")
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }
                    Label {
                        text: CalorieTrackerModel.demoMode
                              ? qsTr("Sample data is active")
                              : qsTr("Demo mode disabled")
                        font.pixelSize: 11
                        color: ThemeManager.textSecondaryColor
                    }
                }
                Button {
                    text: CalorieTrackerModel.demoMode ? qsTr("Disable Demo") : qsTr("Enable Demo")
                    onClicked: {
                        if (CalorieTrackerModel.demoMode) {
                            CalorieTrackerModel.disableDemo()
                        } else {
                            CalorieTrackerModel.enableDemo()
                        }
                    }
                }
            }
        }
    }
}
