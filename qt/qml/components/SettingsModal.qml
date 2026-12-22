import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import CalorieLink

Popup {
    id: root

    property bool compact: false
    property string activeTab: "appearance" // appearance, goals, demo, about
    property string goalsError: ""
    property string goalsMessage: ""

    property string draftSex: "male"
    property string draftActivity: "moderate"
    property string draftFitnessGoal: "maintain"

    function openWithTab(tabName) {
        activeTab = tabName || "appearance";
        goalsError = "";
        goalsMessage = "";
        syncDraftFromModel();
        open();
    }

    function syncDraftFromModel() {
        calInput.text = String(CalorieTrackerModel.calorieGoal);
        proInput.text = String(CalorieTrackerModel.proteinGoal);
        carbsInput.text = String(CalorieTrackerModel.carbsGoal);
        fatInput.text = String(CalorieTrackerModel.fatGoal);
        var p = CalorieTrackerModel.profile;
        ageInput.text = String(p.age);
        heightInput.text = String(p.heightCm);
        weightInput.text = String(p.weightKg);
        draftSex = p.sex || "male";
        draftActivity = p.activityLevel || "moderate";
        draftFitnessGoal = p.fitnessGoal || "maintain";
    }

    function formatInt(val) {
        return Math.round(val).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    anchors.centerIn: Overlay.overlay
    width: Overlay.overlay ? Math.min(Overlay.overlay.width - 24, 560) : 560
    height: Overlay.overlay ? Math.min(Overlay.overlay.height - 40, 620) : 620
    padding: 0

    Overlay.modal: Rectangle {
        color: "#80000000"
    }

    background: Rectangle {
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderStrongColor
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 18
            Layout.rightMargin: 12
            Layout.topMargin: 14
            Layout.bottomMargin: 10
            spacing: 8

            Text {
                text: "Settings"
                font.pixelSize: 16
                font.bold: true
                color: ThemeManager.textPrimaryColor
                Layout.fillWidth: true
            }

            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: 10
                color: closeArea.containsMouse ? ThemeManager.surfaceMutedColor : "transparent"

                AppIcon {
                    anchors.centerIn: parent
                    name: "close"
                    implicitWidth: 16
                    implicitHeight: 16
                    color: ThemeManager.textSecondaryColor
                }
                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.close()
                }
            }
        }

        // Underlined Tab Bar (matches web SettingsDialog)
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 18
            Layout.rightMargin: 18
            spacing: root.compact ? 8 : 16

            Repeater {
                model: [
                    { id: "appearance", label: "Appearance" },
                    { id: "goals", label: "Daily Goals" },
                    { id: "demo", label: "Demo Data" },
                    { id: "about", label: "About" }
                ]

                delegate: Item {
                    required property var modelData
                    readonly property bool selected: root.activeTab === modelData.id
                    implicitHeight: 38
                    implicitWidth: tabLbl.implicitWidth + 8

                    Text {
                        id: tabLbl
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: 12
                        font.bold: selected
                        color: selected ? ThemeManager.accentColor : ThemeManager.textMutedColor
                    }

                    Rectangle {
                        visible: selected
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 2
                        radius: 1
                        color: ThemeManager.accentColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = modelData.id
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor
        }

        // Scrollable Body
        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: bodyCol.implicitHeight + 36
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            ColumnLayout {
                id: bodyCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 18
                spacing: 18

                // ===== APPEARANCE TAB =====
                ColumnLayout {
                    visible: root.activeTab === "appearance"
                    Layout.fillWidth: true
                    spacing: 18

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text { text: "Theme"; font.pixelSize: 14; font.bold: true; color: ThemeManager.textPrimaryColor }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: "Controls light or dark appearance independently from your chosen accent color."
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 3
                            columnSpacing: 8

                            Repeater {
                                model: [
                                    { id: "system", label: "System", icon: "monitor" },
                                    { id: "light", label: "Light", icon: "sun" },
                                    { id: "dark", label: "Dark", icon: "moon" }
                                ]

                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: ThemeManager.themeMode === modelData.id
                                    Layout.fillWidth: true
                                    implicitHeight: 44
                                    radius: 11
                                    color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: selected ? 1.5 : 1

                                    RowLayout {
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
                                            font.bold: selected
                                            color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: ThemeManager.themeMode = modelData.id
                                    }
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Text { text: "Accent Color"; font.pixelSize: 14; font.bold: true; color: ThemeManager.textPrimaryColor }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: "Tints surfaces, hairline borders, and progress rings across light and dark modes."
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                        }

                        // System Accent Option
                        Rectangle {
                            id: sysAccCard
                            readonly property bool selected: ThemeManager.accentId === "system"
                            Layout.fillWidth: true
                            implicitHeight: sysAccRow.implicitHeight + 20
                            radius: 12
                            color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                            border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                            border.width: selected ? 1.5 : 1

                            RowLayout {
                                id: sysAccRow
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 10

                                Rectangle {
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    radius: 11
                                    color: ThemeManager.accentColor
                                    border.color: ThemeManager.borderStrongColor
                                    border.width: 1
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 1
                                    Text { text: "System accent"; font.pixelSize: 12; font.bold: true; color: ThemeManager.textPrimaryColor }
                                    Text {
                                        Layout.fillWidth: true
                                        wrapMode: Text.Wrap
                                        text: "Tracks your OS accent color with automatic 4.5:1 contrast adjustment"
                                        font.pixelSize: 11
                                        color: ThemeManager.textMutedColor
                                    }
                                }

                                AppIcon {
                                    visible: sysAccCard.selected
                                    name: "check"
                                    implicitWidth: 16
                                    implicitHeight: 16
                                    color: ThemeManager.accentColor
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ThemeManager.accentId = "system"
                            }
                        }

                        // 2x2 Palette Grid
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 10
                            rowSpacing: 10

                            Repeater {
                                model: [
                                    { id: "cobalt", label: "Cobalt Blue", light: "#2563EB", dark: "#60A5FA" },
                                    { id: "teal", label: "Deep Teal", light: "#0F766E", dark: "#2DD4BF" },
                                    { id: "sage", label: "Pine Sage", light: "#147A39", dark: "#4ADE80" },
                                    { id: "indigo", label: "Slate Indigo", light: "#4F46E5", dark: "#818CF8" }
                                ]

                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: ThemeManager.accentId === modelData.id
                                    Layout.fillWidth: true
                                    implicitHeight: 48
                                    radius: 12
                                    color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: selected ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: selected ? 1.5 : 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Rectangle {
                                            implicitWidth: 18
                                            implicitHeight: 18
                                            radius: 9
                                            color: ThemeManager.effectiveDarkMode ? modelData.dark : modelData.light
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.label
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: ThemeManager.textPrimaryColor
                                            elide: Text.ElideRight
                                        }
                                        AppIcon {
                                            visible: selected
                                            name: "check"
                                            implicitWidth: 15
                                            implicitHeight: 15
                                            color: ThemeManager.accentColor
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
                }

                // ===== DAILY GOALS TAB =====
                ColumnLayout {
                    visible: root.activeTab === "goals"
                    Layout.fillWidth: true
                    spacing: 14

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text { text: "Required Daily Calorie & Protein Goals"; font.pixelSize: 14; font.bold: true; color: ThemeManager.textPrimaryColor }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: "These max values scale the circular progress rings on Home and the monthly History calendar."
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                        }
                    }

                    Rectangle {
                        visible: root.goalsError.length > 0
                        Layout.fillWidth: true
                        implicitHeight: gErrTxt.implicitHeight + 16
                        radius: 9
                        color: ThemeManager.dangerTonalColor
                        border.color: ThemeManager.dangerColor
                        border.width: 1
                        Text { id: gErrTxt; anchors.fill: parent; anchors.margins: 8; text: root.goalsError; font.pixelSize: 12; color: ThemeManager.dangerColor; wrapMode: Text.Wrap }
                    }

                    Rectangle {
                        visible: root.goalsMessage.length > 0
                        Layout.fillWidth: true
                        implicitHeight: gMsgTxt.implicitHeight + 16
                        radius: 9
                        color: ThemeManager.accentTonalColor
                        border.color: ThemeManager.accentBorderColor
                        border.width: 1
                        Text { id: gMsgTxt; anchors.fill: parent; anchors.margins: 8; text: root.goalsMessage; font.pixelSize: 12; color: ThemeManager.accentColor; wrapMode: Text.Wrap }
                    }

                    // 2x2 Direct Goal Inputs
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 4
                            Text { text: "Daily Calories (kcal)"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 40; radius: 10
                                color: ThemeManager.surfaceSubtleColor
                                border.color: calInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: calInput.activeFocus ? 1.5 : 1
                                TextInput {
                                    id: calInput; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                    inputMethodHints: Qt.ImhDigitsOnly; clip: true
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 4
                            Text { text: "Daily Protein (g)"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 40; radius: 10
                                color: ThemeManager.surfaceSubtleColor
                                border.color: proInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: proInput.activeFocus ? 1.5 : 1
                                TextInput {
                                    id: proInput; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                    inputMethodHints: Qt.ImhDigitsOnly; clip: true
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 4
                            Text { text: "Daily Carbs (g)"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 40; radius: 10
                                color: ThemeManager.surfaceSubtleColor
                                border.color: carbsInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: carbsInput.activeFocus ? 1.5 : 1
                                TextInput {
                                    id: carbsInput; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                    inputMethodHints: Qt.ImhDigitsOnly; clip: true
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 4
                            Text { text: "Daily Fat (g)"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 40; radius: 10
                                color: ThemeManager.surfaceSubtleColor
                                border.color: fatInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: fatInput.activeFocus ? 1.5 : 1
                                TextInput {
                                    id: fatInput; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                    inputMethodHints: Qt.ImhDigitsOnly; clip: true
                                }
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; height: 1; color: ThemeManager.borderColor }

                    // Personal Target Calculator
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Personal Target Calculator"
                            font.pixelSize: 12
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            implicitHeight: 34
                            implicitWidth: calcTxt.implicitWidth + 20
                            radius: 8
                            color: ThemeManager.accentTonalColor
                            border.color: ThemeManager.accentBorderColor
                            border.width: 1

                            Text {
                                id: calcTxt
                                anchors.centerIn: parent
                                text: "Calculate Recommended"
                                font.pixelSize: 11
                                font.bold: true
                                color: ThemeManager.accentColor
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var a = parseInt(ageInput.text, 10) || 28;
                                    var h = parseInt(heightInput.text, 10) || 174;
                                    var w = parseInt(weightInput.text, 10) || 74;
                                    var rec = CalorieTrackerModel.calculateRecommendedGoals(a, h, w, root.draftSex, root.draftActivity, root.draftFitnessGoal);
                                    calInput.text = String(rec.calorieGoal);
                                    proInput.text = String(rec.proteinGoal);
                                    carbsInput.text = String(rec.carbsGoal);
                                    fatInput.text = String(rec.fatGoal);
                                    root.goalsError = "";
                                    root.goalsMessage = "Calculated " + root.formatInt(rec.calorieGoal) + " kcal & " + rec.proteinGoal + "g protein. Tap Save Goals to apply.";
                                }
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 3
                        columnSpacing: 8
                        rowSpacing: 8

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 3
                            Text { text: "Age"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 36; radius: 8
                                color: ThemeManager.surfaceSubtleColor; border.color: ThemeManager.borderColor; border.width: 1
                                TextInput { id: ageInput; anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 12; inputMethodHints: Qt.ImhDigitsOnly; clip: true }
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 3
                            Text { text: "Height (cm)"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 36; radius: 8
                                color: ThemeManager.surfaceSubtleColor; border.color: ThemeManager.borderColor; border.width: 1
                                TextInput { id: heightInput; anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 12; inputMethodHints: Qt.ImhDigitsOnly; clip: true }
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 3
                            Text { text: "Weight (kg)"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 36; radius: 8
                                color: ThemeManager.surfaceSubtleColor; border.color: ThemeManager.borderColor; border.width: 1
                                TextInput { id: weightInput; anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; verticalAlignment: TextInput.AlignVCenter; color: ThemeManager.textPrimaryColor; font.pixelSize: 12; inputMethodHints: Qt.ImhDigitsOnly; clip: true }
                            }
                        }
                    }

                    // Sex selector chips
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 4
                        Text { text: "Sex"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                        RowLayout {
                            Layout.fillWidth: true; spacing: 6
                            Repeater {
                                model: [
                                    { id: "male", label: "Male" },
                                    { id: "female", label: "Female" }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool sel: root.draftSex === modelData.id
                                    Layout.fillWidth: true; implicitHeight: 34; radius: 8
                                    color: sel ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: sel ? ThemeManager.accentColor : ThemeManager.borderColor; border.width: 1
                                    Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: 11; font.bold: sel; color: sel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.draftSex = modelData.id }
                                }
                            }
                        }
                    }

                    // Activity selector chips
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 4
                        Text { text: "Activity Level"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                        GridLayout {
                            Layout.fillWidth: true; columns: 2; columnSpacing: 6; rowSpacing: 6
                            Repeater {
                                model: [
                                    { id: "sedentary", label: "Sedentary" },
                                    { id: "light", label: "Lightly active" },
                                    { id: "moderate", label: "Moderately active" },
                                    { id: "active", label: "Very active" }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool sel: root.draftActivity === modelData.id
                                    Layout.fillWidth: true; implicitHeight: 34; radius: 8
                                    color: sel ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: sel ? ThemeManager.accentColor : ThemeManager.borderColor; border.width: 1
                                    Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: 11; font.bold: sel; color: sel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.draftActivity = modelData.id }
                                }
                            }
                        }
                    }

                    // Goal selector chips
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 4
                        Text { text: "Fitness Goal"; font.pixelSize: 10; color: ThemeManager.textMutedColor }
                        RowLayout {
                            Layout.fillWidth: true; spacing: 6
                            Repeater {
                                model: [
                                    { id: "lose", label: "Lose weight" },
                                    { id: "maintain", label: "Maintain" },
                                    { id: "gain", label: "Build muscle" }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool sel: root.draftFitnessGoal === modelData.id
                                    Layout.fillWidth: true; implicitHeight: 34; radius: 8
                                    color: sel ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: sel ? ThemeManager.accentColor : ThemeManager.borderColor; border.width: 1
                                    Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: 11; font.bold: sel; color: sel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.draftFitnessGoal = modelData.id }
                                }
                            }
                        }
                    }

                    // Save Goals CTA
                    Rectangle {
                        Layout.alignment: Qt.AlignRight
                        Layout.topMargin: 4
                        implicitHeight: 42
                        implicitWidth: 140
                        radius: 10
                        color: saveGoalsArea.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor

                        Text {
                            anchors.centerIn: parent
                            text: "Save Goals"
                            font.pixelSize: 13
                            font.bold: true
                            color: ThemeManager.onAccentColor
                        }

                        MouseArea {
                            id: saveGoalsArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.goalsError = "";
                                root.goalsMessage = "";
                                var c = parseInt(calInput.text, 10) || 0;
                                var p = parseInt(proInput.text, 10) || 0;
                                var cb = parseInt(carbsInput.text, 10) || 260;
                                var f = parseInt(fatInput.text, 10) || 68;
                                if (c < 800 || c > 8000) {
                                    root.goalsError = "Daily calorie target must be between 800 and 8,000 kcal.";
                                    return;
                                }
                                if (p < 20 || p > 400) {
                                    root.goalsError = "Daily protein target must be between 20g and 400g.";
                                    return;
                                }
                                CalorieTrackerModel.setGoalsAndProfile(
                                    c, p, cb, f,
                                    parseInt(ageInput.text, 10) || 28,
                                    parseInt(heightInput.text, 10) || 174,
                                    parseInt(weightInput.text, 10) || 74,
                                    root.draftSex,
                                    root.draftActivity,
                                    root.draftFitnessGoal
                                );
                                root.goalsMessage = "Daily calorie and protein goals saved.";
                            }
                        }
                    }
                }

                // ===== DEMO DATA TAB =====
                ColumnLayout {
                    visible: root.activeTab === "demo"
                    Layout.fillWidth: true
                    spacing: 14

                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 4
                        Text { text: "Demo Mode & Sample Data"; font.pixelSize: 14; font.bold: true; color: ThemeManager.textPrimaryColor }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: "CalorieLink starts with a sample month of South Indian dishes, KFC meals, and drinks so you can preview the rings and history calendar. Adding your first meal automatically removes all demo entries and keeps this control in Settings."
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: demoBoxCol.implicitHeight + 28
                        radius: 12
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1

                        ColumnLayout {
                            id: demoBoxCol
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 3
                                Text {
                                    text: CalorieTrackerModel.demoMode ? "Demo data is currently enabled" : "Demo data is disabled"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: ThemeManager.textPrimaryColor
                                }
                                Text {
                                    Layout.fillWidth: true
                                    wrapMode: Text.Wrap
                                    text: CalorieTrackerModel.demoMode
                                          ? "Disable demo mode to clear all sample meals and start with an empty log."
                                          : "Re-enable sample month entries anytime to preview filled calorie and protein rings."
                                    font.pixelSize: 12
                                    color: ThemeManager.textMutedColor
                                }
                            }

                            Rectangle {
                                implicitHeight: 40
                                implicitWidth: demoBtnRow.implicitWidth + 28
                                radius: 10
                                color: CalorieTrackerModel.demoMode ? ThemeManager.dangerColor : ThemeManager.accentTonalColor
                                border.color: CalorieTrackerModel.demoMode ? ThemeManager.dangerColor : ThemeManager.accentBorderColor
                                border.width: 1

                                RowLayout {
                                    id: demoBtnRow
                                    anchors.centerIn: parent
                                    spacing: 6
                                    AppIcon {
                                        name: CalorieTrackerModel.demoMode ? "demo-off" : "demo"
                                        implicitWidth: 15
                                        implicitHeight: 15
                                        color: CalorieTrackerModel.demoMode ? "#FFFFFF" : ThemeManager.accentColor
                                    }
                                    Text {
                                        text: CalorieTrackerModel.demoMode ? "Disable Demo" : "Enable Demo Data"
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: CalorieTrackerModel.demoMode ? "#FFFFFF" : ThemeManager.accentColor
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (CalorieTrackerModel.demoMode) {
                                            CalorieTrackerModel.disableDemo();
                                        } else {
                                            CalorieTrackerModel.enableDemo();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ===== ABOUT TAB =====
                ColumnLayout {
                    visible: root.activeTab === "about"
                    Layout.fillWidth: true
                    spacing: 14

                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 4
                        Text { text: "CalorieLink"; font.pixelSize: 15; font.bold: true; color: ThemeManager.textPrimaryColor }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: "A personal calorie and protein tracker built with South Indian dishes, fast food chains (including KFC), soft drinks (Coca-Cola, Pepsi), and a full-month circular progress calendar."
                            font.pixelSize: 12
                            color: ThemeManager.textSecondaryColor
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: privacyCol.implicitHeight + 24
                        radius: 12
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1

                        ColumnLayout {
                            id: privacyCol
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6
                            Text { text: "Local-Only Privacy"; font.pixelSize: 12; font.bold: true; color: ThemeManager.textPrimaryColor }
                            Text {
                                Layout.fillWidth: true
                                wrapMode: Text.Wrap
                                text: "All meal logs, custom foods, personal calorie/protein goals, and theme settings are stored locally on your device."
                                font.pixelSize: 12
                                color: ThemeManager.textSecondaryColor
                            }
                            Text {
                                text: "Platform: " + ThemeManager.desktopEnvironment + " · Style: " + ThemeManager.activeStyle
                                font.pixelSize: 11
                                color: ThemeManager.textMutedColor
                            }
                        }
                    }
                }
            }
        }
    }
}
