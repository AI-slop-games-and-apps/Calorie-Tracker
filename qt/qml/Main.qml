import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import CalorieLink

ApplicationWindow {
    id: window
    visible: true
    width: 1080
    height: 780
    minimumWidth: 320
    minimumHeight: 540
    title: "CalorieLink — Calorie & Protein Tracker"
    color: ThemeManager.canvasColor

    property string currentNav: "home" // "home" | "history"
    property string homeTab: "overview" // "overview" | "add"
    readonly property bool isCompact: width < 768

    // ===== TOP HEADER =====
    header: Rectangle {
        height: window.isCompact ? 56 : 60
        color: ThemeManager.surfaceColor

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: ThemeManager.borderColor
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: window.isCompact ? 10 : 24
            anchors.rightMargin: window.isCompact ? 10 : 24
            spacing: window.isCompact ? 6 : 14

            // Brand
            RowLayout {
                spacing: window.isCompact ? 6 : 10
                Layout.fillWidth: window.isCompact && window.currentNav !== "home"
                Layout.minimumWidth: 0

                Rectangle {
                    implicitWidth: window.isCompact ? 32 : 36
                    implicitHeight: window.isCompact ? 32 : 36
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: implicitHeight
                    radius: 9
                    color: ThemeManager.accentTonalColor
                    border.color: ThemeManager.accentBorderColor
                    border.width: 1

                    DualRingCanvas {
                        anchors.centerIn: parent
                        width: window.isCompact ? 22 : 24
                        height: width
                        animateChanges: false
                        calorieRatio: 0.78
                        proteinRatio: 0.66
                        calorieColor: ThemeManager.accentColor
                        proteinColor: ThemeManager.proteinColor
                        calorieTrackColor: ThemeManager.calorieTrackColor
                        proteinTrackColor: ThemeManager.proteinTrackColor
                        outerStrokeWidth: 3.0
                        innerStrokeWidth: 2.5
                        ringGap: 1.8
                    }
                }

                ColumnLayout {
                    visible: !window.isCompact
                             || window.currentNav !== "home"
                             || (!CalorieTrackerModel.showHeaderDemoButton && window.width >= 380)
                             || (window.width >= 460)
                    Layout.fillWidth: window.isCompact && window.currentNav !== "home"
                    Layout.minimumWidth: 0
                    spacing: 0

                    Text {
                        text: "CalorieLink"
                        font.pixelSize: window.isCompact ? 14 : 16
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: window.isCompact && window.currentNav !== "home"
                    }
                    Text {
                        visible: !window.isCompact
                        text: "Calories & Protein"
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                }
            }

            // Compact Top-Bar Date Stepper (< day >) on small screens (Home view)
            Item {
                visible: window.isCompact && window.currentNav === "home"
                Layout.fillWidth: true
            }

            Rectangle {
                id: compactDateBox
                visible: window.isCompact && window.currentNav === "home"
                implicitHeight: 36
                implicitWidth: compactDateRow.implicitWidth + 8
                Layout.preferredHeight: 36
                Layout.preferredWidth: compactDateRow.implicitWidth + 8
                Layout.minimumWidth: 96
                radius: 10
                color: ThemeManager.surfaceSubtleColor
                border.color: ThemeManager.borderColor
                border.width: 1

                RowLayout {
                    id: compactDateRow
                    anchors.centerIn: parent
                    spacing: 2

                    Rectangle {
                        implicitWidth: 28
                        implicitHeight: 28
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        radius: 7
                        color: prevCompactDay.pressed ? ThemeManager.surfaceMutedColor : "transparent"
                        AppIcon {
                            anchors.centerIn: parent
                            name: "chevron-left"
                            width: 16
                            height: 16
                            color: ThemeManager.textPrimaryColor
                        }
                        MouseArea {
                            id: prevCompactDay
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: CalorieTrackerModel.shiftDay(-1)
                        }
                    }

                    Rectangle {
                        implicitWidth: Math.max(30, compactDayNum.implicitWidth + 10)
                        implicitHeight: 28
                        Layout.preferredWidth: implicitWidth
                        Layout.preferredHeight: 28
                        radius: 7
                        color: CalorieTrackerModel.isTodaySelected ? "transparent" : ThemeManager.accentTonalColor

                        Text {
                            id: compactDayNum
                            anchors.centerIn: parent
                            text: String(CalorieTrackerModel.selectedDayNumber)
                            font.pixelSize: 14
                            font.bold: true
                            color: CalorieTrackerModel.isTodaySelected ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!CalorieTrackerModel.isTodaySelected) {
                                    CalorieTrackerModel.jumpToToday();
                                }
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 28
                        implicitHeight: 28
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        radius: 7
                        color: nextCompactDay.pressed ? ThemeManager.surfaceMutedColor : "transparent"
                        AppIcon {
                            anchors.centerIn: parent
                            name: "chevron-right"
                            width: 16
                            height: 16
                            color: ThemeManager.textPrimaryColor
                        }
                        MouseArea {
                            id: nextCompactDay
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: CalorieTrackerModel.shiftDay(1)
                        }
                    }
                }
            }

            Item {
                visible: window.isCompact && window.currentNav === "home"
                Layout.fillWidth: true
            }

            // Desktop Navigation Tabs (Home | History)
            Item {
                visible: !window.isCompact
                Layout.fillWidth: true
            }

            Rectangle {
                visible: !window.isCompact
                implicitHeight: 38
                implicitWidth: deskNavRow.implicitWidth + 6
                radius: 11
                color: ThemeManager.surfaceMutedColor
                border.color: ThemeManager.borderColor
                border.width: 1

                RowLayout {
                    id: deskNavRow
                    anchors.centerIn: parent
                    spacing: 3

                    Repeater {
                        model: [
                            { id: "home", label: "Home", icon: "home" },
                            { id: "history", label: "History", icon: "history" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: window.currentNav === modelData.id
                            implicitHeight: 32
                            implicitWidth: navItemRow.implicitWidth + 24
                            radius: 8
                            color: selected ? ThemeManager.surfaceColor : "transparent"
                            border.color: selected ? ThemeManager.borderColor : "transparent"
                            border.width: selected ? 1 : 0

                            RowLayout {
                                id: navItemRow
                                anchors.centerIn: parent
                                spacing: 6

                                AppIcon {
                                    name: modelData.icon
                                    implicitWidth: 15
                                    implicitHeight: 15
                                    color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                }
                                Text {
                                    text: modelData.label
                                    font.pixelSize: 12
                                    font.weight: selected ? Font.Bold : Font.Medium
                                    color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: window.currentNav = modelData.id
                            }
                        }
                    }
                }
            }

            Item {
                visible: !window.isCompact
                Layout.fillWidth: true
            }

            // Right Header Actions: First-time Disable Demo (next to night mode) + Night Mode + Settings
            RowLayout {
                spacing: window.isCompact ? 5 : 8

                Rectangle {
                    visible: CalorieTrackerModel.showHeaderDemoButton
                    implicitHeight: window.isCompact ? 34 : 36
                    implicitWidth: demoHeaderRow.implicitWidth + (window.isCompact ? 12 : 20)
                    radius: 10
                    color: demoHdrArea.containsMouse ? ThemeManager.dangerTonalColor : ThemeManager.surfaceSubtleColor
                    border.color: demoHdrArea.containsMouse ? ThemeManager.dangerColor : ThemeManager.borderStrongColor
                    border.width: 1

                    RowLayout {
                        id: demoHeaderRow
                        anchors.centerIn: parent
                        spacing: 5

                        AppIcon {
                            name: "demo-off"
                            implicitWidth: 14
                            implicitHeight: 14
                            color: demoHdrArea.containsMouse ? ThemeManager.dangerColor : ThemeManager.textSecondaryColor
                        }
                        Text {
                            visible: !window.isCompact || window.width >= 440
                            text: window.isCompact ? "No Demo" : "Disable Demo"
                            font.pixelSize: 11
                            font.bold: true
                            color: demoHdrArea.containsMouse ? ThemeManager.dangerColor : ThemeManager.textSecondaryColor
                        }
                    }

                    MouseArea {
                        id: demoHdrArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: CalorieTrackerModel.disableDemo()
                    }
                }

                // Night Mode Toggle Icon
                Rectangle {
                    implicitWidth: window.isCompact ? 34 : 38
                    implicitHeight: window.isCompact ? 34 : 38
                    radius: 10
                    color: darkModeArea.containsMouse ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                    border.color: ThemeManager.borderColor
                    border.width: 1

                    AppIcon {
                        anchors.centerIn: parent
                        name: ThemeManager.effectiveDarkMode ? "sun" : "moon"
                        implicitWidth: 16
                        implicitHeight: 16
                        color: ThemeManager.textPrimaryColor
                    }

                    MouseArea {
                        id: darkModeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ThemeManager.toggleDarkMode()
                    }
                }

                // Settings Icon
                Rectangle {
                    implicitWidth: window.isCompact ? 34 : 38
                    implicitHeight: window.isCompact ? 34 : 38
                    radius: 10
                    color: settingsBtnArea.containsMouse ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                    border.color: ThemeManager.borderColor
                    border.width: 1

                    AppIcon {
                        anchors.centerIn: parent
                        name: "settings"
                        implicitWidth: 16
                        implicitHeight: 16
                        color: ThemeManager.textPrimaryColor
                    }

                    MouseArea {
                        id: settingsBtnArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsModal.openWithTab("appearance")
                    }
                }
            }
        }
    }

    // ===== MOBILE BOTTOM NAVIGATION BAR =====
    footer: Rectangle {
        visible: window.isCompact
        height: visible ? 60 : 0
        color: ThemeManager.surfaceColor

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: ThemeManager.borderColor
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 8

            Repeater {
                model: [
                    { id: "home", label: "Home", icon: "home" },
                    { id: "history", label: "History", icon: "history" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool selected: window.currentNav === modelData.id
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 11
                    color: selected ? ThemeManager.accentTonalColor : "transparent"

                    Column {
                        anchors.centerIn: parent
                        spacing: 3

                        AppIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: modelData.icon
                            implicitWidth: 18
                            implicitHeight: 18
                            color: selected ? ThemeManager.accentColor : ThemeManager.textMutedColor
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            font.pixelSize: 10
                            font.bold: selected
                            color: selected ? ThemeManager.accentColor : ThemeManager.textMutedColor
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: window.currentNav = modelData.id
                    }
                }
            }
        }
    }

    // ===== MAIN SCROLLABLE CONTENT =====
    Flickable {
        id: mainScroll
        anchors.fill: parent
        contentWidth: width
        contentHeight: pageWrapper.implicitHeight + 36
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        Item {
            id: pageWrapper
            width: Math.min(parent.width, 1020)
            anchors.horizontalCenter: parent.horizontalCenter
            implicitHeight: contentCol.implicitHeight + (window.isCompact ? 24 : 36)

            ColumnLayout {
                id: contentCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: window.isCompact ? 12 : 24
                anchors.rightMargin: window.isCompact ? 12 : 24
                anchors.topMargin: window.isCompact ? 14 : 22
                spacing: 16

                // ===== HOME VIEW =====
                ColumnLayout {
                    visible: window.currentNav === "home"
                    Layout.fillWidth: true
                    spacing: 16

                    // Date Stepper (desktop only; compact uses top bar) + Overview/Add Calorie Switcher
                    GridLayout {
                        Layout.fillWidth: true
                        columns: window.isCompact ? 1 : 2
                        columnSpacing: 14
                        rowSpacing: 12

                        // Left: Full Date navigation (desktop only)
                        RowLayout {
                            visible: !window.isCompact
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                implicitHeight: 38
                                implicitWidth: dateNavRow.implicitWidth + 8
                                radius: 11
                                color: ThemeManager.surfaceColor
                                border.color: ThemeManager.borderColor
                                border.width: 1

                                RowLayout {
                                    id: dateNavRow
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Rectangle {
                                        implicitWidth: 32
                                        implicitHeight: 30
                                        radius: 8
                                        color: prevDayArea.containsMouse ? ThemeManager.surfaceMutedColor : "transparent"
                                        AppIcon { anchors.centerIn: parent; name: "chevron-left"; implicitWidth: 16; implicitHeight: 16; color: ThemeManager.textPrimaryColor }
                                        MouseArea { id: prevDayArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: CalorieTrackerModel.shiftDay(-1) }
                                    }

                                    Text {
                                        text: CalorieTrackerModel.selectedDateLabel
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: ThemeManager.textPrimaryColor
                                        horizontalAlignment: Text.AlignHCenter
                                        Layout.minimumWidth: 96
                                    }

                                    Rectangle {
                                        implicitWidth: 32
                                        implicitHeight: 30
                                        radius: 8
                                        color: nextDayArea.containsMouse ? ThemeManager.surfaceMutedColor : "transparent"
                                        AppIcon { anchors.centerIn: parent; name: "chevron-right"; implicitWidth: 16; implicitHeight: 16; color: ThemeManager.textPrimaryColor }
                                        MouseArea { id: nextDayArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: CalorieTrackerModel.shiftDay(1) }
                                    }
                                }
                            }

                            Rectangle {
                                visible: !CalorieTrackerModel.isTodaySelected
                                implicitHeight: 34
                                implicitWidth: backTodayTxt.implicitWidth + 18
                                radius: 9
                                color: ThemeManager.accentTonalColor
                                border.color: ThemeManager.accentBorderColor
                                border.width: 1

                                Text {
                                    id: backTodayTxt
                                    anchors.centerIn: parent
                                    text: "Today"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: ThemeManager.accentColor
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: CalorieTrackerModel.jumpToToday()
                                }
                            }

                            Item { Layout.fillWidth: true }
                        }

                        // Right: Segmented Overview | Add Calorie tabs
                        Rectangle {
                            Layout.fillWidth: window.isCompact
                            Layout.alignment: window.isCompact ? Qt.AlignLeft : Qt.AlignRight
                            implicitHeight: 40
                            implicitWidth: homeTabRow.implicitWidth + 8
                            radius: 11
                            color: ThemeManager.surfaceMutedColor
                            border.color: ThemeManager.borderColor
                            border.width: 1

                            RowLayout {
                                id: homeTabRow
                                anchors.fill: parent
                                anchors.margins: 3
                                spacing: 3

                                Repeater {
                                    model: [
                                        { id: "overview", label: "Overview", icon: "pie" },
                                        { id: "add", label: "Add Calorie", icon: "plus" }
                                    ]

                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool selected: window.homeTab === modelData.id
                                        Layout.fillWidth: window.isCompact
                                        Layout.fillHeight: true
                                        implicitWidth: homeSubRow.implicitWidth + 28
                                        radius: 8
                                        color: selected ? ThemeManager.surfaceColor : "transparent"
                                        border.color: selected ? ThemeManager.borderColor : "transparent"
                                        border.width: selected ? 1 : 0

                                        RowLayout {
                                            id: homeSubRow
                                            anchors.centerIn: parent
                                            spacing: 6

                                            AppIcon {
                                                name: modelData.icon
                                                implicitWidth: 14
                                                implicitHeight: 14
                                                color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                            }
                                            Text {
                                                text: modelData.label
                                                font.pixelSize: 12
                                                font.bold: selected
                                                color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: window.homeTab = modelData.id
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Overview Panel
                    OverviewSection {
                        visible: window.homeTab === "overview"
                        Layout.fillWidth: true
                        compact: window.isCompact
                        onOpenGoalsRequested: settingsModal.openWithTab("goals")
                        onOpenAddFoodRequested: window.homeTab = "add"
                    }

                    // Add Calorie Panel
                    AddCalorieSection {
                        visible: window.homeTab === "add"
                        Layout.fillWidth: true
                        compact: window.isCompact
                    }

                    // Below: List of things eaten on that day
                    DailyLogSection {
                        Layout.fillWidth: true
                        compact: window.isCompact
                        onOpenAddFoodRequested: {
                            window.homeTab = "add";
                            mainScroll.contentY = 0;
                        }
                    }
                }

                // ===== HISTORY VIEW =====
                HistorySection {
                    visible: window.currentNav === "history"
                    Layout.fillWidth: true
                    compact: window.isCompact
                    onOpenDayInHome: function(dateKey) {
                        CalorieTrackerModel.selectedDateKey = dateKey;
                        window.currentNav = "home";
                        window.homeTab = "overview";
                        mainScroll.contentY = 0;
                    }
                }
            }
        }
    }

    // ===== SETTINGS MODAL =====
    SettingsModal {
        id: settingsModal
        compact: window.isCompact
    }
}
