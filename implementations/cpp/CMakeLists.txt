cmake_minimum_required(VERSION 3.16)

project(deutschland_krankenversichertennummer
  VERSION 0.1.1
  DESCRIPTION "Validate the Health Insurance Number (KVNR) of Germany"
  HOMEPAGE_URL "https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::deutschland_krankenversichertennummer to get the include path and C++17.
add_library(deutschland_krankenversichertennummer INTERFACE)
add_library(publicprojects::deutschland_krankenversichertennummer ALIAS deutschland_krankenversichertennummer)
target_include_directories(deutschland_krankenversichertennummer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(deutschland_krankenversichertennummer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(deutschland_krankenversichertennummer CONFIG REQUIRED) provides publicprojects::deutschland_krankenversichertennummer.
install(TARGETS deutschland_krankenversichertennummer EXPORT deutschland_krankenversichertennummer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT deutschland_krankenversichertennummer-targets
  FILE deutschland_krankenversichertennummerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/deutschland_krankenversichertennummer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_deutschland_krankenversichertennummer tests/test_deutschland_krankenversichertennummer.cpp tests/second_unit.cpp)
    target_link_libraries(test_deutschland_krankenversichertennummer PRIVATE publicprojects::deutschland_krankenversichertennummer)
    set_target_properties(test_deutschland_krankenversichertennummer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_deutschland_krankenversichertennummer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_deutschland_krankenversichertennummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_deutschland_krankenversichertennummer COMMAND test_deutschland_krankenversichertennummer)
  endif()
endif()
