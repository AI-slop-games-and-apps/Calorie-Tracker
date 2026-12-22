import QtQuick
import QtQuick.Layouts
import CalorieLink

ColumnLayout {
    id: root

    property bool compact: false
    property string inspectedDateKey: CalorieTrackerModel.selectedDateKey
    signal openDayInHome(string dateKey)

    function formatInt(val) {
        return Math.round(val).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    readonly property var summary: CalorieTrackerModel.monthSummary
    readonly property var cells: CalorieTrackerModel.monthCalendarCells
    readonly property var inspectedDay: {
        // Re-evaluate automatically when entries or goals change
        var _trigger = CalorieTrackerModel.selectedDayEntries.length + CalorieTrackerModel.calorieGoal + CalorieTrackerModel.proteinGoal + cells.length;
        return CalorieTrackerModel.daySummaryForDate(root.inspectedDateKey);
    }

    Connections {
        target: CalorieTrackerModel
        function onDataChanged() {
            if (!root.inspectedDateKey || root.inspectedDateKey.length === 0) {
                root.inspectedDateKey = CalorieTrackerModel.selectedDateKey;
            }
        }
    }

    spacing: 16

    // 4-Card Month Summary KPI Strip
    GridLayout {
        Layout.fillWidth: true
        columns: root.compact ? 2 : 4
        columnSpacing: 10
        rowSpacing: 10

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 74
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4
                Text { text: "Days Logged"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                Text {
                    text: root.summary.daysLogged + " days"
                    font.pixelSize: 19
                    font.bold: true
                    color: ThemeManager.textPrimaryColor
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 74
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4
                Text { text: "Avg Daily Calories"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                RowLayout {
                    spacing: 4
                    Text {
                        text: root.formatInt(root.summary.avgCalories)
                        font.pixelSize: 19
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                    }
                    Text {
                        text: "kcal"
                        font.pixelSize: 11
                        color: ThemeManager.textMutedColor
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 2
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 74
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4
                Text { text: "Avg Daily Protein"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                RowLayout {
                    spacing: 4
                    Text {
                        text: Math.round(root.summary.avgProtein) + "g"
                        font.pixelSize: 19
                        font.bold: true
                        color: ThemeManager.proteinColor
                    }
                    Text {
                        text: "/ " + CalorieTrackerModel.proteinGoal + "g"
                        font.pixelSize: 11
                        color: ThemeManager.textMutedColor
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 2
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 74
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4
                Text { text: "Protein Target Hit"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                RowLayout {
                    spacing: 4
                    Text {
                        text: root.summary.proteinGoalHitDays + " / " + root.summary.daysLogged
                        font.pixelSize: 19
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                    }
                    Text {
                        text: "days"
                        font.pixelSize: 11
                        color: ThemeManager.textMutedColor
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 2
                    }
                }
            }
        }
    }

    // Calendar + Selected Day Inspector (Side-by-side on desktop, stacked on phone)
    GridLayout {
        Layout.fillWidth: true
        columns: root.compact ? 1 : 12
        columnSpacing: 16
        rowSpacing: 16

        // Monthly Calendar Card
        Rectangle {
            Layout.fillWidth: true
            Layout.columnSpan: root.compact ? 1 : 8
            Layout.alignment: Qt.AlignTop
            radius: 16
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: calCardCol.implicitHeight + (root.compact ? 26 : 36)

            ColumnLayout {
                id: calCardCol
                anchors.fill: parent
                anchors.margins: root.compact ? 13 : 18
                spacing: 12

                // Month Controls + Ring Max Legend
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        implicitWidth: 34
                        implicitHeight: 34
                        radius: 9
                        color: prevM.containsMouse ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        AppIcon { anchors.centerIn: parent; name: "chevron-left"; implicitWidth: 16; implicitHeight: 16; color: ThemeManager.textPrimaryColor }
                        MouseArea { id: prevM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: CalorieTrackerModel.shiftMonth(-1) }
                    }

                    Text {
                        text: CalorieTrackerModel.historyMonthTitle
                        font.pixelSize: root.compact ? 14 : 16
                        font.bold: true
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        implicitWidth: 34
                        implicitHeight: 34
                        radius: 9
                        color: nextM.containsMouse ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        AppIcon { anchors.centerIn: parent; name: "chevron-right"; implicitWidth: 16; implicitHeight: 16; color: ThemeManager.textPrimaryColor }
                        MouseArea { id: nextM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: CalorieTrackerModel.shiftMonth(1) }
                    }

                    Rectangle {
                        visible: !CalorieTrackerModel.isViewingCurrentMonth
                        implicitHeight: 30
                        implicitWidth: todayBtnTxt.implicitWidth + 18
                        radius: 8
                        color: ThemeManager.accentTonalColor
                        border.color: ThemeManager.accentBorderColor
                        border.width: 1
                        Text {
                            id: todayBtnTxt
                            anchors.centerIn: parent
                            text: "Today"
                            font.pixelSize: 11
                            font.bold: true
                            color: ThemeManager.accentColor
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                CalorieTrackerModel.jumpCalendarToToday();
                                root.inspectedDateKey = CalorieTrackerModel.selectedDateKey;
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                // Ring Max Legend
                Flow {
                    Layout.fillWidth: true
                    spacing: 14

                    Row {
                        spacing: 6
                        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 10; height: 4; radius: 2; color: ThemeManager.accentColor }
                        Text { text: "Calorie max " + root.formatInt(CalorieTrackerModel.calorieGoal); font.pixelSize: 11; color: ThemeManager.textMutedColor }
                    }
                    Row {
                        spacing: 6
                        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 10; height: 4; radius: 2; color: ThemeManager.proteinColor }
                        Text { text: "Protein max " + CalorieTrackerModel.proteinGoal + "g"; font.pixelSize: 11; color: ThemeManager.textMutedColor }
                    }
                }

                // Weekday headers
                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    columnSpacing: root.compact ? 2 : 6

                    Repeater {
                        model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                        delegate: Text {
                            required property string modelData
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            font.pixelSize: 10
                            font.bold: true
                            color: ThemeManager.textMutedColor
                        }
                    }
                }

                // Calendar Day Cells (Borderless Circular Graph on top, Date at bottom)
                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    columnSpacing: root.compact ? 2 : 6
                    rowSpacing: root.compact ? 8 : 10

                    Repeater {
                        model: root.cells

                        delegate: Item {
                            required property var modelData
                            readonly property bool isSelected: root.inspectedDateKey === modelData.dateKey
                            Layout.fillWidth: true
                            implicitHeight: root.compact ? 64 : 78
                            opacity: modelData.inCurrentMonth ? 1.0 : 0.36

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 3

                                Item {
                                    id: ringSlot
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    // Circular selection/hover highlight (no rectangle box)
                                    Rectangle {
                                        readonly property real haloSize: Math.min(ringSlot.width, ringSlot.height, root.compact ? 46 : 56)
                                        anchors.centerIn: parent
                                        width: haloSize
                                        height: haloSize
                                        radius: haloSize / 2
                                        color: isSelected
                                               ? ThemeManager.accentTonalColor
                                               : (cellArea.containsMouse ? ThemeManager.surfaceSubtleColor : "transparent")

                                        DualRingCanvas {
                                            anchors.centerIn: parent
                                            width: Math.max(18, parent.width - 4)
                                            height: width
                                            animateChanges: false
                                            calorieRatio: modelData.calorieRatio
                                            proteinRatio: modelData.proteinRatio
                                            calorieColor: modelData.overCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                                            proteinColor: ThemeManager.proteinColor
                                            calorieTrackColor: ThemeManager.calorieTrackColor
                                            proteinTrackColor: ThemeManager.proteinTrackColor
                                            outerStrokeWidth: root.compact ? 3.8 : 4.5
                                            innerStrokeWidth: root.compact ? 3.0 : 3.6
                                            ringGap: root.compact ? 1.8 : 2.4
                                        }
                                    }
                                }

                                // Date number anchored cleanly at bottom with Today / Selected pill
                                Rectangle {
                                    Layout.alignment: Qt.AlignHCenter
                                    implicitWidth: (modelData.isToday || isSelected) ? Math.max(22, dayNumTxt.implicitWidth + 10) : dayNumTxt.implicitWidth + 4
                                    implicitHeight: 17
                                    radius: 8.5
                                    color: modelData.isToday
                                           ? ThemeManager.accentColor
                                           : (isSelected ? ThemeManager.accentTonalColor : "transparent")
                                    border.color: (!modelData.isToday && isSelected) ? ThemeManager.accentColor : "transparent"
                                    border.width: (!modelData.isToday && isSelected) ? 1 : 0

                                    Text {
                                        id: dayNumTxt
                                        anchors.centerIn: parent
                                        text: modelData.dayNumber
                                        font.pixelSize: 10
                                        font.bold: modelData.isToday || isSelected
                                        color: modelData.isToday
                                               ? ThemeManager.onAccentColor
                                               : (isSelected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor)
                                    }
                                }
                            }

                            MouseArea {
                                id: cellArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.inspectedDateKey = modelData.dateKey
                            }
                        }
                    }
                }
            }
        }

        // Selected Day Inspector Card
        Rectangle {
            Layout.fillWidth: true
            Layout.columnSpan: root.compact ? 1 : 4
            Layout.alignment: Qt.AlignTop
            radius: 16
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: inspectorCol.implicitHeight + 36

            ColumnLayout {
                id: inspectorCol
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 2

                        Text {
                            text: root.inspectedDay.dateLabel
                            font.pixelSize: 15
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: root.inspectedDay.entryCount + " " + (root.inspectedDay.entryCount === 1 ? "item logged" : "items logged")
                            font.pixelSize: 11
                            color: ThemeManager.textMutedColor
                        }
                    }

                    Rectangle {
                        implicitHeight: 32
                        implicitWidth: openHomeRow.implicitWidth + 18
                        radius: 8
                        color: ThemeManager.accentTonalColor
                        border.color: ThemeManager.accentBorderColor
                        border.width: 1

                        RowLayout {
                            id: openHomeRow
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                text: "Log / Edit"
                                font.pixelSize: 11
                                font.bold: true
                                color: ThemeManager.accentColor
                            }
                            AppIcon {
                                name: "arrow-up-right"
                                implicitWidth: 13
                                implicitHeight: 13
                                color: ThemeManager.accentColor
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.openDayInHome(root.inspectedDay.dateKey)
                        }
                    }
                }

                // Medium Dual Ring
                Item {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 156
                    implicitHeight: 156

                    DualRingCanvas {
                        anchors.fill: parent
                        calorieRatio: root.inspectedDay.calorieRatio
                        proteinRatio: root.inspectedDay.proteinRatio
                        calorieColor: root.inspectedDay.overCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                        proteinColor: ThemeManager.proteinColor
                        calorieTrackColor: ThemeManager.calorieTrackColor
                        proteinTrackColor: ThemeManager.proteinTrackColor
                        outerStrokeWidth: 9
                        innerStrokeWidth: 7.5
                        ringGap: 5
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 2
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.formatInt(root.inspectedDay.calories)
                            font.pixelSize: 20
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "/ " + root.formatInt(CalorieTrackerModel.calorieGoal) + " kcal"
                            font.pixelSize: 10
                            color: ThemeManager.textMutedColor
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Math.round(root.inspectedDay.protein) + "g / " + CalorieTrackerModel.proteinGoal + "g P"
                            font.pixelSize: 11
                            font.bold: true
                            color: ThemeManager.proteinColor
                        }
                    }
                }

                // 2-col mini stats
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 58
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1

                        Column {
                            anchors.centerIn: parent
                            spacing: 2
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Calories"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.inspectedDay.caloriePercent + "%"
                                font.pixelSize: 14
                                font.bold: true
                                color: root.inspectedDay.overCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.inspectedDay.overCalories
                                      ? ("+" + root.formatInt(Math.abs(root.inspectedDay.caloriesRemaining)) + " over")
                                      : (root.formatInt(root.inspectedDay.caloriesRemaining) + " left")
                                font.pixelSize: 10
                                color: ThemeManager.textMutedColor
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 58
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1

                        Column {
                            anchors.centerIn: parent
                            spacing: 2
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Protein"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.inspectedDay.proteinPercent + "%"
                                font.pixelSize: 14
                                font.bold: true
                                color: ThemeManager.proteinColor
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.inspectedDay.isProteinMet
                                      ? "Target met"
                                      : (Math.ceil(root.inspectedDay.proteinRemaining) + "g left")
                                font.pixelSize: 10
                                color: ThemeManager.textMutedColor
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: ThemeManager.borderColor
                }

                // Items eaten on inspected day
                Text {
                    visible: root.inspectedDay.entries.length === 0
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: "No foods logged on this day."
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                    topPadding: 6
                    bottomPadding: 6
                }

                ColumnLayout {
                    visible: root.inspectedDay.entries.length > 0
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: root.inspectedDay.entries

                        delegate: RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 8

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 1
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: ThemeManager.textPrimaryColor
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: modelData.mealType
                                    font.pixelSize: 10
                                    color: ThemeManager.textMutedColor
                                }
                            }

                            Column {
                                Text {
                                    anchors.right: parent.right
                                    text: root.formatInt(modelData.calories) + " kcal"
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                }
                                Text {
                                    anchors.right: parent.right
                                    text: modelData.protein.toFixed(1) + "g P"
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.proteinColor
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
