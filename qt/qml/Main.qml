import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import CalorieLink

ApplicationWindow {
    id: window
    width: 980
    height: 760
    minimumWidth: 320
    minimumHeight: 480
    visible: true
    title: qsTr("CalorieLink")

    Material.theme: ThemeManager.effectiveDarkMode ? Material.Dark : Material.Light
    Material.primary: ThemeManager.accentColor
    Material.accent: ThemeManager.accentColor
    Material.background: ThemeManager.canvasColor

    color: ThemeManager.canvasColor

    readonly property bool isCompact: window.width < 680
    readonly property bool isVeryNarrow: window.width < 410
    readonly property int pageMargin: isCompact ? 10 : 16
    readonly property int cardPadding: isCompact ? 12 : 18

    property int mainTabIndex: 0 // 0: Home, 1: History
    property int homeSubTabIndex: 0 // 0: Overview, 1: Add Calorie
    property string selectedMealType: "Lunch"
    property real selectedServings: 1.0

    function openSettings() {
        calorieGoalField.text = String(CalorieTrackerModel.calorieGoal)
        proteinGoalField.text = String(CalorieTrackerModel.proteinGoal)
        settingsDialog.open()
    }

    header: ToolBar {
        id: topBar
        height: 56
        leftPadding: 0
        rightPadding: 0
        topPadding: 0
        bottomPadding: 0
        clip: true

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
            anchors.leftMargin: window.isCompact ? 12 : 16
            anchors.rightMargin: window.isCompact ? 12 : 16
            spacing: window.isCompact ? 6 : 12

            // Brand mark + title
            RowLayout {
                spacing: 8
                Layout.minimumWidth: 0
                Layout.maximumWidth: window.isCompact ? 170 : 280

                Rectangle {
                    width: window.isCompact ? 28 : 32
                    height: window.isCompact ? 28 : 32
                    radius: 8
                    color: ThemeManager.accentColor
                    Layout.alignment: Qt.AlignVCenter

                    DualRingCanvas {
                        anchors.centerIn: parent
                        width: window.isCompact ? 20 : 24
                        height: window.isCompact ? 20 : 24
                        calorieRatio: 0.75
                        proteinRatio: 0.68
                        calorieColor: "#FFFFFF"
                        proteinColor: "#93C5FD"
                        trackColor: "#48FFFFFF"
                        outerStrokeWidth: 2.5
                        innerStrokeWidth: 2.0
                        ringGap: 1.4
                    }
                }

                ColumnLayout {
                    spacing: 0
                    Layout.minimumWidth: 0
                    Label {
                        text: qsTr("CalorieLink")
                        font.pixelSize: window.isCompact ? 15 : 16
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.maximumWidth: window.isVeryNarrow ? 98 : 160
                    }
                    Label {
                        text: qsTr("Calorie & Protein Tracker")
                        font.pixelSize: 11
                        color: ThemeManager.textMutedColor
                        visible: !window.isCompact
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Desktop primary navigation (Home | History) — moved to bottom bar on compact/phone screens
            Rectangle {
                visible: !window.isCompact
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

            // First-time Disable Demo button placed right next to the night mode toggle
            Button {
                visible: CalorieTrackerModel.showHeaderDemoButton
                text: window.isVeryNarrow ? qsTr("No Demo") : qsTr("Disable Demo")
                font.pixelSize: window.isCompact ? 11 : 12
                leftPadding: window.isCompact ? 10 : 14
                rightPadding: window.isCompact ? 10 : 14
                topPadding: 6
                bottomPadding: 6
                implicitHeight: 34
                Layout.alignment: Qt.AlignVCenter
                onClicked: CalorieTrackerModel.disableDemo()
            }

            // Night mode toggle
            Button {
                text: ThemeManager.effectiveDarkMode ? qsTr("Light") : qsTr("Dark")
                flat: true
                font.pixelSize: window.isCompact ? 11 : 12
                leftPadding: window.isCompact ? 8 : 12
                rightPadding: window.isCompact ? 8 : 12
                topPadding: 6
                bottomPadding: 6
                implicitHeight: 34
                Layout.alignment: Qt.AlignVCenter
                onClicked: ThemeManager.toggleDarkMode()
            }

            // Desktop Settings button (mobile Settings lives in bottom bar)
            Button {
                visible: !window.isCompact
                text: qsTr("Settings")
                highlighted: true
                font.pixelSize: 12
                leftPadding: 14
                rightPadding: 14
                topPadding: 6
                bottomPadding: 6
                implicitHeight: 34
                Layout.alignment: Qt.AlignVCenter
                onClicked: window.openSettings()
            }
        }
    }

    // Mobile / Debian phone bottom navigation bar
    footer: ToolBar {
        visible: window.isCompact
        height: window.isCompact ? 56 : 0
        leftPadding: 0
        rightPadding: 0
        topPadding: 0
        bottomPadding: 0
        clip: true

        background: Rectangle {
            color: ThemeManager.surfaceColor
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 1
                color: ThemeManager.borderColor
            }
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            Repeater {
                model: [
                    { label: qsTr("Home"), idx: 0 },
                    { label: qsTr("History"), idx: 1 },
                    { label: qsTr("Settings"), idx: 2 }
                ]
                delegate: Item {
                    required property var modelData
                    readonly property bool active: (modelData.idx < 2 && window.mainTabIndex === modelData.idx)
                                                   || (modelData.idx === 2 && settingsDialog.visible)
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 14, 96)
                        height: 36
                        radius: 10
                        color: active ? ThemeManager.accentTonalColor : "transparent"
                        border.color: active ? ThemeManager.accentBorderColor : "transparent"
                        border.width: active ? 1 : 0

                        Label {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: 13
                            font.weight: active ? Font.Bold : Font.Medium
                            color: active ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (modelData.idx === 2) {
                                window.openSettings()
                            } else {
                                window.mainTabIndex = modelData.idx
                            }
                        }
                    }
                }
            }
        }
    }

    StackLayout {
        anchors.fill: parent
        currentIndex: window.mainTabIndex

        // ===================== HOME VIEW =====================
        ScrollView {
            id: homeScroll
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Item {
                width: homeScroll.availableWidth
                implicitHeight: homeCol.implicitHeight + 28

                ColumnLayout {
                    id: homeCol
                    width: Math.max(240, Math.min(parent.width - (window.pageMargin * 2), 860))
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: window.isCompact ? 12 : 16
                    spacing: window.isCompact ? 12 : 16

                    // Date bar + Home sub-tabs (Overview | Add Calorie)
                    GridLayout {
                        Layout.fillWidth: true
                        columns: window.isCompact ? 1 : 2
                        columnSpacing: 12
                        rowSpacing: 10

                        // Date stepper
                        Rectangle {
                            Layout.fillWidth: window.isCompact
                            radius: 10
                            color: ThemeManager.surfaceColor
                            border.color: ThemeManager.borderColor
                            border.width: 1
                            implicitHeight: 40
                            implicitWidth: dateControls.implicitWidth + 12

                            RowLayout {
                                id: dateControls
                                anchors.fill: parent
                                anchors.leftMargin: 4
                                anchors.rightMargin: 4
                                spacing: 2

                                ToolButton {
                                    text: "‹"
                                    font.pixelSize: 20
                                    implicitWidth: 38
                                    onClicked: CalorieTrackerModel.shiftDay(-1)
                                }
                                Label {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 80
                                    text: CalorieTrackerModel.selectedDateLabel
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.textPrimaryColor
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }
                                ToolButton {
                                    text: "›"
                                    font.pixelSize: 20
                                    implicitWidth: 38
                                    onClicked: CalorieTrackerModel.shiftDay(1)
                                }
                            }
                        }

                        // Overview | Add Calorie sub-tab switcher
                        Rectangle {
                            Layout.fillWidth: window.isCompact
                            Layout.alignment: window.isCompact ? Qt.AlignLeft : Qt.AlignRight
                            radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: ThemeManager.borderColor
                            border.width: 1
                            implicitHeight: 40
                            implicitWidth: window.isCompact ? 200 : subTabRow.implicitWidth + 8

                            RowLayout {
                                id: subTabRow
                                anchors.fill: parent
                                anchors.margins: 4
                                spacing: 4

                                Repeater {
                                    model: [
                                        { label: qsTr("Overview"), idx: 0 },
                                        { label: qsTr("Add Calorie"), idx: 1 }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool active: window.homeSubTabIndex === modelData.idx
                                        Layout.fillWidth: window.isCompact
                                        Layout.fillHeight: true
                                        radius: 7
                                        color: active ? ThemeManager.accentColor : "transparent"
                                        implicitWidth: subLbl.implicitWidth + 24

                                        Label {
                                            id: subLbl
                                            anchors.centerIn: parent
                                            text: modelData.label
                                            font.pixelSize: 13
                                            font.weight: active ? Font.DemiBold : Font.Medium
                                            color: active ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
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
                        clip: true
                        color: ThemeManager.surfaceColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: overviewLayout.implicitHeight + (window.cardPadding * 2)

                        GridLayout {
                            id: overviewLayout
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: window.cardPadding
                            columns: window.width >= 640 ? 2 : 1
                            columnSpacing: 24
                            rowSpacing: 16

                            Item {
                                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                implicitWidth: window.isCompact ? 186 : 210
                                implicitHeight: window.isCompact ? 186 : 210

                                DualRingCanvas {
                                    anchors.fill: parent
                                    calorieRatio: CalorieTrackerModel.selectedDayCalories / Math.max(1, CalorieTrackerModel.calorieGoal)
                                    proteinRatio: CalorieTrackerModel.selectedDayProtein / Math.max(1, CalorieTrackerModel.proteinGoal)
                                    calorieColor: CalorieTrackerModel.selectedDayCalories > CalorieTrackerModel.calorieGoal
                                                  ? ThemeManager.dangerColor
                                                  : ThemeManager.accentColor
                                    proteinColor: ThemeManager.proteinColor
                                    trackColor: ThemeManager.surfaceMutedColor
                                    outerStrokeWidth: window.isCompact ? 12 : 14
                                    innerStrokeWidth: window.isCompact ? 10 : 11
                                    ringGap: window.isCompact ? 6 : 7
                                }

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 2

                                    Label {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: String(CalorieTrackerModel.selectedDayCalories)
                                        font.pixelSize: window.isCompact ? 24 : 28
                                        font.bold: true
                                        color: ThemeManager.textPrimaryColor
                                    }
                                    Label {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: qsTr("of %1 kcal").arg(CalorieTrackerModel.calorieGoal)
                                        font.pixelSize: 11
                                        color: ThemeManager.textSecondaryColor
                                    }
                                    Label {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: qsTr("%1g / %2g P")
                                              .arg(CalorieTrackerModel.selectedDayProtein.toFixed(1))
                                              .arg(CalorieTrackerModel.proteinGoal)
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        color: ThemeManager.proteinColor
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.alignment: Qt.AlignVCenter
                                spacing: 12

                                Label {
                                    Layout.fillWidth: true
                                    text: qsTr("Daily Nutrition Summary")
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                    wrapMode: Text.WordWrap
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    radius: 12
                                    color: ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    implicitHeight: calSummaryRow.implicitHeight + 24

                                    RowLayout {
                                        id: calSummaryRow
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.margins: 12
                                        spacing: 8

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 2
                                            Label {
                                                text: qsTr("Calories")
                                                font.pixelSize: 12
                                                color: ThemeManager.textSecondaryColor
                                            }
                                            Label {
                                                Layout.fillWidth: true
                                                text: qsTr("%1 / %2 kcal")
                                                      .arg(CalorieTrackerModel.selectedDayCalories)
                                                      .arg(CalorieTrackerModel.calorieGoal)
                                                font.pixelSize: window.isCompact ? 14 : 16
                                                font.bold: true
                                                color: ThemeManager.textPrimaryColor
                                                elide: Text.ElideRight
                                            }
                                        }
                                        Label {
                                            readonly property int rem: CalorieTrackerModel.calorieGoal - CalorieTrackerModel.selectedDayCalories
                                            text: rem >= 0 ? qsTr("%1 left").arg(rem) : qsTr("%1 over").arg(-rem)
                                            font.pixelSize: 12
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
                                    implicitHeight: proSummaryRow.implicitHeight + 24

                                    RowLayout {
                                        id: proSummaryRow
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.margins: 12
                                        spacing: 8

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 2
                                            Label {
                                                text: qsTr("Protein")
                                                font.pixelSize: 12
                                                color: ThemeManager.textSecondaryColor
                                            }
                                            Label {
                                                Layout.fillWidth: true
                                                text: qsTr("%1g / %2g")
                                                      .arg(CalorieTrackerModel.selectedDayProtein.toFixed(1))
                                                      .arg(CalorieTrackerModel.proteinGoal)
                                                font.pixelSize: window.isCompact ? 14 : 16
                                                font.bold: true
                                                color: ThemeManager.proteinColor
                                                elide: Text.ElideRight
                                            }
                                        }
                                        Label {
                                            readonly property real remP: Math.max(0, CalorieTrackerModel.proteinGoal - CalorieTrackerModel.selectedDayProtein)
                                            text: remP > 0 ? qsTr("%1g left").arg(remP.toFixed(1)) : qsTr("Goal met")
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                            color: ThemeManager.proteinColor
                                        }
                                    }
                                }

                                Button {
                                    text: qsTr("+ Log Food")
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
                        clip: true
                        color: ThemeManager.surfaceColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: addCalorieLayout.implicitHeight + (window.cardPadding * 2)

                        ColumnLayout {
                            id: addCalorieLayout
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: window.cardPadding
                            spacing: 12

                            GridLayout {
                                Layout.fillWidth: true
                                columns: window.isCompact ? 1 : 2
                                columnSpacing: 10
                                rowSpacing: 8

                                TextField {
                                    id: searchInput
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    placeholderText: qsTr("Search Idli, Dosa, KFC, Coke, Pepsi...")
                                    text: CalorieTrackerModel.searchQuery
                                    onTextChanged: CalorieTrackerModel.searchQuery = text
                                }

                                ComboBox {
                                    id: mealBox
                                    Layout.fillWidth: window.isCompact
                                    Layout.preferredWidth: window.isCompact ? -1 : 140
                                    model: ["Breakfast", "Lunch", "Dinner", "Snack"]
                                    currentIndex: 1
                                    onCurrentTextChanged: window.selectedMealType = currentText
                                }
                            }

                            // Category filter row
                            Flow {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: [
                                        { id: "all", label: qsTr("All") },
                                        { id: "south-indian", label: qsTr("South Indian") },
                                        { id: "fast-food", label: qsTr("KFC & Fast Food") },
                                        { id: "drinks", label: qsTr("Coke & Pepsi") },
                                        { id: "staples", label: qsTr("Staples") }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool selected: CalorieTrackerModel.categoryFilter === modelData.id
                                        radius: 8
                                        color: selected ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                        border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                                        implicitHeight: 32
                                        implicitWidth: catLbl.implicitWidth + 18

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
                                        clip: true
                                        color: ThemeManager.surfaceSubtleColor
                                        border.color: ThemeManager.borderColor
                                        implicitHeight: itemRow.implicitHeight + 18

                                        RowLayout {
                                            id: itemRow
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.margins: 10
                                            spacing: 8

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 2
                                                Label {
                                                    text: modelData.name
                                                    font.pixelSize: 13
                                                    font.weight: Font.DemiBold
                                                    color: ThemeManager.textPrimaryColor
                                                    wrapMode: Text.WordWrap
                                                    Layout.fillWidth: true
                                                }
                                                Label {
                                                    text: qsTr("%1 • %2 kcal • %3g P")
                                                          .arg(modelData.servingLabel)
                                                          .arg(modelData.calories)
                                                          .arg(modelData.protein)
                                                    font.pixelSize: 11
                                                    color: ThemeManager.textSecondaryColor
                                                    wrapMode: Text.WordWrap
                                                    Layout.fillWidth: true
                                                }
                                            }

                                            Button {
                                                text: qsTr("+ Add")
                                                highlighted: true
                                                font.pixelSize: 12
                                                leftPadding: 12
                                                rightPadding: 12
                                                Layout.alignment: Qt.AlignVCenter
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
                                clip: true
                                color: ThemeManager.surfaceSubtleColor
                                border.color: ThemeManager.borderColor
                                implicitHeight: customCol.implicitHeight + 24

                                ColumnLayout {
                                    id: customCol
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 12
                                    spacing: 8

                                    Label {
                                        text: qsTr("Quick Custom Food")
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        color: ThemeManager.textPrimaryColor
                                    }

                                    GridLayout {
                                        Layout.fillWidth: true
                                        columns: window.isCompact ? 2 : 4
                                        columnSpacing: 8
                                        rowSpacing: 8

                                        TextField {
                                            id: customNameField
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            Layout.columnSpan: window.isCompact ? 2 : 1
                                            placeholderText: qsTr("Food name")
                                        }
                                        TextField {
                                            id: customCalField
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            Layout.preferredWidth: window.isCompact ? -1 : 90
                                            placeholderText: qsTr("kcal")
                                            inputMethodHints: Qt.ImhDigitsOnly
                                        }
                                        TextField {
                                            id: customProField
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            Layout.preferredWidth: window.isCompact ? -1 : 90
                                            placeholderText: qsTr("protein g")
                                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                                        }
                                        Button {
                                            text: window.isCompact ? qsTr("Add Custom Food") : qsTr("Add")
                                            highlighted: true
                                            Layout.fillWidth: window.isCompact
                                            Layout.columnSpan: window.isCompact ? 2 : 1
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
                        radius: 16
                        clip: true
                        color: ThemeManager.surfaceColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: eatenCol.implicitHeight + (window.cardPadding * 2)

                        ColumnLayout {
                            id: eatenCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: window.cardPadding
                            spacing: 10

                            GridLayout {
                                Layout.fillWidth: true
                                columns: window.isCompact ? 1 : 2
                                columnSpacing: 8
                                rowSpacing: 2

                                Label {
                                    Layout.fillWidth: true
                                    text: qsTr("Eaten on %1").arg(CalorieTrackerModel.selectedDateLabel)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                    elide: Text.ElideRight
                                }
                                Label {
                                    Layout.fillWidth: window.isCompact
                                    Layout.alignment: window.isCompact ? Qt.AlignLeft : Qt.AlignRight
                                    text: qsTr("%1 items • %2 kcal • %3g protein")
                                          .arg(CalorieTrackerModel.selectedDayEntries.length)
                                          .arg(CalorieTrackerModel.selectedDayCalories)
                                          .arg(CalorieTrackerModel.selectedDayProtein.toFixed(1))
                                    font.pixelSize: 12
                                    color: ThemeManager.textSecondaryColor
                                    wrapMode: Text.WordWrap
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
                                    clip: true
                                    color: ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    implicitHeight: entryRow.implicitHeight + 16

                                    RowLayout {
                                        id: entryRow
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.margins: 10
                                        spacing: 8

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 2
                                            Label {
                                                text: modelData.name
                                                font.pixelSize: 13
                                                font.weight: Font.DemiBold
                                                color: ThemeManager.textPrimaryColor
                                                wrapMode: Text.WordWrap
                                                Layout.fillWidth: true
                                            }
                                            Label {
                                                text: qsTr("%1 • %2 × %3")
                                                      .arg(modelData.mealType)
                                                      .arg(modelData.servings)
                                                      .arg(modelData.servingLabel)
                                                font.pixelSize: 11
                                                color: ThemeManager.textSecondaryColor
                                                wrapMode: Text.WordWrap
                                                Layout.fillWidth: true
                                            }
                                        }

                                        ColumnLayout {
                                            spacing: 1
                                            Label {
                                                Layout.alignment: Qt.AlignRight
                                                text: qsTr("%1 kcal").arg(modelData.calories)
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: ThemeManager.textPrimaryColor
                                            }
                                            Label {
                                                Layout.alignment: Qt.AlignRight
                                                text: qsTr("%1g P").arg(modelData.protein)
                                                font.pixelSize: 11
                                                color: ThemeManager.proteinColor
                                            }
                                        }

                                        ToolButton {
                                            text: "✕"
                                            font.pixelSize: 13
                                            implicitWidth: 32
                                            implicitHeight: 32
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

        // ===================== HISTORY CALENDAR VIEW =====================
        ScrollView {
            id: historyScroll
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Item {
                width: historyScroll.availableWidth
                implicitHeight: historyCol.implicitHeight + 28

                ColumnLayout {
                    id: historyCol
                    width: Math.max(240, Math.min(parent.width - (window.isCompact ? 16 : 32), 900))
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: window.isCompact ? 12 : 16
                    spacing: 14

                    Rectangle {
                        Layout.fillWidth: true
                        radius: 16
                        clip: true
                        color: ThemeManager.surfaceColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: calendarCol.implicitHeight + (window.isCompact ? 20 : 36)

                        ColumnLayout {
                            id: calendarCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: window.isCompact ? 10 : 18
                            spacing: window.isCompact ? 8 : 14

                            RowLayout {
                                Layout.fillWidth: true
                                ToolButton {
                                    text: "‹"
                                    font.pixelSize: 20
                                    implicitWidth: 38
                                    onClicked: CalorieTrackerModel.shiftMonth(-1)
                                }
                                Label {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    horizontalAlignment: Text.AlignHCenter
                                    text: CalorieTrackerModel.historyMonthTitle
                                    font.pixelSize: window.isCompact ? 16 : 18
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                    elide: Text.ElideRight
                                }
                                ToolButton {
                                    text: "›"
                                    font.pixelSize: 20
                                    implicitWidth: 38
                                    onClicked: CalorieTrackerModel.shiftMonth(1)
                                }
                            }

                            // Weekday headers
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 7
                                columnSpacing: window.isCompact ? 3 : 6

                                Repeater {
                                    model: window.isCompact
                                           ? ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                                           : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                                    delegate: Label {
                                        required property string modelData
                                        Layout.fillWidth: true
                                        horizontalAlignment: Text.AlignHCenter
                                        text: modelData
                                        font.pixelSize: window.isCompact ? 11 : 12
                                        font.weight: Font.DemiBold
                                        color: ThemeManager.textMutedColor
                                    }
                                }
                            }

                            // Monthly calendar grid: circle graph above, date anchored at bottom
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 7
                                columnSpacing: window.isCompact ? 3 : 6
                                rowSpacing: window.isCompact ? 4 : 6

                                Repeater {
                                    model: CalorieTrackerModel.monthCalendarCells
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool isSelected: modelData.dateKey === CalorieTrackerModel.selectedDateKey
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        implicitHeight: window.isCompact ? 62 : 94
                                        radius: window.isCompact ? 8 : 11
                                        clip: true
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
                                            anchors.margins: window.isCompact ? 3 : 6
                                            spacing: window.isCompact ? 2 : 4

                                            Item {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true

                                                DualRingCanvas {
                                                    anchors.centerIn: parent
                                                    width: Math.max(18, Math.min(parent.width, parent.height, window.isCompact ? 34 : 52))
                                                    height: width
                                                    calorieRatio: modelData.calorieRatio
                                                    proteinRatio: modelData.proteinRatio
                                                    calorieColor: modelData.overCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                                                    proteinColor: ThemeManager.proteinColor
                                                    trackColor: ThemeManager.surfaceMutedColor
                                                    outerStrokeWidth: window.isCompact ? 3.2 : 5
                                                    innerStrokeWidth: window.isCompact ? 2.6 : 4
                                                    ringGap: window.isCompact ? 1.6 : 2.5
                                                }
                                            }

                                            // Date anchored at the bottom of the cell
                                            Label {
                                                Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
                                                text: String(modelData.dayNumber)
                                                font.pixelSize: window.isCompact ? 10 : 12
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

                            // Legend (wraps cleanly on narrow phones)
                            Flow {
                                Layout.fillWidth: true
                                spacing: 12
                                Label {
                                    text: qsTr("Outer: Calories (max %1 kcal)").arg(CalorieTrackerModel.calorieGoal)
                                    font.pixelSize: 11
                                    color: ThemeManager.accentColor
                                    wrapMode: Text.WordWrap
                                }
                                Label {
                                    text: qsTr("Inner: Protein (max %1g)").arg(CalorieTrackerModel.proteinGoal)
                                    font.pixelSize: 11
                                    color: ThemeManager.proteinColor
                                    wrapMode: Text.WordWrap
                                }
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
        width: Math.min(window.width - 24, 460)
        height: Math.min(settingsCol.implicitHeight + 130, window.height - 32)
        standardButtons: Dialog.Close

        contentItem: ScrollView {
            id: settingsScroll
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                id: settingsCol
                width: settingsScroll.availableWidth
                spacing: 12

                Label {
                    text: qsTr("Theme Mode")
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: ThemeManager.textPrimaryColor
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: [
                            { id: "system", label: qsTr("System") },
                            { id: "light", label: qsTr("Light") },
                            { id: "dark", label: qsTr("Dark") }
                        ]
                        delegate: Button {
                            required property var modelData
                            Layout.fillWidth: true
                            leftPadding: 6
                            rightPadding: 6
                            font.pixelSize: 12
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
                    spacing: 6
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
                            font.pixelSize: 12
                            leftPadding: 10
                            rightPadding: 10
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
                        Layout.minimumWidth: 0
                        Label {
                            text: qsTr("Calories (kcal)")
                            font.pixelSize: 11
                            color: ThemeManager.textSecondaryColor
                        }
                        TextField {
                            id: calorieGoalField
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            inputMethodHints: Qt.ImhDigitsOnly
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Label {
                            text: qsTr("Protein (g)")
                            font.pixelSize: 11
                            color: ThemeManager.textSecondaryColor
                        }
                        TextField {
                            id: proteinGoalField
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 2
                        Label {
                            text: qsTr("Demo Data")
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: ThemeManager.textPrimaryColor
                        }
                        Label {
                            Layout.fillWidth: true
                            text: CalorieTrackerModel.demoMode
                                  ? qsTr("Sample data is active")
                                  : qsTr("Demo mode disabled")
                            font.pixelSize: 11
                            color: ThemeManager.textSecondaryColor
                            wrapMode: Text.WordWrap
                        }
                    }
                    Button {
                        font.pixelSize: 12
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
}
