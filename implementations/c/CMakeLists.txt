# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(deutschland_krankenversichertennummer LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(deutschland_krankenversichertennummer STATIC src/deutschland_krankenversichertennummer.c)
target_include_directories(deutschland_krankenversichertennummer PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(deutschland_krankenversichertennummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_deutschland_krankenversichertennummer tests/test_deutschland_krankenversichertennummer.c)
  target_link_libraries(test_deutschland_krankenversichertennummer PRIVATE deutschland_krankenversichertennummer)
  if(NOT MSVC)
    target_compile_options(test_deutschland_krankenversichertennummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_deutschland_krankenversichertennummer COMMAND test_deutschland_krankenversichertennummer)
endif()
