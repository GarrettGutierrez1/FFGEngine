cmake_minimum_required(VERSION 4.4)
project(
    FFGEngine
    VERSION 1.0
    SPDX_LICENSE "Apache-2.0"
    DESCRIPTION "A simple game engine written in C++"
    HOMEPAGE_URL "https://www.finalfactorgames.com/"
    LANGUAGES C CXX
)

# VARIABLES --------------------------------------------------------------------

option(FFG_ENGINE_BUILD_EXAMPLES "If examples should be built" ON)

set(FFG_ENGINE_SOURCES_DIRECTORY "src")
set(FFG_ENGINE_INCLUDE_DIRECTORY "include")
set(FFG_ENGINE_EXAMPLES_DIRECTORY "examples")
set(FFG_ENGINE_SOURCE_DIRECTORIES
    "${FFG_ENGINE_SOURCES_DIRECTORY}"
    "${FFG_ENGINE_EXAMPLES_DIRECTORY}"
)
set(FFG_ENGINE_HEADER_DIRECTORIES "${FFG_ENGINE_INCLUDE_DIRECTORY}")
set(FFG_ENGINE_TARGETS "")
set(FFG_ENGINE_EXAMPLE_TARGETS "")

# DEPENDENCIES -----------------------------------------------------------------

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
include(cmake/macros.cmake)

find_package(glad REQUIRED)
find_package(SDL3 REQUIRED)
find_package(SDL3_image REQUIRED)
find_package(SDL3_mixer REQUIRED)
find_package(SDL3_ttf REQUIRED)
find_package(nlohmann_json REQUIRED)
find_package(sol2 REQUIRED)

print_imported_targets()

# FFGENGINE TARGET -------------------------------------------------------------

add_library(FFGEngine)

target_sources(
    FFGEngine
    PRIVATE
        FILE_SET SOURCES
        BASE_DIRS "${FFG_ENGINE_SOURCES_DIRECTORY}"
        FILES
            "${FFG_ENGINE_SOURCES_DIRECTORY}/FFG/ENGINE/Engine.cpp"
            "${FFG_ENGINE_SOURCES_DIRECTORY}/FFG/ENGINE/Error.cpp"
            "${FFG_ENGINE_SOURCES_DIRECTORY}/FFG/ENGINE/StateManager.cpp"
            "${FFG_ENGINE_SOURCES_DIRECTORY}/FFG/ENGINE/Timer.cpp"
            "${FFG_ENGINE_SOURCES_DIRECTORY}/FFG/ENGINE/Window.cpp"
    PUBLIC
        FILE_SET HEADERS
        BASE_DIRS "${FFG_ENGINE_INCLUDE_DIRECTORY}"
        FILES
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/Constants.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/Engine.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/Error.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/State.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/StateManager.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/Timer.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/Window.hpp"
            "${FFG_ENGINE_INCLUDE_DIRECTORY}/FFG/ENGINE/WindowConfig.hpp"
)

target_compile_features(FFGEngine
    PUBLIC c_std_23
    PUBLIC cxx_std_23
)

set_target_properties(FFGEngine PROPERTIES
    C_EXTENSIONS OFF
    CXX_EXTENSIONS OFF
)

target_link_libraries(
    FFGEngine
    PUBLIC FFG::glad
    PUBLIC nlohmann_json::nlohmann_json
    PUBLIC SDL3::SDL3-static
    PUBLIC SDL3_image::SDL3_image-static
    PUBLIC SDL3_mixer::SDL3_mixer-static
    PUBLIC SDL3_ttf::SDL3_ttf-static
    PUBLIC sol2::sol2
)

set(FFG_ENGINE_TARGETS FFGEngine)

# EXAMPLE TARGETS --------------------------------------------------------------

set(FFG_EXAMPLE_TARGETS
    hello_world
)

foreach(EXAMPLE_TARGET IN LISTS FFG_EXAMPLE_TARGETS)

    add_executable(${EXAMPLE_TARGET} WIN32)

    target_sources(
        ${EXAMPLE_TARGET}
        PRIVATE
            FILE_SET SOURCES
            BASE_DIRS "${FFG_ENGINE_EXAMPLES_DIRECTORY}"
            FILES
                "${FFG_ENGINE_EXAMPLES_DIRECTORY}/${EXAMPLE_TARGET}.cpp"
    )

    target_link_libraries(
        ${EXAMPLE_TARGET}
        PRIVATE FFGEngine
    )

    if(NOT FFG_ENGINE_BUILD_EXAMPLES)
        set_target_properties(${EXAMPLE_TARGET} PROPERTIES EXCLUDE_FROM_ALL TRUE)
    endif()

    list(APPEND FFG_ENGINE_TARGETS ${EXAMPLE_TARGET})

endforeach()

# INSTALL ----------------------------------------------------------------------

install(
    TARGETS FFGEngine
    EXPORT FFGEngineTargets
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    FILE_SET HEADERS DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}"
)

install(
    EXPORT FFGEngineTargets
    FILE FFGEngineTargets.cmake
    NAMESPACE FFGEngine::
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/FFGEngine"
)

configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/cmake/FFGEngineConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/FFGEngineConfig.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/FFGEngine"
)

write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/FFGEngineConfigVersion.cmake"
    VERSION "${PROJECT_VERSION}"
    COMPATIBILITY SameMajorVersion
)

install(
    FILES
        "${CMAKE_CURRENT_BINARY_DIR}/FFGEngineConfig.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/FFGEngineConfigVersion.cmake"
    DESTINATION
        "${CMAKE_INSTALL_LIBDIR}/cmake/FFGEngine"
)

# EXPORT -----------------------------------------------------------------------

export(
    EXPORT FFGEngineTargets
    FILE "${CMAKE_CURRENT_BINARY_DIR}/FFGEngineTargets.cmake"
    NAMESPACE FFGEngine::
)

# WARNINGS ---------------------------------------------------------------------

warn_untracked_files(
    FFG_ENGINE_TARGETS
    FFG_ENGINE_SOURCE_DIRECTORIES
    FFG_ENGINE_HEADER_DIRECTORIES
)