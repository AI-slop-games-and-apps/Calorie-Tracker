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
    property int settingsTabIndex: 0 // 0: Appearance, 1: Goals, 2: Demo, 3: About
    property string settingsStatusText: ""
    property bool settingsStatusError: false
    property string selectedMealType: "Lunch"
    property real selectedServings: 1.0

    function openSettings(tabIdx) {
        if (tabIdx !== undefined) {
            window.settingsTabIndex = tabIdx
        }
        window.settingsStatusText = ""
        window.settingsStatusError = false
        calorieGoalField.text = String(CalorieTrackerModel.calorieGoal)
        proteinGoalField.text = String(CalorieTrackerModel.proteinGoal)
        settingsPopup.open()
    }

    header: ToolBar {
        id: topBar
        height: 58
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
                Layout.maximumWidth: window.isCompact ? 180 : 280

                Rectangle {
                    width: window.isCompact ? 30 : 32
                    height: window.isCompact ? 30 : 32
                    radius: 8
                    color: ThemeManager.accentColor
                    Layout.alignment: Qt.AlignVCenter

                    DualRingCanvas {
                        anchors.centerIn: parent
                        width: window.isCompact ? 22 : 24
                        height: window.isCompact ? 22 : 24
                        calorieRatio: 0.75
                        proteinRatio: 0.68
                        calorieColor: "#FFFFFF"
                        proteinColor: "#93C5FD"
                        trackColor: "#55FFFFFF"
                        outerStrokeWidth: 2.6
                        innerStrokeWidth: 2.0
                        ringGap: 1.5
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
                        Layout.maximumWidth: window.isVeryNarrow ? 105 : 160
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

            // Desktop primary navigation (Home | History) with icons
            Rectangle {
                visible: !window.isCompact
                radius: 10
                color: ThemeManager.surfaceSubtleColor
                border.color: ThemeManager.borderColor
                border.width: 1
                implicitHeight: 38
                implicitWidth: navRow.implicitWidth + 8

                RowLayout {
                    id: navRow
                    anchors.centerIn: parent
                    spacing: 4

                    Repeater {
                        model: [
                            { label: qsTr("Home"), icon: "home", idx: 0 },
                            { label: qsTr("History"), icon: "history", idx: 1 }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool active: window.mainTabIndex === modelData.idx
                            radius: 7
                            color: active ? ThemeManager.accentColor : "transparent"
                            implicitHeight: 30
                            implicitWidth: navItemRow.implicitWidth + 20

                            Row {
                                id: navItemRow
                                anchors.centerIn: parent
                                spacing: 6

                                AppIcon {
                                    width: 15
                                    height: 15
                                    name: modelData.icon
                                    color: active ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Label {
                                    text: modelData.label
                                    font.pixelSize: 13
                                    font.weight: active ? Font.DemiBold : Font.Medium
                                    color: active ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                    anchors.verticalCenter: parent.verticalCenter
                                }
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

            // First-time Disable Demo button placed right next to night mode icon
            Rectangle {
                visible: CalorieTrackerModel.showHeaderDemoButton
                radius: 10
                color: demoBtnMouse.pressed ? ThemeManager.accentColor : ThemeManager.accentTonalColor
                border.color: ThemeManager.accentBorderColor
                border.width: 1
                implicitHeight: 36
                implicitWidth: demoBtnRow.implicitWidth + (window.isCompact ? 16 : 20)
                Layout.alignment: Qt.AlignVCenter

                Row {
                    id: demoBtnRow
                    anchors.centerIn: parent
                    spacing: 5

                    AppIcon {
                        width: 15
                        height: 15
                        name: "demo-off"
                        color: demoBtnMouse.pressed ? ThemeManager.onAccentColor : ThemeManager.accentColor
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Label {
                        text: window.isVeryNarrow ? qsTr("No Demo") : qsTr("Disable Demo")
                        font.pixelSize: window.isCompact ? 11 : 12
                        font.weight: Font.DemiBold
                        color: demoBtnMouse.pressed ? ThemeManager.onAccentColor : ThemeManager.accentColor
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: demoBtnMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: CalorieTrackerModel.disableDemo()
                }
            }

            // Night mode icon toggle
            Rectangle {
                width: 36
                height: 36
                radius: 10
                color: themeBtnMouse.pressed ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                border.color: ThemeManager.borderColor
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                AppIcon {
                    anchors.centerIn: parent
                    width: 17
                    height: 17
                    name: ThemeManager.effectiveDarkMode ? "sun" : "moon"
                    color: ThemeManager.textPrimaryColor
                }

                MouseArea {
                    id: themeBtnMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ThemeManager.toggleDarkMode()
                }
            }

            // Desktop Settings button with icon (mobile Settings lives in bottom bar)
            Rectangle {
                visible: !window.isCompact
                radius: 10
                color: settingsBtnMouse.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor
                implicitHeight: 36
                implicitWidth: settingsBtnRow.implicitWidth + 22
                Layout.alignment: Qt.AlignVCenter

                Row {
                    id: settingsBtnRow
                    anchors.centerIn: parent
                    spacing: 6

                    AppIcon {
                        width: 15
                        height: 15
                        name: "settings"
                        color: ThemeManager.onAccentColor
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Label {
                        text: qsTr("Settings")
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: ThemeManager.onAccentColor
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: settingsBtnMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: window.openSettings(0)
                }
            }
        }
    }

    // Mobile / Debian phone bottom navigation bar with crisp icons
    footer: ToolBar {
        visible: window.isCompact
        height: window.isCompact ? 62 : 0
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
                    { label: qsTr("Home"), icon: "home", idx: 0 },
                    { label: qsTr("History"), icon: "history", idx: 1 },
                    { label: qsTr("Settings"), icon: "settings", idx: 2 }
                ]
                delegate: Item {
                    required property var modelData
                    readonly property bool active: (modelData.idx < 2 && window.mainTabIndex === modelData.idx && !settingsPopup.visible)
                                                   || (modelData.idx === 2 && settingsPopup.visible)
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Column {
                        anchors.centerIn: parent
                        spacing: 3

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 52
                            height: 28
                            radius: 14
                            color: active ? ThemeManager.accentTonalColor : "transparent"

                            AppIcon {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                name: modelData.icon
                                color: active ? ThemeManager.accentColor : ThemeManager.textMutedColor
                            }
                        }

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            font.pixelSize: 11
                            font.weight: active ? Font.Bold : Font.Medium
                            color: active ? ThemeManager.accentColor : ThemeManager.textMutedColor
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (modelData.idx === 2) {
                                window.openSettings(0)
                            } else {
                                settingsPopup.close()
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

                                Rectangle {
                                    width: 34
                                    height: 32
                                    radius: 7
                                    color: prevDayMouse.pressed ? ThemeManager.surfaceMutedColor : "transparent"
                                    AppIcon {
                                        anchors.centerIn: parent
                                        width: 17
                                        height: 17
                                        name: "chevron-left"
                                        color: ThemeManager.textPrimaryColor
                                    }
                                    MouseArea {
                                        id: prevDayMouse
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: CalorieTrackerModel.shiftDay(-1)
                                    }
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
                                Rectangle {
                                    width: 34
                                    height: 32
                                    radius: 7
                                    color: nextDayMouse.pressed ? ThemeManager.surfaceMutedColor : "transparent"
                                    AppIcon {
                                        anchors.centerIn: parent
                                        width: 17
                                        height: 17
                                        name: "chevron-right"
                                        color: ThemeManager.textPrimaryColor
                                    }
                                    MouseArea {
                                        id: nextDayMouse
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: CalorieTrackerModel.shiftDay(1)
                                    }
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
                                        { label: qsTr("Overview"), icon: "pie", idx: 0 },
                                        { label: qsTr("Add Calorie"), icon: "plus", idx: 1 }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool active: window.homeSubTabIndex === modelData.idx
                                        Layout.fillWidth: window.isCompact
                                        Layout.fillHeight: true
                                        radius: 7
                                        color: active ? ThemeManager.accentColor : "transparent"
                                        implicitWidth: subItemRow.implicitWidth + 24

                                        Row {
                                            id: subItemRow
                                            anchors.centerIn: parent
                                            spacing: 6

                                            AppIcon {
                                                width: 14
                                                height: 14
                                                name: modelData.icon
                                                color: active ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                                anchors.verticalCenter: parent.verticalCenter
                                            }

                                            Label {
                                                text: modelData.label
                                                font.pixelSize: 13
                                                font.weight: active ? Font.DemiBold : Font.Medium
                                                color: active ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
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

                                        Rectangle {
                                            width: 32
                                            height: 32
                                            radius: 8
                                            color: delMouse.pressed ? ThemeManager.surfaceMutedColor : "transparent"
                                            Layout.alignment: Qt.AlignVCenter

                                            AppIcon {
                                                anchors.centerIn: parent
                                                width: 16
                                                height: 16
                                                name: "trash"
                                                color: delMouse.pressed ? ThemeManager.dangerColor : ThemeManager.textMutedColor
                                            }

                                            MouseArea {
                                                id: delMouse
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
                                Rectangle {
                                    width: 36
                                    height: 36
                                    radius: 9
                                    color: prevMonthMouse.pressed ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    border.width: 1

                                    AppIcon {
                                        anchors.centerIn: parent
                                        width: 17
                                        height: 17
                                        name: "chevron-left"
                                        color: ThemeManager.textPrimaryColor
                                    }

                                    MouseArea {
                                        id: prevMonthMouse
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: CalorieTrackerModel.shiftMonth(-1)
                                    }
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
                                Rectangle {
                                    width: 36
                                    height: 36
                                    radius: 9
                                    color: nextMonthMouse.pressed ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                                    border.color: ThemeManager.borderColor
                                    border.width: 1

                                    AppIcon {
                                        anchors.centerIn: parent
                                        width: 17
                                        height: 17
                                        name: "chevron-right"
                                        color: ThemeManager.textPrimaryColor
                                    }

                                    MouseArea {
                                        id: nextMonthMouse
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: CalorieTrackerModel.shiftMonth(1)
                                    }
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

    // ===================== SETTINGS POPUP (Clean, Tabbed & Scrollable) =====================
    Popup {
        id: settingsPopup
        parent: Overlay.overlay
        x: Math.round((window.width - width) / 2)
        y: Math.round((window.height - height) / 2)
        width: Math.min(window.width - 20, 460)
        height: Math.min(window.height - 28, 560)
        padding: 0
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        Overlay.modal: Rectangle {
            color: "#80000000"
        }

        background: Rectangle {
            radius: 18
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderStrongColor
            border.width: 1
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Fixed Header
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 54

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 12
                    spacing: 10

                    AppIcon {
                        width: 18
                        height: 18
                        name: "settings"
                        color: ThemeManager.accentColor
                    }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Settings")
                        font.pixelSize: 16
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                    }

                    Rectangle {
                        width: 34
                        height: 34
                        radius: 9
                        color: closeSetMouse.pressed ? ThemeManager.surfaceMutedColor : "transparent"

                        AppIcon {
                            anchors.centerIn: parent
                            width: 17
                            height: 17
                            name: "close"
                            color: ThemeManager.textSecondaryColor
                        }

                        MouseArea {
                            id: closeSetMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: settingsPopup.close()
                        }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: ThemeManager.borderColor
                }
            }

            // Tab Strip (Appearance | Goals | Demo | About)
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 44

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 2

                    Repeater {
                        model: [
                            { label: qsTr("Appearance"), idx: 0 },
                            { label: qsTr("Goals"), idx: 1 },
                            { label: qsTr("Demo"), idx: 2 },
                            { label: qsTr("About"), idx: 3 }
                        ]
                        delegate: Item {
                            required property var modelData
                            readonly property bool active: window.settingsTabIndex === modelData.idx
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Label {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 12
                                font.weight: active ? Font.Bold : Font.Medium
                                color: active ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }

                            Rectangle {
                                visible: active
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                height: 2.5
                                radius: 1.5
                                color: ThemeManager.accentColor
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    window.settingsTabIndex = modelData.idx
                                    window.settingsStatusText = ""
                                    settingsFlick.contentY = 0
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: ThemeManager.borderColor
                }
            }

            // Scrollable Body
            Flickable {
                id: settingsFlick
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: settingsBody.implicitHeight + 32
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: settingsBody
                    width: settingsFlick.width - 32
                    x: 16
                    y: 16
                    spacing: 16

                    // --- Tab 0: Appearance ---
                    ColumnLayout {
                        visible: window.settingsTabIndex === 0
                        Layout.fillWidth: true
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label {
                                text: qsTr("Theme Mode")
                                font.pixelSize: 14
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Switch light or dark mode independently from your accent color.")
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                                wrapMode: Text.WordWrap
                            }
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
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: ThemeManager.themeMode === modelData.id
                                    Layout.fillWidth: true
                                    implicitHeight: 40
                                    radius: 10
                                    color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: selected ? 1.5 : 1

                                    Label {
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        font.pixelSize: 12
                                        font.weight: selected ? Font.Bold : Font.Medium
                                        color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: ThemeManager.themeMode = modelData.id
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 1
                            color: ThemeManager.borderColor
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label {
                                text: qsTr("Accent Color")
                                font.pixelSize: 14
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Tints surfaces, borders, and progress rings.")
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                                wrapMode: Text.WordWrap
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 8
                            rowSpacing: 8

                            Repeater {
                                model: [
                                    { id: "system", label: qsTr("System Accent"), swatch: "#64748B", span: 2 },
                                    { id: "cobalt", label: qsTr("Cobalt"), swatch: "#2563EB", span: 1 },
                                    { id: "teal", label: qsTr("Deep Teal"), swatch: "#0F766E", span: 1 },
                                    { id: "sage", label: qsTr("Pine Sage"), swatch: "#147A39", span: 1 },
                                    { id: "indigo", label: qsTr("Slate Indigo"), swatch: "#4F46E5", span: 1 }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: ThemeManager.accentId === modelData.id
                                    Layout.fillWidth: true
                                    Layout.columnSpan: modelData.span
                                    implicitHeight: 42
                                    radius: 10
                                    color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: selected ? 1.5 : 1

                                    Row {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left
                                        anchors.leftMargin: 12
                                        spacing: 8

                                        Rectangle {
                                            width: 14
                                            height: 14
                                            radius: 7
                                            color: modelData.swatch
                                            anchors.verticalCenter: parent.verticalCenter
                                            border.color: "#33000000"
                                            border.width: 1
                                        }

                                        Label {
                                            text: modelData.label
                                            font.pixelSize: 12
                                            font.weight: selected ? Font.Bold : Font.Medium
                                            color: selected ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: ThemeManager.accentId = modelData.id
                                    }
                                }
                            }
                        }
                    }

                    // --- Tab 1: Daily Goals ---
                    ColumnLayout {
                        visible: window.settingsTabIndex === 1
                        Layout.fillWidth: true
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label {
                                text: qsTr("Daily Targets")
                                font.pixelSize: 14
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("These values set the maximum scale for the calorie and protein rings on Home and History.")
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                                wrapMode: Text.WordWrap
                            }
                        }

                        Rectangle {
                            visible: window.settingsStatusText.length > 0
                            Layout.fillWidth: true
                            radius: 9
                            color: window.settingsStatusError ? "#22DC2626" : ThemeManager.accentTonalColor
                            border.color: window.settingsStatusError ? ThemeManager.dangerColor : ThemeManager.accentBorderColor
                            border.width: 1
                            implicitHeight: statusLbl.implicitHeight + 16

                            Label {
                                id: statusLbl
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.margins: 10
                                text: window.settingsStatusText
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: window.settingsStatusError ? ThemeManager.dangerColor : ThemeManager.accentColor
                                wrapMode: Text.WordWrap
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 4
                                Label {
                                    text: qsTr("Calories (kcal)")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: ThemeManager.textSecondaryColor
                                }
                                TextField {
                                    id: calorieGoalField
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    inputMethodHints: Qt.ImhDigitsOnly
                                    placeholderText: "2200"
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 4
                                Label {
                                    text: qsTr("Protein (g)")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: ThemeManager.textSecondaryColor
                                }
                                TextField {
                                    id: proteinGoalField
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    inputMethodHints: Qt.ImhDigitsOnly
                                    placeholderText: "120"
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 42
                            radius: 10
                            color: saveGoalsMouse.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor

                            Label {
                                anchors.centerIn: parent
                                text: qsTr("Save Daily Goals")
                                font.pixelSize: 13
                                font.bold: true
                                color: ThemeManager.onAccentColor
                            }

                            MouseArea {
                                id: saveGoalsMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var c = parseInt(calorieGoalField.text)
                                    var p = parseInt(proteinGoalField.text)
                                    if (isNaN(c) || c < 800 || c > 8000) {
                                        window.settingsStatusError = true
                                        window.settingsStatusText = qsTr("Calories must be between 800 and 8,000 kcal.")
                                        return
                                    }
                                    if (isNaN(p) || p < 20 || p > 400) {
                                        window.settingsStatusError = true
                                        window.settingsStatusText = qsTr("Protein must be between 20g and 400g.")
                                        return
                                    }
                                    CalorieTrackerModel.setGoals(c, p)
                                    window.settingsStatusError = false
                                    window.settingsStatusText = qsTr("Daily goals saved (%1 kcal · %2g protein).").arg(c).arg(p)
                                }
                            }
                        }
                    }

                    // --- Tab 2: Demo Data ---
                    ColumnLayout {
                        visible: window.settingsTabIndex === 2
                        Layout.fillWidth: true
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label {
                                text: qsTr("Demo Mode & Sample Data")
                                font.pixelSize: 14
                                font.bold: true
                                color: ThemeManager.textPrimaryColor
                            }
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Sample South Indian, KFC, Coca-Cola, and Pepsi meals appear on first launch. Adding your first real meal clears all demo entries automatically.")
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                                wrapMode: Text.WordWrap
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            radius: 12
                            color: ThemeManager.surfaceSubtleColor
                            border.color: ThemeManager.borderColor
                            border.width: 1
                            implicitHeight: demoCardCol.implicitHeight + 24

                            ColumnLayout {
                                id: demoCardCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                spacing: 10

                                Label {
                                    Layout.fillWidth: true
                                    text: CalorieTrackerModel.demoMode
                                          ? qsTr("Demo data is currently enabled")
                                          : qsTr("Demo data is disabled")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: CalorieTrackerModel.demoMode
                                          ? qsTr("Disable demo mode to remove all sample meals and start fresh.")
                                          : qsTr("Enable sample month data anytime to preview filled calorie and protein rings.")
                                    font.pixelSize: 11
                                    color: ThemeManager.textSecondaryColor
                                    wrapMode: Text.WordWrap
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: 40
                                    radius: 10
                                    color: CalorieTrackerModel.demoMode ? ThemeManager.dangerColor : ThemeManager.accentTonalColor
                                    border.color: CalorieTrackerModel.demoMode ? ThemeManager.dangerColor : ThemeManager.accentBorderColor
                                    border.width: 1

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 6

                                        AppIcon {
                                            width: 15
                                            height: 15
                                            name: CalorieTrackerModel.demoMode ? "demo-off" : "demo"
                                            color: CalorieTrackerModel.demoMode ? "#FFFFFF" : ThemeManager.accentColor
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Label {
                                            text: CalorieTrackerModel.demoMode ? qsTr("Disable Demo Data") : qsTr("Enable Demo Data")
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: CalorieTrackerModel.demoMode ? "#FFFFFF" : ThemeManager.accentColor
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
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

                    // --- Tab 3: About ---
                    ColumnLayout {
                        visible: window.settingsTabIndex === 3
                        Layout.fillWidth: true
                        spacing: 12

                        Label {
                            text: qsTr("CalorieLink")
                            font.pixelSize: 15
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                        }

                        Label {
                            Layout.fillWidth: true
                            text: qsTr("Personal calorie and protein tracker with South Indian dishes, KFC fast food, Coca-Cola, Pepsi, and a full-month ring history calendar.")
                            font.pixelSize: 12
                            color: ThemeManager.textSecondaryColor
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            radius: 12
                            color: ThemeManager.surfaceSubtleColor
                            border.color: ThemeManager.borderColor
                            border.width: 1
                            implicitHeight: privacyCol.implicitHeight + 24

                            ColumnLayout {
                                id: privacyCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                spacing: 4

                                Label {
                                    text: qsTr("Local-Only Privacy")
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: qsTr("All meal logs, goals, and theme preferences are stored locally on your device.")
                                    font.pixelSize: 11
                                    color: ThemeManager.textSecondaryColor
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }
            }

            // Fixed Footer
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 54

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: ThemeManager.borderColor
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: 84
                    height: 36
                    radius: 9
                    color: doneBtnMouse.pressed ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                    border.color: ThemeManager.borderColor
                    border.width: 1

                    Label {
                        anchors.centerIn: parent
                        text: qsTr("Done")
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

                    MouseArea {
                        id: doneBtnMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsPopup.close()
                    }
                }
            }
        }
    }
}
