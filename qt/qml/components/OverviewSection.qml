import QtQuick
import QtQuick.Layouts
import CalorieLink

Rectangle {
    id: root

    property bool compact: false
    signal openGoalsRequested()
    signal openAddFoodRequested()

    function formatInt(val) {
        return Math.round(val).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    readonly property int calTotal: CalorieTrackerModel.selectedDayCalories
    readonly property int calGoal: Math.max(1, CalorieTrackerModel.calorieGoal)
    readonly property real proTotal: CalorieTrackerModel.selectedDayProtein
    readonly property int proGoal: Math.max(1, CalorieTrackerModel.proteinGoal)
    readonly property real carbsTotal: CalorieTrackerModel.selectedDayCarbs
    readonly property int carbsGoal: Math.max(1, CalorieTrackerModel.carbsGoal)
    readonly property real fatTotal: CalorieTrackerModel.selectedDayFat
    readonly property int fatGoal: Math.max(1, CalorieTrackerModel.fatGoal)

    readonly property int calPercent: Math.round((calTotal / calGoal) * 100)
    readonly property int proPercent: Math.round((proTotal / proGoal) * 100)
    readonly property bool isOverCalories: calTotal > calGoal
    readonly property bool isProteinMet: proTotal >= proGoal
    readonly property int calRemaining: calGoal - calTotal
    readonly property real proRemaining: Math.round((proGoal - proTotal) * 10) / 10

    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderColor
    border.width: 1
    radius: 16
    implicitHeight: mainCol.implicitHeight + (compact ? 32 : 44)

    ColumnLayout {
        id: mainCol
        anchors.fill: parent
        anchors.margins: root.compact ? 16 : 22
        spacing: root.compact ? 18 : 22

        // Hero Dual Ring + Progress Bars
        GridLayout {
            Layout.fillWidth: true
            columns: root.compact ? 1 : 2
            columnSpacing: 28
            rowSpacing: 18

            // Left: Hero Dual Ring & Legend
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                Layout.fillWidth: root.compact
                spacing: 12

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: root.compact ? 184 : 204
                    implicitHeight: root.compact ? 184 : 204

                    DualRingCanvas {
                        anchors.fill: parent
                        calorieRatio: Math.min(1.0, root.calTotal / root.calGoal)
                        proteinRatio: Math.min(1.0, root.proTotal / root.proGoal)
                        calorieColor: root.isOverCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                        proteinColor: ThemeManager.proteinColor
                        calorieTrackColor: ThemeManager.calorieTrackColor
                        proteinTrackColor: ThemeManager.proteinTrackColor
                        outerStrokeWidth: 11
                        innerStrokeWidth: 9
                        ringGap: 6
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 2

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.formatInt(root.calTotal)
                            font.pixelSize: root.compact ? 24 : 28
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "/ " + root.formatInt(root.calGoal) + " kcal"
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            color: ThemeManager.textMutedColor
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 44
                            height: 1
                            color: ThemeManager.borderColor
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Math.round(root.proTotal) + "g / " + root.proGoal + "g P"
                            font.pixelSize: 12
                            font.bold: true
                            color: ThemeManager.proteinColor
                        }
                    }
                }

                // Ring legend
                Flow {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.maximumWidth: mainCol.width
                    spacing: 14

                    Row {
                        spacing: 6
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 12
                            height: 4
                            radius: 2
                            color: root.isOverCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                        }
                        Text {
                            text: "Outer: Calories (" + root.calPercent + "%)"
                            font.pixelSize: 11
                            color: ThemeManager.textSecondaryColor
                        }
                    }

                    Row {
                        spacing: 6
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 12
                            height: 4
                            radius: 2
                            color: ThemeManager.proteinColor
                        }
                        Text {
                            text: "Inner: Protein (" + root.proPercent + "%)"
                            font.pixelSize: 11
                            color: ThemeManager.textSecondaryColor
                        }
                    }
                }
            }

            // Right: Daily Progress & Macro Bars
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 16

                // Header + Edit Goals button
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 3

                        Text {
                            text: "Daily Progress"
                            font.pixelSize: 16
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                        }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                            text: (root.isOverCalories
                                   ? root.formatInt(Math.abs(root.calRemaining)) + " kcal over your daily target"
                                   : root.formatInt(root.calRemaining) + " kcal remaining today")
                                  + " · " +
                                  (root.isProteinMet
                                   ? "Protein target met"
                                   : Math.ceil(root.proRemaining) + "g protein left")
                        }
                    }

                    Rectangle {
                        implicitHeight: 34
                        implicitWidth: editGoalsRow.implicitWidth + 20
                        radius: 9
                        color: editGoalsArea.containsMouse ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1

                        RowLayout {
                            id: editGoalsRow
                            anchors.centerIn: parent
                            spacing: 6

                            AppIcon {
                                name: "sliders"
                                implicitWidth: 14
                                implicitHeight: 14
                                color: ThemeManager.textSecondaryColor
                            }
                            Text {
                                text: "Edit Goals"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: ThemeManager.textSecondaryColor
                            }
                        }

                        MouseArea {
                            id: editGoalsArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.openGoalsRequested()
                        }
                    }
                }

                // Calories linear bar
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Calories"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: ThemeManager.textPrimaryColor
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: root.formatInt(root.calTotal) + " / " + root.formatInt(root.calGoal) + " kcal"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: ThemeManager.textSecondaryColor
                        }
                        Text {
                            text: root.isOverCalories ? ("Over (" + root.calPercent + "%)") : (root.calPercent + "%")
                            font.pixelSize: 12
                            font.bold: true
                            color: root.isOverCalories ? ThemeManager.dangerColor : ThemeManager.accentColor
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 9
                        radius: 4.5
                        color: ThemeManager.calorieTrackColor
                        clip: true

                        Rectangle {
                            height: parent.height
                            radius: 4.5
                            width: Math.max(0, Math.min(parent.width, parent.width * (root.calTotal / root.calGoal)))
                            color: root.isOverCalories ? ThemeManager.dangerColor : ThemeManager.accentColor

                            Behavior on width {
                                NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }

                // Protein linear bar
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Protein"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: ThemeManager.textPrimaryColor
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: root.proTotal.toFixed(1) + "g / " + root.proGoal + "g"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: ThemeManager.textSecondaryColor
                        }
                        Text {
                            text: root.isProteinMet ? ("Met (" + root.proPercent + "%)") : (root.proPercent + "%")
                            font.pixelSize: 12
                            font.bold: true
                            color: ThemeManager.proteinColor
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 9
                        radius: 4.5
                        color: ThemeManager.proteinTrackColor
                        clip: true

                        Rectangle {
                            height: parent.height
                            radius: 4.5
                            width: Math.max(0, Math.min(parent.width, parent.width * (root.proTotal / root.proGoal)))
                            color: ThemeManager.proteinColor

                            Behavior on width {
                                NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }

                // Hairline separator + Secondary Macros (Carbs & Fat)
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: ThemeManager.borderColor
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 16

                    // Carbohydrates
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: root.compact ? "Carb" : "Carbohydrates"
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: Math.round(root.carbsTotal) + "g / " + root.carbsGoal + "g"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: ThemeManager.textSecondaryColor
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: ThemeManager.surfaceMutedColor
                            clip: true

                            Rectangle {
                                height: parent.height
                                radius: 3
                                width: Math.max(0, Math.min(parent.width, parent.width * (root.carbsTotal / root.carbsGoal)))
                                color: ThemeManager.carbsBarColor

                                Behavior on width {
                                    NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                    }

                    // Fat
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Fat"
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: Math.round(root.fatTotal) + "g / " + root.fatGoal + "g"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: ThemeManager.textSecondaryColor
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: ThemeManager.surfaceMutedColor
                            clip: true

                            Rectangle {
                                height: parent.height
                                radius: 3
                                width: Math.max(0, Math.min(parent.width, parent.width * (root.fatTotal / root.fatGoal)))
                                color: ThemeManager.fatBarColor

                                Behavior on width {
                                    NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Breakdown by Meal strip
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Breakdown by Meal"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: ThemeManager.textSecondaryColor
                    Layout.fillWidth: true
                }

                Item {
                    implicitWidth: addMealLink.implicitWidth
                    implicitHeight: 28

                    RowLayout {
                        id: addMealLink
                        anchors.centerIn: parent
                        spacing: 4

                        AppIcon {
                            name: "plus"
                            implicitWidth: 13
                            implicitHeight: 13
                            color: ThemeManager.accentColor
                        }
                        Text {
                            text: "Add food to a meal"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: ThemeManager.accentColor
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.openAddFoodRequested()
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: root.compact ? 2 : 4
                columnSpacing: 10
                rowSpacing: 10

                Repeater {
                    model: CalorieTrackerModel.selectedDayMealBreakdown

                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 62
                        radius: 11
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 4

                            Text {
                                text: modelData.label
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: ThemeManager.textMutedColor
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    text: root.formatInt(modelData.calories) + " kcal"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: Math.round(modelData.protein) + "g P"
                                    font.pixelSize: 11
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
