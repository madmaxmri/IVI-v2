cmake_minimum_required(VERSION 3.16)

if(POLICY CMP0141)
    cmake_policy(SET CMP0141 NEW)
endif()

project(untitled2 VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(MSVC)
    set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT "$<$<CONFIG:Debug,RelWithDebInfo>:Embedded>")
    string(REPLACE "/Zi" "" CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG}")
    string(REPLACE "/Zi" "" CMAKE_CXX_FLAGS_RELWITHDEBINFO "${CMAKE_CXX_FLAGS_RELWITHDEBINFO}")
    add_compile_options(/MP)
endif()

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS
    Core
    Quick
    QuickControls2
    Multimedia
    Network
    VirtualKeyboard
    Quick3D
    Location
    Positioning
)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS
    Core
    Quick
    QuickControls2
    Multimedia
    Network
    VirtualKeyboard
    Quick3D
    Location
    Positioning
)

set(APP_SOURCES
    main.cpp
    appln/clustercontroller.h
    appln/clustercontroller.cpp
    appln/ivicontroller.h
    appln/ivicontroller.cpp
    appln/statemachine.h
    appln/statemachine.cpp
    audio/audioinfo.h
    audio/audioinfo.cpp
    audio/audiosearchmodel.h
    audio/audiosearchmodel.cpp
    audio/playercontroller.h
    audio/playercontroller.cpp
    communication/canmanger.h
    communication/canmanger.cpp
    communication/CANFrame.h
    communication/rosdashboardclient.h
    communication/rosdashboardclient.cpp
    domain/adasstatemanager.h
    domain/adasstatemanager.cpp
    domain/climatemanager.h
    domain/climatemanager.cpp
    domain/mediamanager.h
    domain/mediamanager.cpp
    domain/navigationmanager.h
    domain/navigationmanager.cpp
    domain/safetywarningmanager.h
    domain/safetywarningmanager.cpp
    hal/logger.h
    hal/logger.cpp
    hal/timer.h
    hal/timer.cpp
    models/VehicleState.h
    models/DTC.h
    services/diagnosticmanger.h
    services/diagnosticmanger.cpp
    services/modemanager.h
    services/modemanager.cpp
    services/signalmanager.h
    services/signalmanager.cpp
    simulation/scenariosimulator.h
    simulation/scenariosimulator.cpp
    threads/canreceiverthread.h
    threads/canreceiverthread.cpp
    threads/processingthread.h
    threads/processingthread.cpp
    utils/Config.h
    utils/Constants.h
    utils/ThreadSafeQueue.h
)

set(APP_QML_RESOURCES
    qml.qrc
)

set(APP_ASSET_RESOURCES
    assets.qrc
)

if(${QT_VERSION_MAJOR} GREATER_EQUAL 6)
    qt_add_big_resources(BIG_RESOURCE_SOURCES ${APP_ASSET_RESOURCES})
    list(APPEND APP_SOURCES
        ${APP_QML_RESOURCES}
        ${BIG_RESOURCE_SOURCES}
        ${APP_ASSET_RESOURCES}
    )
    set_property(SOURCE ${APP_ASSET_RESOURCES} PROPERTY SKIP_AUTORCC ON)

    qt_add_executable(untitled2
        MANUAL_FINALIZATION
        ${APP_SOURCES}
    )
else()
    list(APPEND APP_SOURCES
        ${APP_QML_RESOURCES}
        ${APP_ASSET_RESOURCES}
    )

    if(ANDROID)
        add_library(untitled2 SHARED
            ${APP_SOURCES}
        )
    else()
        add_executable(untitled2
            ${APP_SOURCES}
        )
    endif()
endif()

target_link_libraries(untitled2
    PRIVATE
        Qt${QT_VERSION_MAJOR}::Core
        Qt${QT_VERSION_MAJOR}::Quick
        Qt${QT_VERSION_MAJOR}::QuickControls2
        Qt${QT_VERSION_MAJOR}::Quick3D
        Qt${QT_VERSION_MAJOR}::Multimedia
        Qt${QT_VERSION_MAJOR}::Network
        Qt${QT_VERSION_MAJOR}::VirtualKeyboard
        Qt${QT_VERSION_MAJOR}::Location
        Qt${QT_VERSION_MAJOR}::Positioning
)

if(MSVC)
    target_link_options(untitled2 PRIVATE "$<$<CONFIG:Debug>:/INCREMENTAL:NO>")
endif()

file(TO_CMAKE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/.." VEHICLE_WORKSPACE_ROOT_PATH)
target_compile_definitions(untitled2
    PRIVATE
        VEHICLE_WORKSPACE_ROOT="${VEHICLE_WORKSPACE_ROOT_PATH}"
)

if(${QT_VERSION} VERSION_LESS 6.1.0)
    set(BUNDLE_ID_OPTION MACOSX_BUNDLE_GUI_IDENTIFIER com.example.untitled2)
endif()

set_target_properties(untitled2 PROPERTIES
    ${BUNDLE_ID_OPTION}
    OUTPUT_NAME vehicle_dashboard_hmi
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

include(GNUInstallDirs)
install(TARGETS untitled2
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

if(QT_VERSION_MAJOR EQUAL 6)
    qt_import_qml_plugins(untitled2)
    qt_finalize_executable(untitled2)
endif()
