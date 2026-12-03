cmake_minimum_required(VERSION 3.18)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

project(FA-FCS-HMI LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOUIC_SEARCH_PATHS "${CMAKE_CURRENT_SOURCE_DIR}/src")

option(USE_LOG4QT "Build with log4qt logging support" ON)
option(USE_AMQP "Build with AMQP messaging support" OFF)
set(LOG4QT_ROOT "/usr/local/log4qt" CACHE PATH "log4qt installation prefix")

execute_process(
    COMMAND git describe --tags --always --dirty
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    OUTPUT_VARIABLE GIT_TAG_VERSION
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET
)

if(NOT GIT_TAG_VERSION)
    set(GIT_TAG_VERSION "0.0.0-dev")
endif()

# Strip leading 'v' if present (e.g., v1.2.0 -> 1.2.0)
string(REGEX REPLACE "^v" "" APP_VERSION "${GIT_TAG_VERSION}")
add_compile_definitions(APP_VERSION="${APP_VERSION}")

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Core Gui Widgets Network Test SerialPort)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Core Gui Widgets Network Test SerialPort)

file(GLOB_RECURSE HMI_SOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/test/*.cpp"
)
file(GLOB_RECURSE HMI_HEADERS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/test/*.h"
)
file(GLOB_RECURSE HMI_FORMS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.ui"
)
file(GLOB_RECURSE HMI_RESOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.qrc"
)

# Match the explicit qmake SOURCES list rather than compiling unrelated files in the tree.
list(FILTER HMI_SOURCES EXCLUDE REGEX "/src/infra/qredis/")
list(FILTER HMI_HEADERS EXCLUDE REGEX "/src/infra/qredis/")
list(REMOVE_ITEM HMI_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/inertia/gyro_model.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/input_mode/input_mode_model.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/position/position_model.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/speed/speed_model.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/water_speed/waterspeed_model.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/weather/weather_model.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/infra/core/osd/cms/wind/wind_model.cpp"
)

if(NOT USE_AMQP)
    list(FILTER HMI_SOURCES EXCLUDE REGEX "/src/infra/messaging/amqp/")
    list(FILTER HMI_HEADERS EXCLUDE REGEX "/src/infra/messaging/amqp/")
endif()

add_executable(fa_fcs_hmi
    ${HMI_SOURCES}
    ${HMI_HEADERS}
    ${HMI_FORMS}
    ${HMI_RESOURCES}
)

if(USE_AMQP)
    target_compile_definitions(fa_fcs_hmi PRIVATE USE_AMQP)
endif()

target_include_directories(fa_fcs_hmi PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(fa_fcs_hmi PRIVATE
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Gui
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::Network
    Qt${QT_VERSION_MAJOR}::Test
    Qt${QT_VERSION_MAJOR}::SerialPort
)

if(UNIX AND NOT APPLE)
    target_link_options(fa_fcs_hmi PRIVATE -no-pie)
endif()

if(USE_LOG4QT)
    find_path(LOG4QT_INCLUDE_DIR
        NAMES log4qt/logger.h
        HINTS "${LOG4QT_ROOT}/include"
        REQUIRED
    )
    find_library(LOG4QT_LIBRARY
        NAMES log4qt
        HINTS "${LOG4QT_ROOT}/lib"
        REQUIRED
    )
    target_compile_definitions(fa_fcs_hmi PRIVATE USE_LOG4QT)
    target_include_directories(fa_fcs_hmi PRIVATE "${LOG4QT_INCLUDE_DIR}")
    target_link_libraries(fa_fcs_hmi PRIVATE "${LOG4QT_LIBRARY}")
endif()

if(USE_AMQP)
    find_library(QAMQP_LIBRARY NAMES qamqp REQUIRED)
    target_link_libraries(fa_fcs_hmi PRIVATE "${QAMQP_LIBRARY}")
endif()
