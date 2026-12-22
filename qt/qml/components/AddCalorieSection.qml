import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import CalorieLink

Rectangle {
    id: root

    property bool compact: false
    property string selectedMeal: "Lunch"
    property string activeTab: "all" // all, south-indian, fast-food, drinks, staples, custom
    property string recentlyAddedId: ""
    property string customError: ""
    property string customSuccess: ""
    property bool saveCustomToCatalog: true

    function formatInt(val) {
        return Math.round(val).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    function selectCategoryTab(tabId) {
        activeTab = tabId;
        if (tabId !== "custom") {
            CalorieTrackerModel.categoryFilter = tabId;
        }
    }

    Timer {
        id: addedFeedbackTimer
        interval: 950
        repeat: false
        onTriggered: root.recentlyAddedId = ""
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

        // Top controls section (Header + Meal Selector + Search + Category Tabs)
        Item {
            Layout.fillWidth: true
            implicitHeight: controlsCol.implicitHeight + (root.compact ? 28 : 36)

            ColumnLayout {
                id: controlsCol
                anchors.fill: parent
                anchors.leftMargin: root.compact ? 14 : 20
                anchors.rightMargin: root.compact ? 14 : 20
                anchors.topMargin: root.compact ? 14 : 18
                anchors.bottomMargin: root.compact ? 14 : 18
                spacing: 14

                // Title + Log to meal switcher
                GridLayout {
                    Layout.fillWidth: true
                    columns: root.compact ? 1 : 2
                    columnSpacing: 12
                    rowSpacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 2

                        Text {
                            text: "Add Food & Calories"
                            font.pixelSize: 16
                            font.bold: true
                            color: ThemeManager.textPrimaryColor
                        }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: "Quick-add South Indian dishes, KFC items, Coca-Cola, Pepsi, or log a custom food."
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                        }
                    }

                    // Meal selector pill bar
                    RowLayout {
                        Layout.alignment: root.compact ? Qt.AlignLeft : (Qt.AlignRight | Qt.AlignVCenter)
                        spacing: 8

                        Text {
                            visible: !root.compact
                            text: "Log to:"
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            color: ThemeManager.textMutedColor
                        }

                        Rectangle {
                            implicitHeight: 36
                            implicitWidth: mealRow.implicitWidth + 6
                            radius: 10
                            color: ThemeManager.surfaceMutedColor
                            border.color: ThemeManager.borderColor
                            border.width: 1

                            RowLayout {
                                id: mealRow
                                anchors.centerIn: parent
                                spacing: 2

                                Repeater {
                                    model: ["Breakfast", "Lunch", "Dinner", "Snack"]

                                    delegate: Rectangle {
                                        required property string modelData
                                        readonly property bool selected: root.selectedMeal === modelData
                                        implicitHeight: 30
                                        implicitWidth: mealTxt.implicitWidth + (root.compact ? 14 : 18)
                                        radius: 8
                                        color: selected ? ThemeManager.surfaceColor : "transparent"
                                        border.color: selected ? ThemeManager.borderColor : "transparent"
                                        border.width: selected ? 1 : 0

                                        Text {
                                            id: mealTxt
                                            anchors.centerIn: parent
                                            text: modelData
                                            font.pixelSize: 11
                                            font.weight: selected ? Font.Bold : Font.Medium
                                            color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.selectedMeal = modelData
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Styled search bar (visible when not on Custom Entry)
                Rectangle {
                    visible: root.activeTab !== "custom"
                    Layout.fillWidth: true
                    implicitHeight: 42
                    radius: 11
                    color: ThemeManager.surfaceSubtleColor
                    border.color: searchInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                    border.width: searchInput.activeFocus ? 1.5 : 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 8
                        spacing: 8

                        AppIcon {
                            name: "search"
                            implicitWidth: 16
                            implicitHeight: 16
                            color: ThemeManager.textMutedColor
                        }

                        TextInput {
                            id: searchInput
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            color: ThemeManager.textPrimaryColor
                            selectionColor: ThemeManager.accentTonalColor
                            selectedTextColor: ThemeManager.textPrimaryColor
                            font.pixelSize: 13
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            text: CalorieTrackerModel.searchQuery
                            onTextChanged: CalorieTrackerModel.searchQuery = text

                            Text {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                text: "Search dosa, idli, biryani, KFC zinger, Coca-Cola, Pepsi..."
                                font.pixelSize: 13
                                color: ThemeManager.textMutedColor
                                elide: Text.ElideRight
                                visible: !searchInput.text && !searchInput.activeFocus
                            }
                        }

                        Rectangle {
                            visible: searchInput.text.length > 0
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: 7
                            color: clearSearchArea.containsMouse ? ThemeManager.surfaceMutedColor : "transparent"

                            AppIcon {
                                anchors.centerIn: parent
                                name: "close"
                                implicitWidth: 13
                                implicitHeight: 13
                                color: ThemeManager.textMutedColor
                            }
                            MouseArea {
                                id: clearSearchArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    searchInput.text = "";
                                    CalorieTrackerModel.searchQuery = "";
                                }
                            }
                        }
                    }
                }

                // Category filter tabs
                Flow {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: [
                            { id: "all", label: "All Items" },
                            { id: "south-indian", label: "South Indian" },
                            { id: "fast-food", label: "Fast Food (KFC)" },
                            { id: "drinks", label: "Drinks (Coke, Pepsi)" },
                            { id: "staples", label: "Staples" },
                            { id: "custom", label: "Custom Entry" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.activeTab === modelData.id
                            implicitHeight: 32
                            implicitWidth: catTxt.implicitWidth + 22
                            radius: 9
                            color: selected ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                            border.color: selected ? ThemeManager.accentBorderColor : ThemeManager.borderColor
                            border.width: 1

                            Text {
                                id: catTxt
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 12
                                font.weight: selected ? Font.Bold : Font.Medium
                                color: selected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectCategoryTab(modelData.id)
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor
        }

        // Catalog List (hairline-divided, clean, with per-item serving multiplier + feedback)
        Item {
            visible: root.activeTab !== "custom"
            Layout.fillWidth: true
            implicitHeight: {
                var count = CalorieTrackerModel.catalogItems.length;
                if (count === 0) return 120;
                return Math.min(root.compact ? 430 : 480, catalogCol.implicitHeight);
            }

            // Empty search result
            Column {
                visible: CalorieTrackerModel.catalogItems.length === 0
                anchors.centerIn: parent
                spacing: 4

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No matching foods found"
                    font.pixelSize: 13
                    font.bold: true
                    color: ThemeManager.textPrimaryColor
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Try another search or switch to Custom Entry."
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                }
            }

            Flickable {
                visible: CalorieTrackerModel.catalogItems.length > 0
                anchors.fill: parent
                contentWidth: width
                contentHeight: catalogCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                ColumnLayout {
                    id: catalogCol
                    width: parent.width
                    spacing: 0

                    Repeater {
                        model: CalorieTrackerModel.catalogItems

                        delegate: ColumnLayout {
                            id: foodRowRoot
                            required property var modelData
                            required property int index
                            property real multiplier: 1.0

                            readonly property bool isAdded: root.recentlyAddedId === modelData.id
                            readonly property int scaledCals: Math.round(modelData.calories * multiplier)
                            readonly property real scaledPro: Math.round(modelData.protein * multiplier * 10) / 10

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
                                implicitHeight: foodInner.implicitHeight + 22
                                color: foodHover.containsMouse ? ThemeManager.surfaceSubtleColor : "transparent"

                                MouseArea {
                                    id: foodHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.NoButton
                                }

                                ColumnLayout {
                                    id: foodInner
                                    anchors.fill: parent
                                    anchors.leftMargin: root.compact ? 14 : 20
                                    anchors.rightMargin: root.compact ? 14 : 20
                                    anchors.topMargin: 11
                                    anchors.bottomMargin: 11
                                    spacing: 8

                                    // Top row: Name + subtitle (+ Desktop right controls)
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 12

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
                                                text: (modelData.brand && modelData.brand.length > 0 ? modelData.brand : modelData.categoryLabel)
                                                      + " · " + modelData.servingLabel
                                                font.pixelSize: 11
                                                color: ThemeManager.textMutedColor
                                                elide: Text.ElideRight
                                            }
                                        }

                                        // Desktop inline multiplier + nutrition + add button
                                        RowLayout {
                                            visible: !root.compact
                                            spacing: 10

                                            // Multiplier segmented selector
                                            Rectangle {
                                                implicitHeight: 30
                                                implicitWidth: multDeskRow.implicitWidth + 4
                                                radius: 8
                                                color: ThemeManager.surfaceSubtleColor
                                                border.color: ThemeManager.borderColor
                                                border.width: 1

                                                Row {
                                                    id: multDeskRow
                                                    anchors.centerIn: parent
                                                    spacing: 2

                                                    Repeater {
                                                        model: [0.5, 1.0, 1.5, 2.0]
                                                        delegate: Rectangle {
                                                            required property real modelData
                                                            readonly property bool sel: Math.abs(foodRowRoot.multiplier - modelData) < 0.01
                                                            width: 34
                                                            height: 24
                                                            radius: 6
                                                            color: sel ? ThemeManager.accentTonalColor : "transparent"

                                                            Text {
                                                                anchors.centerIn: parent
                                                                text: (modelData === 1.0 ? "1" : (modelData === 2.0 ? "2" : modelData.toFixed(1))) + "×"
                                                                font.pixelSize: 10
                                                                font.bold: sel
                                                                color: sel ? ThemeManager.accentColor : ThemeManager.textMutedColor
                                                            }
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                cursorShape: Qt.PointingHandCursor
                                                                onClicked: foodRowRoot.multiplier = modelData
                                                            }
                                                        }
                                                    }
                                                }
                                            }

                                            Column {
                                                width: 74
                                                Text {
                                                    width: parent.width
                                                    horizontalAlignment: Text.AlignRight
                                                    text: root.formatInt(foodRowRoot.scaledCals) + " kcal"
                                                    font.pixelSize: 13
                                                    font.bold: true
                                                    color: ThemeManager.textPrimaryColor
                                                }
                                                Text {
                                                    width: parent.width
                                                    horizontalAlignment: Text.AlignRight
                                                    text: foodRowRoot.scaledPro.toFixed(1) + "g P"
                                                    font.pixelSize: 11
                                                    font.weight: Font.DemiBold
                                                    color: ThemeManager.proteinColor
                                                }
                                            }

                                            Rectangle {
                                                implicitWidth: 82
                                                implicitHeight: 34
                                                radius: 9
                                                color: foodRowRoot.isAdded
                                                       ? ThemeManager.successColor
                                                       : (addDeskArea.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor)

                                                RowLayout {
                                                    anchors.centerIn: parent
                                                    spacing: 5
                                                    AppIcon {
                                                        name: foodRowRoot.isAdded ? "check" : "plus"
                                                        implicitWidth: 13
                                                        implicitHeight: 13
                                                        color: ThemeManager.onAccentColor
                                                    }
                                                    Text {
                                                        text: foodRowRoot.isAdded ? "Added" : "Add"
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                        color: ThemeManager.onAccentColor
                                                    }
                                                }

                                                MouseArea {
                                                    id: addDeskArea
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: {
                                                        CalorieTrackerModel.addFood(foodRowRoot.modelData.id, root.selectedMeal, foodRowRoot.multiplier);
                                                        root.recentlyAddedId = foodRowRoot.modelData.id;
                                                        addedFeedbackTimer.restart();
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // Compact phone second line: multiplier + nutrition + add button
                                    RowLayout {
                                        visible: root.compact
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Rectangle {
                                            implicitHeight: 30
                                            implicitWidth: multMobRow.implicitWidth + 4
                                            radius: 8
                                            color: ThemeManager.surfaceSubtleColor
                                            border.color: ThemeManager.borderColor
                                            border.width: 1

                                            Row {
                                                id: multMobRow
                                                anchors.centerIn: parent
                                                spacing: 1

                                                Repeater {
                                                    model: [0.5, 1.0, 1.5, 2.0]
                                                    delegate: Rectangle {
                                                        required property real modelData
                                                        readonly property bool sel: Math.abs(foodRowRoot.multiplier - modelData) < 0.01
                                                        width: 30
                                                        height: 24
                                                        radius: 6
                                                        color: sel ? ThemeManager.accentTonalColor : "transparent"

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: (modelData === 1.0 ? "1" : (modelData === 2.0 ? "2" : modelData.toFixed(1))) + "×"
                                                            font.pixelSize: 10
                                                            font.bold: sel
                                                            color: sel ? ThemeManager.accentColor : ThemeManager.textMutedColor
                                                        }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: foodRowRoot.multiplier = modelData
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        Item { Layout.fillWidth: true }

                                        Column {
                                            Text {
                                                anchors.right: parent.right
                                                text: root.formatInt(foodRowRoot.scaledCals) + " kcal"
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: ThemeManager.textPrimaryColor
                                            }
                                            Text {
                                                anchors.right: parent.right
                                                text: foodRowRoot.scaledPro.toFixed(1) + "g P"
                                                font.pixelSize: 11
                                                font.weight: Font.DemiBold
                                                color: ThemeManager.proteinColor
                                            }
                                        }

                                        Rectangle {
                                            implicitWidth: 74
                                            implicitHeight: 34
                                            radius: 9
                                            color: foodRowRoot.isAdded
                                                   ? ThemeManager.successColor
                                                   : (addMobArea.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor)

                                            RowLayout {
                                                anchors.centerIn: parent
                                                spacing: 4
                                                AppIcon {
                                                    name: foodRowRoot.isAdded ? "check" : "plus"
                                                    implicitWidth: 13
                                                    implicitHeight: 13
                                                    color: ThemeManager.onAccentColor
                                                }
                                                Text {
                                                    text: foodRowRoot.isAdded ? "Added" : "Add"
                                                    font.pixelSize: 12
                                                    font.bold: true
                                                    color: ThemeManager.onAccentColor
                                                }
                                            }

                                            MouseArea {
                                                id: addMobArea
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    CalorieTrackerModel.addFood(foodRowRoot.modelData.id, root.selectedMeal, foodRowRoot.multiplier);
                                                    root.recentlyAddedId = foodRowRoot.modelData.id;
                                                    addedFeedbackTimer.restart();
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
        }

        // Custom Food Form (when activeTab === "custom")
        Item {
            visible: root.activeTab === "custom"
            Layout.fillWidth: true
            implicitHeight: customFormCol.implicitHeight + (root.compact ? 28 : 40)

            ColumnLayout {
                id: customFormCol
                anchors.fill: parent
                anchors.margins: root.compact ? 14 : 20
                spacing: 14

                Rectangle {
                    visible: root.customError.length > 0
                    Layout.fillWidth: true
                    implicitHeight: errTxt.implicitHeight + 18
                    radius: 9
                    color: ThemeManager.dangerTonalColor
                    border.color: ThemeManager.dangerColor
                    border.width: 1

                    Text {
                        id: errTxt
                        anchors.fill: parent
                        anchors.margins: 9
                        text: root.customError
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.dangerColor
                        wrapMode: Text.Wrap
                    }
                }

                Rectangle {
                    visible: root.customSuccess.length > 0
                    Layout.fillWidth: true
                    implicitHeight: okTxt.implicitHeight + 18
                    radius: 9
                    color: ThemeManager.accentTonalColor
                    border.color: ThemeManager.accentBorderColor
                    border.width: 1

                    Text {
                        id: okTxt
                        anchors.fill: parent
                        anchors.margins: 9
                        text: root.customSuccess
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.accentColor
                        wrapMode: Text.Wrap
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: root.compact ? 1 : 2
                    columnSpacing: 14
                    rowSpacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text {
                            text: "Food Name *"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: ThemeManager.textSecondaryColor
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 42
                            radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: cfName.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: cfName.activeFocus ? 1.5 : 1

                            TextInput {
                                id: cfName
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                verticalAlignment: TextInput.AlignVCenter
                                color: ThemeManager.textPrimaryColor
                                font.pixelSize: 13
                                clip: true

                                Text {
                                    anchors.fill: parent
                                    verticalAlignment: Text.AlignVCenter
                                    text: "e.g., Homemade Sambar Rice"
                                    font.pixelSize: 13
                                    color: ThemeManager.textMutedColor
                                    visible: !cfName.text && !cfName.activeFocus
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text {
                            text: "Serving Description"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: ThemeManager.textSecondaryColor
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 42
                            radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: cfServing.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: cfServing.activeFocus ? 1.5 : 1

                            TextInput {
                                id: cfServing
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                verticalAlignment: TextInput.AlignVCenter
                                color: ThemeManager.textPrimaryColor
                                font.pixelSize: 13
                                text: "1 serving"
                                clip: true
                            }
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: root.compact ? 2 : 4
                    columnSpacing: 10
                    rowSpacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text { text: "Calories (kcal) *"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 40; radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: cfCals.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: cfCals.activeFocus ? 1.5 : 1
                            TextInput {
                                id: cfCals
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                verticalAlignment: TextInput.AlignVCenter
                                color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                inputMethodHints: Qt.ImhDigitsOnly; clip: true
                                Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; text: "320"; font.pixelSize: 13; color: ThemeManager.textMutedColor; visible: !cfCals.text && !cfCals.activeFocus }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text { text: "Protein (g) *"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 40; radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: cfPro.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: cfPro.activeFocus ? 1.5 : 1
                            TextInput {
                                id: cfPro
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                verticalAlignment: TextInput.AlignVCenter
                                color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                inputMethodHints: Qt.ImhFormattedNumbersOnly; clip: true
                                Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; text: "14"; font.pixelSize: 13; color: ThemeManager.textMutedColor; visible: !cfPro.text && !cfPro.activeFocus }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text { text: "Carbs (g)"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 40; radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: cfCarbs.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: cfCarbs.activeFocus ? 1.5 : 1
                            TextInput {
                                id: cfCarbs
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                verticalAlignment: TextInput.AlignVCenter
                                color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                inputMethodHints: Qt.ImhFormattedNumbersOnly; clip: true
                                Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; text: "42"; font.pixelSize: 13; color: ThemeManager.textMutedColor; visible: !cfCarbs.text && !cfCarbs.activeFocus }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text { text: "Fat (g)"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 40; radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: cfFat.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: cfFat.activeFocus ? 1.5 : 1
                            TextInput {
                                id: cfFat
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                verticalAlignment: TextInput.AlignVCenter
                                color: ThemeManager.textPrimaryColor; font.pixelSize: 13
                                inputMethodHints: Qt.ImhFormattedNumbersOnly; clip: true
                                Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; text: "8"; font.pixelSize: 13; color: ThemeManager.textMutedColor; visible: !cfFat.text && !cfFat.activeFocus }
                            }
                        }
                    }
                }

                // Save to catalog toggle + Submit button
                GridLayout {
                    Layout.fillWidth: true
                    columns: root.compact ? 1 : 2
                    rowSpacing: 12
                    columnSpacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            implicitWidth: 20
                            implicitHeight: 20
                            radius: 5
                            color: root.saveCustomToCatalog ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                            border.color: root.saveCustomToCatalog ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: 1

                            AppIcon {
                                visible: root.saveCustomToCatalog
                                anchors.centerIn: parent
                                name: "check"
                                implicitWidth: 13
                                implicitHeight: 13
                                color: ThemeManager.onAccentColor
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.saveCustomToCatalog = !root.saveCustomToCatalog
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Save to my quick-add food list"
                            font.pixelSize: 12
                            color: ThemeManager.textSecondaryColor
                            wrapMode: Text.Wrap
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.saveCustomToCatalog = !root.saveCustomToCatalog
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: root.compact
                        Layout.alignment: root.compact ? Qt.AlignLeft : Qt.AlignRight
                        implicitHeight: 42
                        implicitWidth: Math.max(168, submitRow.implicitWidth + 28)
                        radius: 10
                        color: submitCustomArea.pressed ? ThemeManager.accentPressedColor : ThemeManager.accentColor

                        RowLayout {
                            id: submitRow
                            anchors.centerIn: parent
                            spacing: 6
                            AppIcon {
                                name: "plus"
                                implicitWidth: 15
                                implicitHeight: 15
                                color: ThemeManager.onAccentColor
                            }
                            Text {
                                text: "Log Custom Food"
                                font.pixelSize: 13
                                font.bold: true
                                color: ThemeManager.onAccentColor
                            }
                        }

                        MouseArea {
                            id: submitCustomArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.customError = "";
                                root.customSuccess = "";
                                var name = cfName.text.trim();
                                var cals = parseInt(cfCals.text, 10);
                                var pro = parseFloat(cfPro.text);
                                var carbs = cfCarbs.text.trim().length > 0 ? parseFloat(cfCarbs.text) : 0;
                                var fat = cfFat.text.trim().length > 0 ? parseFloat(cfFat.text) : 0;

                                if (name.length === 0) {
                                    root.customError = "Please enter a food name.";
                                    return;
                                }
                                if (isNaN(cals) || cals < 0) {
                                    root.customError = "Please enter a valid calorie amount (0 or more).";
                                    return;
                                }
                                if (isNaN(pro) || pro < 0) {
                                    root.customError = "Please enter a valid protein amount (0 or more).";
                                    return;
                                }

                                CalorieTrackerModel.addCustomFoodDetailed(
                                    name,
                                    cfServing.text.trim() || "1 serving",
                                    cals,
                                    pro,
                                    isNaN(carbs) ? 0 : carbs,
                                    isNaN(fat) ? 0 : fat,
                                    root.selectedMeal,
                                    root.saveCustomToCatalog
                                );
                                root.customSuccess = "Added \"" + name + "\" (" + cals + " kcal, " + pro.toFixed(1) + "g protein) to " + root.selectedMeal + ".";
                                cfName.text = "";
                                cfCals.text = "";
                                cfPro.text = "";
                                cfCarbs.text = "";
                                cfFat.text = "";
                            }
                        }
                    }
                }
            }
        }
    }
}
