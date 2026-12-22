cmake_minimum_required(VERSION 3.21)
project(calorielink VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(calorielink
    src/main.cpp
)

target_include_directories(calorielink PRIVATE src/logic)

qt_add_qml_module(calorielink
    URI CalorieLink
    VERSION 1.0
    SOURCES
        src/logic/ThemeManager.h
        src/logic/ThemeManager.cpp
        src/logic/CalorieTrackerModel.h
        src/logic/CalorieTrackerModel.cpp
    QML_FILES
        qml/Main.qml
        qml/components/AppIcon.qml
        qml/components/DualRingCanvas.qml
        qml/components/OverviewSection.qml
        qml/components/AddCalorieSection.qml
        qml/components/DailyLogSection.qml
        qml/components/HistorySection.qml
        qml/components/SettingsModal.qml
)

target_link_libraries(calorielink PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
)

if(ANDROID)
    set_target_properties(calorielink PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android"
        QT_ANDROID_PACKAGE_NAME "org.calorielink.app"
        QT_ANDROID_VERSION_NAME "${PROJECT_VERSION}"
        QT_ANDROID_VERSION_CODE 1
        QT_ANDROID_MIN_SDK_VERSION 26
        QT_ANDROID_TARGET_SDK_VERSION 35
    )
elseif(UNIX AND NOT APPLE)
    include(GNUInstallDirs)
    install(TARGETS calorielink
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
    install(FILES packaging/org.calorielink.app.desktop
        DESTINATION ${CMAKE_INSTALL_DATADIR}/applications
    )
    install(FILES packaging/calorielink.svg
        DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps
    )
endif()

if(NOT ANDROID)
    find_package(Qt6 QUIET COMPONENTS Test)
    if(Qt6Test_FOUND)
        enable_testing()
        qt_add_executable(tst_calorietracker
            tests/tst_calorietracker.cpp
            src/logic/CalorieTrackerModel.cpp
        )
        target_include_directories(tst_calorietracker PRIVATE src/logic)
        target_link_libraries(tst_calorietracker PRIVATE Qt6::Core Qt6::Qml Qt6::Test)
        add_test(NAME tst_calorietracker COMMAND tst_calorietracker)
    endif()
endif()
